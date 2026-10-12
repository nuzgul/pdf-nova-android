package com.pdfnova.app

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import java.io.FileOutputStream

/**
 * Round 15: the scanner's photos decoded natively (libjpeg-turbo, DCT-scaled by inSampleSize) instead of in Dart, where
 * a 12 MP decode took about a second: upright (EXIF orientation applied), long edge at most [maxEdge] (0 = full size),
 * optionally saved as a JPEG, returned as packed RGB rows for the Dart scan pipeline (scan_processing.dart).
 */
object ScanImages {
    fun decodeRgb(path: String, maxEdge: Int, jpegOut: String?, quality: Int): Map<String, Any> {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0) { "undecodable" }
        var sample = 1
        if (maxEdge > 0) while (maxOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxEdge) sample *= 2
        val src = BitmapFactory.decodeFile(path, BitmapFactory.Options().apply {
            inSampleSize = sample
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }) ?: error("undecodable")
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
        try {
            if (jpegOut != null) FileOutputStream(jpegOut).use { bmp.compress(Bitmap.CompressFormat.JPEG, quality, it) }
            val w = bmp.width
            val h = bmp.height
            val rgb = ByteArray(w * h * 3)
            val row = IntArray(w)
            var o = 0
            for (y in 0 until h) {
                bmp.getPixels(row, 0, w, 0, y, w, 1)
                for (c in row) {
                    rgb[o++] = (c shr 16).toByte()
                    rgb[o++] = (c shr 8).toByte()
                    rgb[o++] = c.toByte()
                }
            }
            return mapOf("width" to w, "height" to h, "rgb" to rgb)
        } finally {
            bmp.recycle()
        }
    }
}
