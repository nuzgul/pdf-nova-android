package com.pdfnova.app

import android.annotation.SuppressLint
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.print.PdfConvert
import android.print.PrintAttributes
import android.provider.OpenableColumns
import android.view.ViewGroup
import android.net.http.SslError
import android.webkit.SslErrorHandler
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import com.google.android.gms.common.moduleinstall.ModuleInstall
import com.google.android.gms.common.moduleinstall.ModuleInstallRequest
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.googlecode.tesseract.android.TessBaseAPI
import java.io.File
import java.util.concurrent.Executors

/**
 * Receives PDFs opened from other apps (ACTION_VIEW) or shared to PDF NOVA (ACTION_SEND).
 * The content:// stream is copied into the app cache (no broad storage permission needed)
 * and the local path is handed to Flutter over the "pdfnova/intent" channel.
 */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null
    private val ocrExecutor = Executors.newSingleThreadExecutor()
    private val scanExecutor = Executors.newSingleThreadExecutor() // round 15: scan photo decoding, not behind OCR jobs
    // Incoming files are copied here, never on the UI thread (a slow or endless provider stream would freeze the app);
    // single thread, so consumeInitialFile runs after the start-up copy.
    private val importExecutor = Executors.newSingleThreadExecutor()
    private val saveExecutor = Executors.newSingleThreadExecutor() // "Save as" never waits behind an OCR job
    private var restored = false // recreated by Android (process death, config change): the launch intent was handled
    @Volatile private var pendingPath: String? = null
    private var pendingTool: String? = null // quick-actions notification tap that started the app (QuickActions.kt)
    private var pendingPick: MethodChannel.Result? = null

    // System folder picker; the chosen folder stays writable across restarts (persisted permission).
    private val pickTree = registerForActivityResult(androidx.activity.result.contract.ActivityResultContracts.OpenDocumentTree()) { uri ->
        val result = pendingPick ?: return@registerForActivityResult
        pendingPick = null
        if (uri == null) return@registerForActivityResult result.success(null)
        try {
            contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            result.success(mapOf("uri" to uri.toString(), "label" to PublicStorage.treeLabel(this, uri)))
        } catch (e: Exception) {
            result.error("folder", e.javaClass.simpleName, null)
        }
    }

    // System "Save as" (SAF create document): the copy streams from the file, never whole in memory (files up to 512 MiB).
    private var pendingSave: Pair<MethodChannel.Result, File>? = null
    private val createDoc = registerForActivityResult(androidx.activity.result.contract.ActivityResultContracts.StartActivityForResult()) { r ->
        val (result, src) = pendingSave ?: run {
            // Recreated while the system "Save as" was open (process death, "Don't keep activities"): the source and
            // Dart's call went with the old activity. The empty document the picker created goes; a file the user
            // chose to replace (not empty) is left alone (audit 2026-11-21).
            val uri = r.data?.data
            if (r.resultCode == RESULT_OK && uri != null) {
                saveExecutor.execute {
                    try {
                        val empty = contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { c -> c.moveToFirst() && !c.isNull(0) && c.getLong(0) == 0L } ?: false
                        if (empty) android.provider.DocumentsContract.deleteDocument(contentResolver, uri)
                    } catch (_: Exception) {}
                }
            }
            return@registerForActivityResult
        }
        pendingSave = null
        val uri = r.data?.data
        if (r.resultCode != RESULT_OK || uri == null) return@registerForActivityResult result.success(null)
        saveExecutor.execute {
            // Replacing a file the user picked in the system dialog: the picker returns the EXISTING document. Its size
            // is read first, so a failure deletes only a document this save created, never the user's file (audit
            // 2026-11-21: a missing source deleted the original before a byte was written).
            val existed = try {
                contentResolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { c -> c.moveToFirst() && !c.isNull(0) && c.getLong(0) > 0 } ?: false
            } catch (_: Exception) { true }
            try {
                src.inputStream().use { input ->
                    // "wt" truncates; "w" may keep the old tail after a shorter copy (a corrupt PDF reported as saved).
                    val out = (try { contentResolver.openOutputStream(uri, "wt") } catch (_: Exception) { null })
                        ?: contentResolver.openOutputStream(uri, "w") ?: throw java.io.IOException("no stream")
                    out.use { input.copyTo(it, 1 shl 16) }
                }
                runOnUiThread { result.success(uri.toString()) }
            } catch (e: Exception) {
                if (!existed) try { android.provider.DocumentsContract.deleteDocument(contentResolver, uri) } catch (_: Exception) {} // no half-written copy
                runOnUiThread { result.error("save", e.javaClass.simpleName, null) }
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        restored = savedInstanceState != null
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        NativeExtras.register(flutterEngine.dartExecutor.binaryMessenger) // keystore + audio (NativeExtras.kt)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pdfnova/intent").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumeInitialFile" -> importExecutor.execute {
                        val path = pendingPath
                        pendingPath = null
                        runOnUiThread { result.success(path) }
                    }
                    "consumeQuickAction" -> { result.success(pendingTool); pendingTool = null }
                    // Quick-actions notification: the labels show it, null removes it (Settings switch).
                    "quickActions" -> {
                        QuickActions.set(this@MainActivity, (call.arguments as? Map<*, *>)?.entries?.associate { "${it.key}" to "${it.value}" })
                        result.success(null)
                    }
                    "storageInfo" -> {
                        val s = StatFs(filesDir.path)
                        result.success(mapOf("free" to s.availableBytes, "total" to s.totalBytes))
                    }
                    "sdkInt" -> result.success(android.os.Build.VERSION.SDK_INT)
                    // Business card → the contacts app's "new contact" form, filled in; the user saves it there (no
                    // contacts permission). False: no contacts app.
                    "addContact" -> {
                        val a = call.arguments as? Map<*, *> ?: return@setMethodCallHandler result.error("args", "missing", null)
                        fun list(k: String) = (a[k] as? List<*>)?.mapNotNull { it as? String }.orEmpty()
                        val i = Intent(android.provider.ContactsContract.Intents.Insert.ACTION)
                            .setType(android.provider.ContactsContract.RawContacts.CONTENT_TYPE)
                            .putExtra("finishActivityOnSaveCompleted", true)
                        val one = mapOf(
                            "name" to android.provider.ContactsContract.Intents.Insert.NAME,
                            "company" to android.provider.ContactsContract.Intents.Insert.COMPANY,
                            "title" to android.provider.ContactsContract.Intents.Insert.JOB_TITLE,
                            "address" to android.provider.ContactsContract.Intents.Insert.POSTAL,
                        )
                        for ((key, extra) in one) (a[key] as? String)?.let { i.putExtra(extra, it) }
                        listOf(
                            android.provider.ContactsContract.Intents.Insert.PHONE,
                            android.provider.ContactsContract.Intents.Insert.SECONDARY_PHONE,
                            android.provider.ContactsContract.Intents.Insert.TERTIARY_PHONE,
                        ).zip(list("phones")).forEach { (extra, v) -> i.putExtra(extra, v) }
                        listOf(
                            android.provider.ContactsContract.Intents.Insert.EMAIL,
                            android.provider.ContactsContract.Intents.Insert.SECONDARY_EMAIL,
                            android.provider.ContactsContract.Intents.Insert.TERTIARY_EMAIL,
                        ).zip(list("emails")).forEach { (extra, v) -> i.putExtra(extra, v) }
                        val sites = list("websites").map { url ->
                            android.content.ContentValues().apply {
                                put(android.provider.ContactsContract.Data.MIMETYPE, android.provider.ContactsContract.CommonDataKinds.Website.CONTENT_ITEM_TYPE)
                                put(android.provider.ContactsContract.CommonDataKinds.Website.URL, url)
                            }
                        }
                        if (sites.isNotEmpty()) i.putParcelableArrayListExtra(android.provider.ContactsContract.Intents.Insert.DATA, ArrayList(sites))
                        try {
                            startActivity(i)
                            result.success(true)
                        } catch (e: android.content.ActivityNotFoundException) {
                            result.success(false)
                        }
                    }
                    // App lock on: no snapshot of PDF NOVA in the recent-apps screen (Android 13+; older versions rely
                    // on the lock gate's cover, drawn when the app stops being in front).
                    // A secret (the vault code) on the clipboard: Android 13+ hides it in the copy preview and keyboard
                    // suggestions (ClipDescription.EXTRA_IS_SENSITIVE).
                    "copySensitive" -> {
                        val clip = android.content.ClipData.newPlainText("", call.arguments as String)
                        clip.description.extras = android.os.PersistableBundle().apply {
                            putBoolean("android.content.extra.IS_SENSITIVE", true)
                        }
                        (getSystemService(CLIPBOARD_SERVICE) as android.content.ClipboardManager).setPrimaryClip(clip)
                        result.success(null)
                    }
                    "hideInRecents" -> {
                        if (android.os.Build.VERSION.SDK_INT >= 33) setRecentsScreenshotEnabled(call.arguments != true)
                        result.success(null)
                    }
                    // The in-app theme for the system splash on the next launch (Android 12+; 0 auto, 1 light, 2 dark),
                    // so it already has the intro video's colour when the user's choice differs from the system's.
                    "splashNightMode" -> {
                        if (android.os.Build.VERSION.SDK_INT >= 31) {
                            val mode = when (call.arguments as? Int) {
                                1 -> android.app.UiModeManager.MODE_NIGHT_NO
                                2 -> android.app.UiModeManager.MODE_NIGHT_YES
                                else -> android.app.UiModeManager.MODE_NIGHT_AUTO
                            }
                            val ui = getSystemService(android.app.UiModeManager::class.java)
                            if (ui.nightMode != mode) ui.setApplicationNightMode(mode)
                        }
                        result.success(null)
                    }
                    // Battery saver: the background animation stays still (lib/core/design_system/decor.dart).
                    // AdMob: an emulator always gets test ads; a phone only when its test id (MD5 of ANDROID_ID, the id the
                    // SDK logs) is listed in PDFNOVA_ADMOB_TEST_DEVICES (lib/core/config/app_config.dart AdConfig).
                    "adsDevice" -> {
                        @SuppressLint("HardwareIds")
                        val androidId = android.provider.Settings.Secure.getString(contentResolver, android.provider.Settings.Secure.ANDROID_ID) ?: ""
                        val md5 = java.security.MessageDigest.getInstance("MD5").digest(androidId.toByteArray()).joinToString("") { "%02X".format(it) }
                        val b = android.os.Build.FINGERPRINT + "|" + android.os.Build.HARDWARE + "|" + android.os.Build.PRODUCT
                        val emulator = listOf("generic", "goldfish", "ranchu", "sdk_gphone", "emulator").any { b.contains(it) }
                        result.success(mapOf("emulator" to emulator, "testId" to md5))
                    }
                    // Round 15: a scan photo decoded natively (ScanImages): upright RGBA, long edge ≤ maxEdge (0 = full),
                    // optionally saved as JPEG at jpegOut.
                    "scanDecode" -> {
                        val path = call.argument<String>("path") ?: return@setMethodCallHandler result.error("args", "missing", null)
                        val maxEdge = call.argument<Int>("maxEdge") ?: 0
                        val jpegOut = call.argument<String>("jpegOut")
                        val quality = call.argument<Int>("quality") ?: 90
                        scanExecutor.execute {
                            try {
                                val r = ScanImages.decodeRgba(path, maxEdge, jpegOut, quality)
                                runOnUiThread { result.success(r) }
                            } catch (e: Throwable) { // OutOfMemoryError included: Dart falls back to its own decoder
                                runOnUiThread { result.error("decode", e.javaClass.simpleName, null) }
                            }
                        }
                    }
                    // Round 23: page pixels (B, G, R, A) as a JPEG, natively (ScanImages.encodeJpeg).
                    "encodeJpeg" -> {
                        val bgra = call.argument<ByteArray>("bgra") ?: return@setMethodCallHandler result.error("args", "missing", null)
                        val width = call.argument<Int>("width") ?: 0
                        val height = call.argument<Int>("height") ?: 0
                        val quality = call.argument<Int>("quality") ?: 85
                        scanExecutor.execute {
                            try {
                                val jpeg = ScanImages.encodeJpeg(bgra, width, height, quality)
                                runOnUiThread { result.success(jpeg) }
                                // The page's 35 MB copy is garbage now; ART collects such large arrays late, so OCR of
                                // many pages stacked them (+90 MB Java heap, round 23): collect now (a few ms here).
                                Runtime.getRuntime().gc()
                            } catch (e: Throwable) { // OutOfMemoryError included: Dart encodes it instead
                                runOnUiThread { result.error("encode", e.javaClass.simpleName, null) }
                            }
                        }
                    }
                    "powerSave" -> result.success((getSystemService(POWER_SERVICE) as android.os.PowerManager).isPowerSaveMode)
                    // Round 14: Google's document scanner (ML Kit, a Play services module) is installed and ready. The
                    // scanner switches to it by itself only then; otherwise Play services fetches it in the background
                    // (no UI) for a later visit. No Play services at all: false.
                    "googleScannerReady" -> try {
                        val api = GmsDocumentScanning.getClient(GmsDocumentScannerOptions.Builder().build())
                        val modules = ModuleInstall.getClient(this@MainActivity)
                        modules.areModulesAvailable(api)
                            .addOnSuccessListener {
                                if (!it.areModulesAvailable()) modules.installModules(ModuleInstallRequest.newBuilder().addApi(api).build())
                                result.success(it.areModulesAvailable())
                            }
                            .addOnFailureListener { result.success(false) }
                    } catch (e: Exception) {
                        result.success(false)
                    }
                    "appVersion" -> {
                        val p = packageManager.getPackageInfo(packageName, 0)
                        @Suppress("DEPRECATION")
                        val code = if (android.os.Build.VERSION.SDK_INT >= 28) p.longVersionCode else p.versionCode.toLong()
                        result.success(mapOf("name" to (p.versionName ?: ""), "code" to code, "device" to "${android.os.Build.MANUFACTURER} ${android.os.Build.MODEL}"))
                    }
                    // User-visible copies (PublicStorage.kt): Documents/<folder>/<sub> or a folder the user picked.
                    "publish" -> {
                        val path = call.argument<String>("path")
                        val name = call.argument<String>("name")
                        val mime = call.argument<String>("mime") ?: "application/octet-stream"
                        val dir = call.argument<String>("dir")
                        val tree = call.argument<String>("tree")
                        if (path == null || name == null || dir == null) return@setMethodCallHandler result.error("args", "missing", null)
                        if (tree == null && android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.Q) {
                            return@setMethodCallHandler result.error("unsupported", "pick a folder", null)
                        }
                        ocrExecutor.execute {
                            try {
                                val shown = if (tree != null) PublicStorage.publishToTree(this@MainActivity, Uri.parse(tree), dir, File(path), name, mime)
                                            else PublicStorage.publish(this@MainActivity, File(path), name, mime, dir)
                                runOnUiThread { result.success(shown) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("save", e.javaClass.simpleName, null) }
                            }
                        }
                    }
                    "pickFolder" -> {
                        if (pendingPick != null) return@setMethodCallHandler result.error("busy", "picker open", null)
                        pendingPick = result
                        try {
                            pickTree.launch(null)
                        } catch (e: Exception) {
                            pendingPick = null
                            result.error("picker", e.javaClass.simpleName, null)
                        }
                    }
                    "saveAs" -> {
                        val path = call.argument<String>("path")
                        val name = call.argument<String>("name")
                        if (path == null || name == null) return@setMethodCallHandler result.error("args", "missing", null)
                        if (pendingSave != null) return@setMethodCallHandler result.error("busy", "picker open", null)
                        pendingSave = result to File(path)
                        try {
                            createDoc.launch(Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                                .setType(call.argument<String>("mime") ?: "application/octet-stream").putExtra(Intent.EXTRA_TITLE, name))
                        } catch (e: Exception) {
                            pendingSave = null
                            result.error("picker", e.javaClass.simpleName, null)
                        }
                    }
                    "reveal" -> {
                        val tree = call.argument<String>("tree")?.let(Uri::parse)
                        result.success(PublicStorage.reveal(this@MainActivity, call.argument<String>("shown"), tree, call.argument<String>("dir") ?: ""))
                    }
                    "folderAccess" -> {
                        val tree = call.argument<String>("tree") ?: return@setMethodCallHandler result.error("args", "missing", null)
                        result.success(PublicStorage.hasAccess(this@MainActivity, Uri.parse(tree)))
                    }
                    "migrateFolder" -> {
                        val from = call.argument<String>("from")
                        val to = call.argument<String>("to")
                        if (from == null || to == null || android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.Q) return@setMethodCallHandler result.success(0)
                        ocrExecutor.execute {
                            val n = try { PublicStorage.migrate(this@MainActivity, from, to) } catch (e: Exception) { 0 }
                            runOnUiThread { result.success(n) }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }
        val startIntent = intent
        // Android hands the same launch intent again when it recreates the activity (back from Recents after the
        // process was killed, some configuration changes): that file was imported then, so it is not imported again
        // (audit 2026-11-21: duplicates, a deleted document coming back, the viewer reopening over the user's work).
        val replay = restored || (startIntent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
        if (!replay) importExecutor.execute { pendingPath = importFrom(startIntent) }
        pendingTool = if (replay) null else QuickActions.toolOf(intent)

        // On-device Tesseract OCR (hOCR with word boxes). Runs off the main thread; data never leaves the app.
        // Web page -> PDF with Android's own print pipeline. The phone loads the page itself.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pdfnova/web").setMethodCallHandler { call, result ->
            if (call.method != "toPdf") return@setMethodCallHandler result.notImplemented()
            val url = call.argument<String>("url") ?: return@setMethodCallHandler result.error("args", "missing", null)
            val mils = call.argument<Int>("marginMils") ?: if (call.argument<Boolean>("margins") != false) 500 else 0
            webToPdf(url, result, call.argument<Boolean>("letter") == true, call.argument<Boolean>("landscape") == true, mils, call.argument<String>("script"))
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pdfnova/tesseract").setMethodCallHandler { call, result ->
            if (call.method != "hocr") return@setMethodCallHandler result.notImplemented()
            val image = call.argument<String>("imagePath")
            val dataPath = call.argument<String>("dataPath") // parent dir of tessdata/
            val lang = call.argument<String>("language") ?: "eng"
            if (image == null || dataPath == null) return@setMethodCallHandler result.error("args", "missing", null)
            ocrExecutor.execute {
                var api: TessBaseAPI? = null
                try {
                    api = TessBaseAPI()
                    if (!api.init(dataPath, lang)) {
                        runOnUiThread { result.error("init", "tesseract init failed", null) }
                        return@execute
                    }
                    api.setPageSegMode(TessBaseAPI.PageSegMode.PSM_AUTO)
                    // The Arabic model reads text lines of about 13-24 px well and falls apart above ~25 px (normal
                    // text on a 300 DPI scan is ~30 px). Measure the page's line height, read the page scaled to
                    // three line heights in that range, and keep the reading Tesseract is most sure of.
                    val full = BitmapFactory.decodeFile(image) ?: throw IllegalArgumentException("image")
                    val lineHeight = medianLineHeight(full)
                    val scales = listOf(13.0, 18.0, 24.0).map { t -> if (lineHeight != null && lineHeight > t * 1.33) (t / lineHeight).coerceAtLeast(0.12) else 1.0 }.distinct()
                    var best = "" to 1.0
                    var bestScore = -1.0
                    for (scale in scales) {
                        val bmp = if (scale < 1.0) downscale(full, scale) else full
                        api.setImage(bmp)
                        val hocr = api.getHOCRText(0) ?: ""
                        if (bmp !== full) bmp.recycle()
                        val score = hocrScore(hocr)
                        if (score > bestScore) {
                            best = hocr to scale
                            bestScore = score
                        }
                    }
                    full.recycle()
                    runOnUiThread { result.success(mapOf("hocr" to best.first, "scale" to best.second)) }
                } catch (e: Throwable) {
                    runOnUiThread { result.error("ocr", e.javaClass.simpleName, null) }
                } finally {
                    api?.recycle()
                }
            }
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun webToPdf(url: String, result: MethodChannel.Result, letter: Boolean, landscape: Boolean, marginMils: Int, script: String?) {
        val main = Handler(Looper.getMainLooper())
        // Attached (invisible, behind Flutter) so Chromium lays the page out; an unattached WebView may never finish.
        val web = WebView(this)
        web.alpha = 0f
        web.settings.javaScriptEnabled = true // many pages build their content with JS; no JS bridge is exposed
        web.settings.allowFileAccess = false
        web.settings.allowContentAccess = false
        (window.decorView as ViewGroup).addView(web, 0, FrameLayout.LayoutParams(1080, 1527))
        var finished = false
        fun finish(block: () -> Unit) {
            if (finished) return
            finished = true
            block()
            (web.parent as? ViewGroup)?.removeView(web)
            web.destroy()
        }
        main.postDelayed({ finish { result.error("timeout", "page did not finish loading", null) } }, 45_000)
        web.webViewClient = object : WebViewClient() {
            private var printed = false

            // Offline, unknown host, refused connection: the WebView shows its own error page and still calls
            // onPageFinished, which printed that page as the user's PDF (audit 2026-11-21).
            // Posted, not run here: finish() destroys the WebView, which must not happen inside its own callback.
            override fun onReceivedError(view: WebView, request: WebResourceRequest, error: WebResourceError) {
                if (request.isForMainFrame) main.post { finish { result.error("network", "load failed", null) } }
            }

            override fun onReceivedSslError(view: WebView, handler: SslErrorHandler, error: SslError) {
                handler.cancel()
                main.post { finish { result.error("network", "ssl", null) } }
            }

            // Only web pages: an intent:, file: or other link out of the page is not followed.
            override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean =
                request.url.scheme != "https" && request.url.scheme != "http"
            override fun onPageFinished(view: WebView, loadedUrl: String) {
                if (printed || finished) return
                printed = true
                // Let late layout/images settle, apply the capture options (reader view, banners, accordions), print.
                main.postDelayed({
                    if (finished) return@postDelayed
                    if (script.isNullOrEmpty()) printNow(view) else view.evaluateJavascript(script) { main.postDelayed({ if (!finished) printNow(view) }, 700) }
                }, 1200)
            }

            private fun printNow(view: WebView) {
                    val title = view.title
                    val size = if (letter) PrintAttributes.MediaSize.NA_LETTER else PrintAttributes.MediaSize.ISO_A4
                    val m = marginMils.coerceIn(0, 1000) // mils
                    val attrs = PrintAttributes.Builder()
                        .setMediaSize(if (landscape) size.asLandscape() else size.asPortrait())
                        .setResolution(PrintAttributes.Resolution("pdf", "pdf", 300, 300))
                        .setMinMargins(PrintAttributes.Margins(m, m, m, m))
                        .build()
                    PdfConvert.print(this@MainActivity, view.createPrintDocumentAdapter("pdfnova"), attrs, object : PdfConvert.Result {
                        override fun onSuccess(file: File) {
                            val bytes = try { file.readBytes() } catch (e: Exception) { null }
                            finish { if (bytes == null || bytes.isEmpty()) result.error("empty", "no pages", null) else result.success(mapOf("pdf" to bytes, "title" to title)) }
                        }
                        override fun onError(message: String) = finish { result.error("print", message, null) }
                    })
            }
        }
        web.loadUrl(url)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        QuickActions.toolOf(intent)?.let {
            channel?.invokeMethod("toolOpened", it)
            return
        }
        importExecutor.execute {
            val path = importFrom(intent) ?: return@execute
            runOnUiThread { channel?.invokeMethod("fileOpened", path) }
        }
    }

    private fun importFrom(intent: Intent?): String? {
        if (intent == null) return null
        val uri: Uri? = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> @Suppress("DEPRECATION") intent.getParcelableExtra(Intent.EXTRA_STREAM)
            else -> null
        }
        // Only content:// from other apps: a file:// path could name PDF NOVA's own private files, and a content:// URI
        // of PDF NOVA's own (non-exported) providers would make it read its own files on the sender's behalf.
        if (uri == null || uri.scheme != "content" || isOwnProvider(uri)) return null
        var out: File? = null
        return try {
            // One folder per import: two files with the same name never overwrite (or delete) each other; the
            // temp-file sweep removes the emptied folders (TemporaryFileManager.purge).
            val dir = File(File(cacheDir, "incoming"), java.util.UUID.randomUUID().toString()).apply { mkdirs() }
            out = File(dir, safeName(displayName(uri), extensionOf(intent.type ?: contentResolver.getType(uri))))
            contentResolver.openInputStream(uri)?.use { input ->
                out.outputStream().use { copyCapped(input, it) }
            } ?: return IMPORT_FAILED
            out.absolutePath
        } catch (e: Exception) {
            out?.delete() // no half copy left in cache/incoming
            // Sent in place of the path: Flutter says why (incomingFailure). Never log the URI/path.
            if (e is TooLargeException) IMPORT_TOO_LARGE else IMPORT_FAILED
        }
    }

    private class TooLargeException : java.io.IOException("too large")

    /** Same cap as the Dart import (AppConfig.maxImportBytes): a stream past it is refused, not copied to the end. */
    private fun copyCapped(input: java.io.InputStream, output: java.io.OutputStream) {
        val buf = ByteArray(64 * 1024)
        var total = 0L
        while (true) {
            val n = input.read(buf)
            if (n < 0) return
            total += n
            if (total > MAX_IMPORT_BYTES) throw TooLargeException()
            output.write(buf, 0, n)
        }
    }

    @Suppress("DEPRECATION")
    private fun isOwnProvider(uri: Uri): Boolean =
        // "0@authority" (user-qualified, e.g. a work-profile share): the provider is the part after '@'.
        packageManager.resolveContentProvider((uri.authority ?: return true).substringAfterLast('@'), 0)?.packageName == packageName

    private fun displayName(uri: Uri): String {
        if (uri.scheme == "content") {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(0)?.let { return it }
            }
        }
        return uri.lastPathSegment ?: "document.pdf"
    }

    /** The file extension Flutter converts from (round 20: Office and text files open too); PDF otherwise. */
    private fun extensionOf(mime: String?): String = when (mime) {
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document" -> "docx"
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" -> "xlsx"
        "application/vnd.openxmlformats-officedocument.presentationml.presentation" -> "pptx"
        "text/plain" -> "txt"
        else -> "pdf"
    }

    /** Strips path separators and control chars so a hostile name cannot escape the cache dir; ends in [ext]. */
    private fun safeName(raw: String, ext: String): String {
        val base = raw.substringAfterLast('/').substringAfterLast('\\')
            .replace(Regex("[\\u0000-\\u001f<>:\"|?*]"), "_").trim().trimStart('.')
            .take(120).ifEmpty { "document" }
        var name = if (base.lowercase().endsWith(".$ext")) base else "$base.$ext"
        // The file system's limit is 255 bytes: 120 CJK characters are 360. Cut before the extension, never inside a
        // surrogate pair.
        while (name.toByteArray().size > 255) {
            val stem = name.removeSuffix(".$ext")
            if (stem.length <= 1) break
            val cut = if (Character.isLowSurrogate(stem.last())) 2 else 1
            name = stem.dropLast(cut) + ".$ext"
        }
        return name
    }

    /** [src] scaled by [k] < 1 in halving steps, so each bilinear pass averages its pixels (one big bilinear step
     *  skips pixels and breaks thin strokes). */
    private fun downscale(src: Bitmap, k: Double): Bitmap {
        var cur = src
        var left = k
        while (left < 0.5) {
            val next = Bitmap.createScaledBitmap(cur, (cur.width / 2).coerceAtLeast(1), (cur.height / 2).coerceAtLeast(1), true)
            if (cur !== src) cur.recycle()
            cur = next
            left *= 2
        }
        val out = Bitmap.createScaledBitmap(cur, (cur.width * left).toInt().coerceAtLeast(1), (cur.height * left).toInt().coerceAtLeast(1), true)
        if (cur !== src && cur !== out) cur.recycle()
        return out
    }

    /** How much readable text an hOCR result holds: each word's length weighted by Tesseract's confidence in it.
     *  Short, doubtful fragments (a misread line) count little; a complete, confident reading counts most. */
    private fun hocrScore(hocr: String): Double =
        Regex("x_wconf (\\d+)[^>]*>([^<]*)</span>").findAll(hocr).sumOf { m -> m.groupValues[1].toDouble() / 100 * m.groupValues[2].trim().length }

    /** Median height in pixels of the page's text lines (bands of rows holding ink), or null when there are none. */
    private fun medianLineHeight(bmp: Bitmap): Int? {
        val step = maxOf(1, bmp.width / 800)
        val samples = bmp.width / step
        val row = IntArray(bmp.width)
        val bands = mutableListOf<Int>()
        var start = -1
        for (y in 0..bmp.height) {
            var ink = false
            if (y < bmp.height) {
                bmp.getPixels(row, 0, bmp.width, 0, y, bmp.width, 1)
                var dark = 0
                var x = 0
                while (x < bmp.width) {
                    val c = row[x]
                    if (((c shr 16 and 255) * 3 + (c shr 8 and 255) * 6 + (c and 255)) / 10 < 120) dark++
                    x += step
                }
                ink = dark >= samples / 100 + 1 && dark < samples * 6 / 10 // text, not specks or a solid bar
            }
            if (ink && start < 0) start = y
            if (!ink && start >= 0) {
                if (y - start >= 6) bands += y - start
                start = -1
            }
        }
        if (bands.isEmpty()) return null
        bands.sort()
        return bands[bands.size / 2]
    }

    private companion object {
        const val MAX_IMPORT_BYTES = 512L * 1024 * 1024
        // A file that could not be copied, sent instead of its path (a path starts with "/").
        const val IMPORT_TOO_LARGE = "!tooLarge"
        const val IMPORT_FAILED = "!failed"
    }
}
