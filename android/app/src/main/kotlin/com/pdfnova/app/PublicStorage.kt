package com.pdfnova.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.MediaStore
import androidx.annotation.RequiresApi
import java.io.File

/**
 * The user-visible copies of what PDF NOVA saves (docs/STORAGE.md). No storage permission is used:
 * - Android 10+: MediaStore, into Documents/<folder>/<subfolder> (Download/... if a device refuses Documents).
 * - A folder the user picked once with the system folder picker (any Android version): Storage Access Framework,
 *   through the persisted tree permission.
 */
object PublicStorage {
    /** Copies [src] to Documents/[relDir]/[name]; returns the path as shown in file managers ("Documents/PDF NOVA/PDF/a.pdf"). */
    @RequiresApi(Build.VERSION_CODES.Q)
    fun publish(ctx: Context, src: File, name: String, mime: String, relDir: String): String {
        val resolver = ctx.contentResolver
        val files = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        fun insert(collection: Uri, root: String): Pair<Uri, String>? = try {
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, name)
                put(MediaStore.MediaColumns.MIME_TYPE, mime)
                put(MediaStore.MediaColumns.RELATIVE_PATH, "$root/$relDir")
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
            resolver.insert(collection, values)?.let { it to root }
        } catch (e: IllegalArgumentException) {
            null // this device doesn't accept that folder for this file type
        }
        val (uri, root) = insert(files, Environment.DIRECTORY_DOCUMENTS)
            ?: insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, Environment.DIRECTORY_DOWNLOADS)
            ?: throw IllegalStateException("insert failed")
        try {
            resolver.openOutputStream(uri)!!.use { out -> src.inputStream().use { it.copyTo(out) } }
            resolver.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        return "$root/$relDir/${displayName(ctx, uri) ?: name}" // MediaStore renames duplicates ("a (1).pdf")
    }

    /** Copies [src] into [relDir] (created as needed) inside the picked folder [tree]; returns the shown path. */
    fun publishToTree(ctx: Context, tree: Uri, relDir: String, src: File, name: String, mime: String): String {
        val resolver = ctx.contentResolver
        var parent = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
        for (segment in relDir.split('/').filter { it.isNotEmpty() }) parent = childDir(ctx, tree, parent, segment)
        val doc = DocumentsContract.createDocument(resolver, parent, mime, name) ?: throw IllegalStateException("create failed")
        try {
            resolver.openOutputStream(doc)!!.use { out -> src.inputStream().use { it.copyTo(out) } }
        } catch (e: Exception) {
            DocumentsContract.deleteDocument(resolver, doc)
            throw e
        }
        return "${treeLabel(ctx, tree)}/$relDir/${displayName(ctx, doc) ?: name}"
    }

    private fun childDir(ctx: Context, tree: Uri, parent: Uri, name: String): Uri {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getDocumentId(parent))
        val cols = arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME, DocumentsContract.Document.COLUMN_MIME_TYPE)
        ctx.contentResolver.query(children, cols, null, null, null)?.use { c ->
            while (c.moveToNext()) {
                if (c.getString(1) == name && c.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR) {
                    return DocumentsContract.buildDocumentUriUsingTree(tree, c.getString(0))
                }
            }
        }
        return DocumentsContract.createDocument(ctx.contentResolver, parent, DocumentsContract.Document.MIME_TYPE_DIR, name)
            ?: throw IllegalStateException("mkdir failed")
    }

    /** "Documents/Work" for a folder on the phone, "SD card/Scans" on a card, else the folder's name. */
    fun treeLabel(ctx: Context, tree: Uri): String {
        val id = DocumentsContract.getTreeDocumentId(tree)
        if (tree.authority == "com.android.externalstorage.documents" && id.contains(':')) {
            val volume = id.substringBefore(':')
            val path = id.substringAfter(':').trim('/')
            val root = if (volume == "primary") "" else "SD card"
            return listOf(root, path).filter { it.isNotEmpty() }.joinToString("/").ifEmpty { "Internal storage" }
        }
        return displayName(ctx, DocumentsContract.buildDocumentUriUsingTree(tree, id)) ?: "Folder"
    }

    /**
     * Opens the system file manager on the folder a file was saved to: [shown] ("Documents/PDF NOVA/Signed") on the
     * phone's storage, or [relDir] inside the picked folder [tree]. False when no file manager can show a folder.
     */
    fun reveal(activity: Activity, shown: String?, tree: Uri?, relDir: String): Boolean {
        val folder = if (tree != null) {
            var dir = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
            for (segment in relDir.split('/').filter { it.isNotEmpty() }) dir = findChild(activity, tree, dir, segment) ?: break
            dir
        } else {
            DocumentsContract.buildDocumentUri("com.android.externalstorage.documents", "primary:" + (shown ?: return false).trim('/'))
        }
        val attempts = listOf(
            Intent(Intent.ACTION_VIEW).setDataAndType(folder, DocumentsContract.Document.MIME_TYPE_DIR),
            Intent("android.provider.action.BROWSE").setData(folder),
        )
        for (intent in attempts) {
            // Only a folder PDF NOVA holds a grant for (a picked folder) can be shared on; the Documents folder
            // is opened by the file manager with its own access.
            if (tree != null) intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            try {
                activity.startActivity(intent)
                return true
            } catch (e: ActivityNotFoundException) {
                // try the next way
            } catch (e: SecurityException) {
                // try the next way
            }
        }
        return false
    }

    private fun findChild(ctx: Context, tree: Uri, parent: Uri, name: String): Uri? {
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, DocumentsContract.getDocumentId(parent))
        val cols = arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME, DocumentsContract.Document.COLUMN_MIME_TYPE)
        return try {
            ctx.contentResolver.query(children, cols, null, null, null)?.use { c ->
                while (c.moveToNext()) {
                    if (c.getString(1) == name && c.getString(2) == DocumentsContract.Document.MIME_TYPE_DIR) return DocumentsContract.buildDocumentUriUsingTree(tree, c.getString(0))
                }
                null
            }
        } catch (e: Exception) {
            null
        }
    }

    fun hasAccess(ctx: Context, tree: Uri): Boolean =
        ctx.contentResolver.persistedUriPermissions.any { it.uri == tree && it.isWritePermission }

    /** After a rename of the storage folder: moves the files PDF NOVA created from Documents/[from] to Documents/[to]. */
    @RequiresApi(Build.VERSION_CODES.Q)
    fun migrate(ctx: Context, from: String, to: String): Int {
        val resolver = ctx.contentResolver
        val files = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        var moved = 0
        for (root in listOf(Environment.DIRECTORY_DOCUMENTS, Environment.DIRECTORY_DOWNLOADS)) {
            val prefix = "$root/$from/"
            resolver.query(files, arrayOf(MediaStore.MediaColumns._ID, MediaStore.MediaColumns.RELATIVE_PATH), "${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?", arrayOf("$prefix%"), null)?.use { c ->
                while (c.moveToNext()) {
                    val uri = ContentUris.withAppendedId(files, c.getLong(0))
                    val rel = c.getString(1) ?: continue
                    try {
                        resolver.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.RELATIVE_PATH, "$root/$to/" + rel.removePrefix(prefix)) }, null, null)
                        moved++
                    } catch (e: Exception) {
                        // not ours any more (e.g. after a reinstall): left where it is
                    }
                }
            }
        }
        return moved
    }

    private fun displayName(ctx: Context, uri: Uri): String? = try {
        ctx.contentResolver.query(uri, arrayOf(MediaStore.MediaColumns.DISPLAY_NAME), null, null, null)?.use { c -> if (c.moveToFirst()) c.getString(0) else null }
    } catch (e: Exception) {
        null
    }
}
