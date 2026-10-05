package com.pdfnova.app

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Small native services used by Dart:
 * - "pdfnova/keystore": wraps / unwraps secrets (the Vault Sync key and session token) with an AES-256-GCM key
 *   that lives in the Android Keystore and never leaves it. Only the wrapped bytes are written to app storage.
 * - "pdfnova/audio": plays an audio file (Read Aloud MP3 preview) with the platform MediaPlayer.
 */
object NativeExtras {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "pdfnova/keystore").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "wrap" -> result.success(KeyVault.wrap(call.argument<ByteArray>("data") ?: return@setMethodCallHandler result.error("args", "missing", null)))
                    "unwrap" -> result.success(KeyVault.unwrap(call.argument<ByteArray>("data") ?: return@setMethodCallHandler result.error("args", "missing", null)))
                    "delete" -> {
                        KeyVault.delete()
                        result.success(null)
                    }
                    // A .p12 / .pfx in today's encryption (PBES2 / AES) re-encoded with the classic PKCS#12 one
                    // (same password) that the PDF signing library reads. Only ever kept password-protected.
                    "p12Legacy" -> {
                        val data = call.argument<ByteArray>("data") ?: return@setMethodCallHandler result.error("args", "missing", null)
                        val pw = (call.argument<String>("password") ?: "").toCharArray()
                        val src = KeyStore.getInstance("PKCS12").apply { load(java.io.ByteArrayInputStream(data), pw) }
                        val out = KeyStore.getInstance("PKCS12").apply { load(null, null) }
                        for (alias in src.aliases()) {
                            if (src.isKeyEntry(alias)) out.setKeyEntry(alias, src.getKey(alias, pw), pw, src.getCertificateChain(alias))
                            else src.getCertificate(alias)?.let { out.setCertificateEntry(alias, it) }
                        }
                        val bytes = java.io.ByteArrayOutputStream()
                        out.store(bytes, pw)
                        result.success(bytes.toByteArray())
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("keystore", e.javaClass.simpleName, null)
            }
        }

        val audio = AudioPlayer()
        MethodChannel(messenger, "pdfnova/audio").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "play" -> {
                        audio.play(call.argument<String>("path") ?: return@setMethodCallHandler result.error("args", "missing", null))
                        result.success(audio.state())
                    }
                    "pause" -> { audio.player?.pause(); result.success(audio.state()) }
                    "resume" -> { audio.player?.start(); result.success(audio.state()) }
                    "seek" -> { audio.player?.seekTo(call.argument<Int>("ms") ?: 0); result.success(audio.state()) }
                    "stop" -> { audio.release(); result.success(null) }
                    "state" -> result.success(audio.state())
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("audio", e.javaClass.simpleName, null)
            }
        }
    }
}

private object KeyVault {
    private const val ALIAS = "pdfnova_vault_wrap"

    private fun key(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        val gen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        gen.init(
            KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return gen.generateKey()
    }

    fun wrap(plain: ByteArray): ByteArray {
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE, key())
        return c.iv + c.doFinal(plain)
    }

    fun unwrap(blob: ByteArray): ByteArray {
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, blob.copyOfRange(0, 12)))
        return c.doFinal(blob, 12, blob.size - 12)
    }

    fun delete() {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        if (ks.containsAlias(ALIAS)) ks.deleteEntry(ALIAS)
    }
}

private class AudioPlayer {
    var player: MediaPlayer? = null
    private var completed = false

    fun play(path: String) {
        release()
        completed = false
        player = MediaPlayer().apply {
            setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
            setDataSource(path)
            setOnCompletionListener { completed = true }
            prepare()
            start()
        }
    }

    fun release() {
        player?.release()
        player = null
    }

    fun state(): Map<String, Any> {
        val p = player ?: return mapOf("playing" to false, "position" to 0, "duration" to 0, "completed" to completed)
        return mapOf("playing" to p.isPlaying, "position" to p.currentPosition, "duration" to p.duration, "completed" to completed)
    }
}
