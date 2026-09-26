package com.paperly.mobile

import android.annotation.SuppressLint
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.print.PdfConvert
import android.print.PrintAttributes
import android.provider.OpenableColumns
import android.view.ViewGroup
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.googlecode.tesseract.android.TessBaseAPI
import java.io.File
import java.util.concurrent.Executors

/**
 * Receives PDFs opened from other apps (ACTION_VIEW) or shared to Paperly (ACTION_SEND).
 * The content:// stream is copied into the app cache (no broad storage permission needed)
 * and the local path is handed to Flutter over the "paperly/intent" channel.
 */
class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null
    private val ocrExecutor = Executors.newSingleThreadExecutor()
    private var pendingPath: String? = null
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

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paperly/intent").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumeInitialFile" -> { result.success(pendingPath); pendingPath = null }
                    "storageInfo" -> {
                        val s = StatFs(filesDir.path)
                        result.success(mapOf("free" to s.availableBytes, "total" to s.totalBytes))
                    }
                    "sdkInt" -> result.success(android.os.Build.VERSION.SDK_INT)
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
        pendingPath = importFrom(intent)

        // On-device Tesseract OCR (hOCR with word boxes). Runs off the main thread; data never leaves the app.
        // Web page -> PDF with Android's own print pipeline. The phone loads the page itself.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paperly/web").setMethodCallHandler { call, result ->
            if (call.method != "toPdf") return@setMethodCallHandler result.notImplemented()
            val url = call.argument<String>("url") ?: return@setMethodCallHandler result.error("args", "missing", null)
            webToPdf(url, result)
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "paperly/tesseract").setMethodCallHandler { call, result ->
            if (call.method != "hocr") return@setMethodCallHandler result.notImplemented()
            val image = call.argument<String>("imagePath")
            val dataPath = call.argument<String>("dataPath") // parent dir of tessdata/
            val lang = call.argument<String>("language") ?: "eng"
            if (image == null || dataPath == null) return@setMethodCallHandler result.error("args", "missing", null)
            ocrExecutor.execute {
                val api = TessBaseAPI()
                try {
                    if (!api.init(dataPath, lang)) {
                        runOnUiThread { result.error("init", "tesseract init failed", null) }
                        return@execute
                    }
                    api.setPageSegMode(TessBaseAPI.PageSegMode.PSM_AUTO)
                    api.setImage(File(image))
                    val hocr = api.getHOCRText(0)
                    runOnUiThread { result.success(hocr) }
                } catch (e: Exception) {
                    runOnUiThread { result.error("ocr", e.javaClass.simpleName, null) }
                } finally {
                    api.recycle()
                }
            }
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun webToPdf(url: String, result: MethodChannel.Result) {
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
            override fun onPageFinished(view: WebView, loadedUrl: String) {
                if (printed || finished) return
                printed = true
                // Let late layout/images settle before printing.
                main.postDelayed({
                    if (finished) return@postDelayed
                    val title = view.title
                    val attrs = PrintAttributes.Builder()
                        .setMediaSize(PrintAttributes.MediaSize.ISO_A4)
                        .setResolution(PrintAttributes.Resolution("pdf", "pdf", 300, 300))
                        .setMinMargins(PrintAttributes.Margins(500, 500, 500, 500))
                        .build()
                    PdfConvert.print(this@MainActivity, view.createPrintDocumentAdapter("paperly"), attrs, object : PdfConvert.Result {
                        override fun onSuccess(file: File) {
                            val bytes = try { file.readBytes() } catch (e: Exception) { null }
                            finish { if (bytes == null || bytes.isEmpty()) result.error("empty", "no pages", null) else result.success(mapOf("pdf" to bytes, "title" to title)) }
                        }
                        override fun onError(message: String) = finish { result.error("print", message, null) }
                    })
                }, 1200)
            }
        }
        web.loadUrl(url)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val path = importFrom(intent) ?: return
        channel?.invokeMethod("fileOpened", path)
    }

    private fun importFrom(intent: Intent?): String? {
        if (intent == null) return null
        val uri: Uri? = when (intent.action) {
            Intent.ACTION_VIEW -> intent.data
            Intent.ACTION_SEND -> @Suppress("DEPRECATION") intent.getParcelableExtra(Intent.EXTRA_STREAM)
            else -> null
        }
        // Only content:// from other apps: a file:// path could name Paperly's own private files.
        if (uri == null || uri.scheme != "content") return null
        return try {
            val dir = File(cacheDir, "incoming").apply { mkdirs() }
            val out = File(dir, safeName(displayName(uri)))
            contentResolver.openInputStream(uri)?.use { input ->
                out.outputStream().use { input.copyTo(it) }
            } ?: return null
            out.absolutePath
        } catch (e: Exception) {
            null // Surfaced in Flutter as "could not open file"; never log the URI/path.
        }
    }

    private fun displayName(uri: Uri): String {
        if (uri.scheme == "content") {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(0)?.let { return it }
            }
        }
        return uri.lastPathSegment ?: "document.pdf"
    }

    /** Strips path separators and control chars so a hostile name cannot escape the cache dir. */
    private fun safeName(raw: String): String {
        val base = raw.substringAfterLast('/').substringAfterLast('\\')
            .replace(Regex("[\\u0000-\\u001f<>:\"|?*]"), "_").trim().trimStart('.')
            .take(120).ifEmpty { "document" }
        return if (base.lowercase().endsWith(".pdf")) base else "$base.pdf"
    }
}
