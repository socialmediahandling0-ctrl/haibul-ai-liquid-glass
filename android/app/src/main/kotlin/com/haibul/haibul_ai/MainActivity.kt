package com.haibul.haibul_ai

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import android.speech.tts.TextToSpeech
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import java.util.Locale
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    companion object {
        private const val SECURITY_CHANNEL = "com.haibul.haibul_ai/security"
        private const val VOICE_CHANNEL = "com.haibul.haibul_ai/voice"
        private const val KEY_ALIAS = "haibul_ai_master_aes_key"
        private const val PREFS_NAME = "haibul_secure_prefs"
        private const val REQ_RECORD_AUDIO = 4107
        private const val GCM_TAG_BITS = 128
    }

    private var pendingPermResult: MethodChannel.Result? = null
    private var voiceChannel: MethodChannel? = null
    private var speechRecognizer: SpeechRecognizer? = null
    private var textToSpeech: TextToSpeech? = null
    private var ttsReady: Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        textToSpeech = TextToSpeech(this, this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURITY_CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                    when (call.method) {
                        "write" -> {
                            val key = call.argument<String>("key") ?: return@setMethodCallHandler result.error("ARG", "Missing key", null)
                            val value = call.argument<String>("value") ?: return@setMethodCallHandler result.error("ARG", "Missing value", null)
                            val encrypted = encryptValue(value)
                            prefs.edit().putString(key, encrypted).apply()
                            result.success(null)
                        }
                        "read" -> {
                            val key = call.argument<String>("key") ?: return@setMethodCallHandler result.error("ARG", "Missing key", null)
                            val encoded = prefs.getString(key, null)
                            if (encoded == null) {
                                result.success(null)
                            } else {
                                result.success(decryptValue(encoded))
                            }
                        }
                        "delete" -> {
                            val key = call.argument<String>("key") ?: return@setMethodCallHandler result.error("ARG", "Missing key", null)
                            prefs.edit().remove(key).apply()
                            result.success(null)
                        }
                        "clear" -> {
                            prefs.edit().clear().apply()
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("KEYSTORE_ERROR", "Secure storage operation failed", null)
                }
            }

        voiceChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOICE_CHANNEL)
        voiceChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "checkPermission" -> {
                    val granted = checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                }
                "requestPermission" -> {
                    val granted = checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
                    if (granted) {
                        result.success(true)
                    } else {
                        pendingPermResult = result
                        requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQ_RECORD_AUDIO)
                    }
                }
                "startListening" -> {
                    val locale = call.argument<String>("locale") ?: "en-US"
                    result.success(startNativeListening(locale))
                }
                "stopListening" -> {
                    runOnUiThread { speechRecognizer?.stopListening() }
                    result.success(null)
                }
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val locale = call.argument<String>("locale") ?: "en-US"
                    val voiceName = call.argument<String>("voiceName")
                    result.success(speakNative(text, locale, voiceName))
                }
                "stopSpeaking" -> {
                    textToSpeech?.stop()
                    result.success(null)
                }
                "getVoices" -> {
                    if (!ttsReady || textToSpeech == null) {
                        result.success(emptyList<String>())
                    } else {
                        val names = textToSpeech?.voices?.map { it.name }?.sorted() ?: emptyList()
                        result.success(names)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onInit(status: Int) {
        ttsReady = status == TextToSpeech.SUCCESS
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_RECORD_AUDIO) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermResult?.success(granted)
            pendingPermResult = null
        }
    }

    private fun startNativeListening(localeTag: String): Boolean {
        if (!SpeechRecognizer.isRecognitionAvailable(this)) return false
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) return false

        runOnUiThread {
            speechRecognizer?.destroy()
            speechRecognizer = SpeechRecognizer.createSpeechRecognizer(this).apply {
                setRecognitionListener(object : RecognitionListener {
                    override fun onReadyForSpeech(params: Bundle?) {
                        voiceChannel?.invokeMethod("onState", mapOf("state" to "listening"))
                    }
                    override fun onBeginningOfSpeech() {}
                    override fun onRmsChanged(rmsdB: Float) {
                        voiceChannel?.invokeMethod("onRmsChanged", mapOf("rms" to rmsdB.toDouble()))
                    }
                    override fun onBufferReceived(buffer: ByteArray?) {}
                    override fun onEndOfSpeech() {
                        voiceChannel?.invokeMethod("onState", mapOf("state" to "stopped"))
                    }
                    override fun onError(error: Int) {
                        voiceChannel?.invokeMethod("onError", mapOf("message" to "Speech recognition error code $error"))
                    }
                    override fun onResults(results: Bundle?) {
                        val list = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        val text = list?.firstOrNull() ?: ""
                        voiceChannel?.invokeMethod("onFinalResult", mapOf("text" to text))
                    }
                    override fun onPartialResults(partialResults: Bundle?) {
                        val list = partialResults?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                        val text = list?.firstOrNull() ?: ""
                        voiceChannel?.invokeMethod("onPartialResult", mapOf("text" to text))
                    }
                    override fun onEvent(eventType: Int, params: Bundle?) {}
                })
                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE, localeTag)
                    putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                }
                startListening(intent)
            }
        }
        return true
    }

    private fun speakNative(text: String, localeTag: String, voiceName: String?): Boolean {
        val tts = textToSpeech ?: return false
        if (!ttsReady || text.isBlank()) return false
        tts.language = Locale.forLanguageTag(localeTag)
        if (!voiceName.isNullOrBlank()) {
            tts.voices?.firstOrNull { it.name == voiceName }?.let { tts.voice = it }
        }
        val status = tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "haibul_tts")
        return status == TextToSpeech.SUCCESS
    }

    private fun getOrCreateSecretKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        val existing = keyStore.getKey(KEY_ALIAS, null)
        if (existing is SecretKey) return existing
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        val spec = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .build()
        generator.init(spec)
        return generator.generateKey()
    }

    private fun encryptValue(plaintext: String): String {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateSecretKey())
        val iv = cipher.iv
        val ciphertext = cipher.doFinal(plaintext.toByteArray(Charsets.UTF_8))
        val ivB64 = Base64.encodeToString(iv, Base64.NO_WRAP)
        val ctB64 = Base64.encodeToString(ciphertext, Base64.NO_WRAP)
        return "$ivB64:$ctB64"
    }

    private fun decryptValue(encoded: String): String? {
        val parts = encoded.split(":")
        if (parts.size != 2) return null
        val iv = Base64.decode(parts[0], Base64.NO_WRAP)
        val ciphertext = Base64.decode(parts[1], Base64.NO_WRAP)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateSecretKey(), GCMParameterSpec(GCM_TAG_BITS, iv))
        return String(cipher.doFinal(ciphertext), Charsets.UTF_8)
    }

    override fun onDestroy() {
        speechRecognizer?.destroy()
        speechRecognizer = null
        textToSpeech?.stop()
        textToSpeech?.shutdown()
        textToSpeech = null
        super.onDestroy()
    }
}
