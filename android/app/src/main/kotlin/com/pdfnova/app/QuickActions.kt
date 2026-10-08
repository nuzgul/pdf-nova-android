package com.pdfnova.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * Quick-actions notification (round 8 #21, on by default since round 9 #25; the Settings switch turns it off): Scan, Edit PDF,
 * Sign PDF, Ask AI and a close button, on its own low-importance channel (no sound, no vibration, no badge). Nothing is
 * posted while notifications are not allowed (Android 13+ asks once after onboarding, see lib/app/app.dart).
 *
 * Each button is an explicit PendingIntent to MainActivity with [ACTION] and a tool id; nothing new is exported.
 * MainActivity accepts only the ids in [tools] (any app can start the launcher activity) and hands the id to
 * Flutter, which opens the tool through its own router. The labels come from Flutter (the app's translations) and
 * are kept here so [QuickActionsReceiver] can post the notification again after a reboot or an app update.
 */
object QuickActions {
    const val ACTION = "com.pdfnova.app.QUICK_ACTION"
    private const val EXTRA_TOOL = "tool"
    const val DISMISS = "com.pdfnova.app.QUICK_ACTION_DISMISS"
    private const val CHANNEL = "quick_actions"
    private const val NOTIFICATION_ID = 21
    private const val PREFS = "quick_actions"

    /** Tool id (lib/features/tools/tool_registry.dart) -> button and label views. */
    private val tools = listOf(
        Triple("scan", R.id.qa_scan, R.id.qa_scan_label),
        Triple("edit_text", R.id.qa_edit, R.id.qa_edit_label),
        Triple("sign", R.id.qa_sign, R.id.qa_sign_label),
        Triple("ask_pdf", R.id.qa_ask, R.id.qa_ask_label),
    )

    /** The tool a quick-action tap asks for, or null (another intent, or an id that is not one of ours). */
    fun toolOf(intent: Intent?): String? {
        if (intent?.action != ACTION) return null
        val tool = intent.getStringExtra(EXTRA_TOOL)
        return tool?.takeIf { t -> tools.any { it.first == t } }
    }

    /** [labels] (title, channel, close and one per tool id) shows it and remembers it; null removes it for good. */
    fun set(context: Context, labels: Map<String, String>?) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (labels == null) {
            prefs.edit().clear().apply()
            context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION_ID)
            return
        }
        prefs.edit().putString("labels", JSONObject(labels).toString()).apply()
        post(context, labels)
    }

    /** After a reboot or an update: posts it again only when the user turned it on. */
    fun restore(context: Context) {
        val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("labels", null) ?: return
        val o = JSONObject(json)
        post(context, o.keys().asSequence().associateWith { o.getString(it) })
    }

    /** Hides it until the app starts again (the Settings switch stays on). */
    fun dismiss(context: Context) = context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION_ID)

    private fun post(context: Context, labels: Map<String, String>) {
        val nm = context.getSystemService(NotificationManager::class.java)
        if (!nm.areNotificationsEnabled()) return // Android 13+ permission refused, or notifications blocked
        val immutable = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        fun open(tool: String?, code: Int): PendingIntent {
            val i = Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (tool != null) i.setAction(ACTION).putExtra(EXTRA_TOOL, tool)
            return PendingIntent.getActivity(context, code, i, immutable)
        }
        val views = RemoteViews(context.packageName, R.layout.quick_actions)
        tools.forEachIndexed { n, (tool, button, label) ->
            views.setTextViewText(label, labels[tool] ?: tool)
            views.setOnClickPendingIntent(button, open(tool, n + 1))
        }
        val close = Intent(context, QuickActionsReceiver::class.java).setAction(DISMISS)
        views.setOnClickPendingIntent(R.id.qa_close, PendingIntent.getBroadcast(context, 0, close, immutable))
        views.setContentDescription(R.id.qa_close, labels["close"])

        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(CHANNEL, labels["channel"] ?: "Quick actions", NotificationManager.IMPORTANCE_LOW).apply {
                setSound(null, null)
                enableVibration(false)
                setShowBadge(false)
            }
            nm.createNotificationChannel(channel) // also renames it when the app language changed
            Notification.Builder(context, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context).setPriority(Notification.PRIORITY_LOW)
        }
        val notification = builder
            .setSmallIcon(R.drawable.ic_stat_pdfnova)
            .setColor(context.getColor(R.color.notification_accent)) // brand crimson; the small icon is a white vector silhouette (res/drawable/ic_stat_pdfnova.xml, tool/branding/make_notification_icon.py)
            .setContentTitle(labels["title"])
            .setCustomContentView(views)
            .setStyle(Notification.DecoratedCustomViewStyle())
            .setContentIntent(open(null, 0))
            .setOngoing(true) // a toolbar: the close button removes it (Android 14+ also lets a swipe do it)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setLocalOnly(true)
            .build()
        nm.notify(NOTIFICATION_ID, notification)
    }
}

/** Close button, and the reboot / app update re-post. Not exported: only the system and PDF NOVA's own intents reach it. */
class QuickActionsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            QuickActions.DISMISS -> QuickActions.dismiss(context)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED -> QuickActions.restore(context)
        }
    }
}
