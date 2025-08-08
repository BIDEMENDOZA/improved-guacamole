package com.example.digimonapp

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import javax.crypto.Cipher
import javax.crypto.spec.SecretKeySpec
import javax.crypto.spec.IvParameterSpec
import java.security.MessageDigest
import java.nio.charset.StandardCharsets

class MainActivity: FlutterActivity() {
    private val CHANNEL = "crypto_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "decrypt" -> {
                    val data = call.argument<String>("data")
                    val key = call.argument<String>("key")
                    try {
                        val decrypted = decrypt(data!!, key!!)
                        result.success(decrypted)
                    } catch (e: Exception) {
                        result.error("DECRYPT_ERROR", e.message, null)
                    }
                }
                "encrypt" -> {
                    val data = call.argument<String>("data")
                    val key = call.argument<String>("key")
                    try {
                        val encrypted = encrypt(data!!, key!!)
                        result.success(encrypted)
                    } catch (e: Exception) {
                        result.error("ENCRYPT_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun decrypt(encryptedData: String, key: String): String {
        val parts = encryptedData.split(":")
        if (parts.size != 2) {
            throw IllegalArgumentException("Invalid encrypted data format")
        }

        val ivPart = parts[0]
        val encryptedPart = parts[1]

        // Try to parse as hex first, then as base64
        val iv: ByteArray
        val encrypted: ByteArray
        
        try {
            iv = hexToBytes(ivPart)
            encrypted = hexToBytes(encryptedPart)
        } catch (e: Exception) {
            // If hex parsing fails, try base64
            try {
                iv = android.util.Base64.decode(ivPart, android.util.Base64.DEFAULT)
                encrypted = android.util.Base64.decode(encryptedPart, android.util.Base64.DEFAULT)
            } catch (e2: Exception) {
                throw IllegalArgumentException("Invalid data format (neither hex nor base64): ${e.message}")
            }
        }

        val keyHash = MessageDigest.getInstance("SHA-256").digest(key.toByteArray(StandardCharsets.UTF_8))
        val secretKey = SecretKeySpec(keyHash, "AES")

        val cipher = Cipher.getInstance("AES/CBC/PKCS5Padding")
        val ivSpec = IvParameterSpec(iv)
        cipher.init(Cipher.DECRYPT_MODE, secretKey, ivSpec)

        val decrypted = cipher.doFinal(encrypted)
        return String(decrypted, StandardCharsets.UTF_8)
    }

    private fun encrypt(plaintext: String, key: String): String {
        val keyHash = MessageDigest.getInstance("SHA-256").digest(key.toByteArray(StandardCharsets.UTF_8))
        val secretKey = SecretKeySpec(keyHash, "AES")
        
        val cipher = Cipher.getInstance("AES/CBC/PKCS5Padding")
        val iv = ByteArray(16)
        java.security.SecureRandom().nextBytes(iv)
        val ivSpec = IvParameterSpec(iv)
        
        cipher.init(Cipher.ENCRYPT_MODE, secretKey, ivSpec)
        val encrypted = cipher.doFinal(plaintext.toByteArray(StandardCharsets.UTF_8))
        
        return "${bytesToHex(iv)}:${bytesToHex(encrypted)}"
    }

    private fun bytesToHex(bytes: ByteArray): String {
        return bytes.joinToString("") { "%02x".format(it) }
    }

    private fun hexToBytes(hex: String): ByteArray {
        // Clean the hex string
        val cleanHex = hex.replace(" ", "").replace("\n", "").replace("\r", "")
        val len = cleanHex.length
        val data = ByteArray(len / 2)
        for (i in 0 until len step 2) {
            data[i / 2] = ((Character.digit(cleanHex[i], 16) shl 4) + Character.digit(cleanHex[i + 1], 16)).toByte()
        }
        return data
    }
}
