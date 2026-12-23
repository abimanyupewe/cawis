package com.example.cawis

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import org.json.JSONArray
import org.json.JSONObject
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

object EncryptedNotificationQueue {
    private const val preferencesName = "cawis_notification_queue"
    private const val queueKey = "events"
    private const val keyAlias = "cawis_notification_queue_key"
    // shortcut: cap the backlog at 100; tune after observing real use.
    private const val maxEvents = 100

    @Synchronized
    fun add(context: Context, event: Map<String, Any>) {
        val preferences = context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
        val queue = JSONArray(preferences.getString(queueKey, "[]"))
        val eventId = event["id"] as String
        for (index in queue.length() - 1 downTo 0) {
            if (queue.getJSONObject(index).optString("id") == eventId) queue.remove(index)
        }
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, secretKey())
        val encrypted = cipher.doFinal(JSONObject(event).toString().toByteArray(Charsets.UTF_8))
        val record = JSONObject()
            .put("id", eventId)
            .put("iv", Base64.encodeToString(cipher.iv, Base64.NO_WRAP))
            .put("data", Base64.encodeToString(encrypted, Base64.NO_WRAP))
        queue.put(record)
        while (queue.length() > maxEvents) queue.remove(0)
        preferences.edit().putString(queueKey, queue.toString()).commit()
    }

    @Synchronized
    fun pending(context: Context): List<Map<String, Any>> {
        val preferences = context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
        val queue = JSONArray(preferences.getString(queueKey, "[]"))
        val events = mutableListOf<Map<String, Any>>()
        for (index in 0 until queue.length()) {
            try {
                val record = queue.getJSONObject(index)
                val cipher = Cipher.getInstance("AES/GCM/NoPadding")
                cipher.init(
                    Cipher.DECRYPT_MODE,
                    secretKey(),
                    GCMParameterSpec(128, Base64.decode(record.getString("iv"), Base64.NO_WRAP)),
                )
                val clear = cipher.doFinal(
                    Base64.decode(record.getString("data"), Base64.NO_WRAP),
                )
                val json = JSONObject(String(clear, Charsets.UTF_8))
                events.add(
                    mapOf(
                        "id" to json.getString("id"),
                        "packageName" to json.getString("packageName"),
                        "title" to json.getString("title"),
                        "text" to json.getString("text"),
                        "receivedAt" to json.getLong("receivedAt"),
                    ),
                )
            } catch (_: Exception) {
                // Discard corrupted queue entries rather than block later notifications.
            }
        }
        return events
    }

    @Synchronized
    fun acknowledge(context: Context, ids: List<String>) {
        if (ids.isEmpty()) return
        val preferences = context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
        val queue = JSONArray(preferences.getString(queueKey, "[]"))
        val remaining = JSONArray()
        for (index in 0 until queue.length()) {
            val record = queue.getJSONObject(index)
            if (record.optString("id") !in ids) remaining.put(record)
        }
        preferences.edit().putString(queueKey, remaining.toString()).commit()
    }

    private fun secretKey(): SecretKey {
        val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (keyStore.getKey(keyAlias, null) as? SecretKey)?.let { return it }
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        generator.init(
            KeyGenParameterSpec.Builder(
                keyAlias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build(),
        )
        return generator.generateKey()
    }
}
