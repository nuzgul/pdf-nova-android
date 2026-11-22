package com.pdfnova.app

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.SystemClock
import java.io.FileOutputStream
import java.nio.ByteBuffer

/**
 * Round 15: the scanner's photos decoded natively (libjpeg-turbo, DCT-scaled by inSampleSize) instead of in Dart, where
 * a 12 MP decode took about a second: upright (EXIF orientation applied), long edge at most [maxEdge] (0 = full size),
 * optionally saved as a JPEG, returned as RGBA bytes (one bulk copy; Dart drops the alpha off the UI thread).
 */
object ScanImages {
    fun decodeRgba(path: String, maxEdge: Int, jpegOut: String?, quality: Int): Map<String, Any> {
        val t0 = SystemClock.elapsedRealtime()
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0) { "undecodable" }
        var sample = 1
        if (maxEdge > 0) while (maxOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxEdge) sample *= 2
        val src = BitmapFactory.decodeFile(path, BitmapFactory.Options().apply {
            inSampleSize = sample
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }) ?: error("undecodable")
        val t1 = SystemClock.elapsedRealtime()
        val orientation = try {
            ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
        } catch (e: Exception) {
            ExifInterface.ORIENTATION_NORMAL
        }
        val m = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> m.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> m.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> m.setScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> { m.setRotate(90f); m.postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_ROTATE_90 -> m.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> { m.setRotate(-90f); m.postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_ROTATE_270 -> m.setRotate(-90f)
        }
        val long = maxOf(src.width, src.height)
        if (maxEdge in 1 until long) m.postScale(maxEdge.toFloat() / long, maxEdge.toFloat() / long)
        val bmp = if (m.isIdentity) src else Bitmap.createBitmap(src, 0, 0, src.width, src.height, m, true)
        if (bmp !== src) src.recycle()
        val t2 = SystemClock.elapsedRealtime()
        try {
            // compress() reports a full disk by returning false (the IOException is swallowed natively): a truncated
            // work JPEG must not become the page's picture (audit 2026-11-21); the Dart side then decodes it itself.
            if (jpegOut != null) FileOutputStream(jpegOut).use { check(bmp.compress(Bitmap.CompressFormat.JPEG, quality, it)) { "jpeg write failed" } }
            val t3 = SystemClock.elapsedRealtime()
            // ARGB_8888 pixels lie in memory as R, G, B, A bytes (opaque photos: alpha 255, nothing premultiplied).
            val rgba = ByteArray(bmp.byteCount)
            bmp.copyPixelsToBuffer(ByteBuffer.wrap(rgba))
            val t4 = SystemClock.elapsedRealtime()
            return mapOf(
                "width" to bmp.width, "height" to bmp.height, "stride" to bmp.rowBytes, "rgba" to rgba, "ms" to (t4 - t0).toInt(),
                "parts" to "decode ${t1 - t0} (1/$sample), turn ${t2 - t1}, jpeg ${t3 - t2}, copy ${t4 - t3}",
            )
        } finally {
            bmp.recycle()
        }
    }

    /**
     * Round 23: PDFium's B, G, R, A page pixels as a JPEG (libjpeg-turbo), for OCR and image exports — the Dart encoder
     * took seconds a 300 dpi page. Alpha is ignored (set opaque), as the Dart encoder does. [bgra] is this call's copy.
     */
    fun encodeJpeg(bgra: ByteArray, width: Int, height: Int, quality: Int): ByteArray {
        require(width > 0 && height > 0 && bgra.size >= width * height * 4) { "size" }
        var i = 0
        val end = width * height * 4
        while (i < end) { // ARGB_8888 holds R, G, B, A in memory
            val b = bgra[i]
            bgra[i] = bgra[i + 2]
            bgra[i + 2] = b
            bgra[i + 3] = -1
            i += 4
        }
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        try {
            bmp.copyPixelsFromBuffer(ByteBuffer.wrap(bgra, 0, end))
            val out = java.io.ByteArrayOutputStream(maxOf(64 * 1024, width * height / 8))
            check(bmp.compress(Bitmap.CompressFormat.JPEG, quality, out)) { "compress" }
            return out.toByteArray()
        } finally {
            bmp.recycle()
        }
    }
}
