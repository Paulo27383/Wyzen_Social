package com.wyzen.nexus.core

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

/**
 * Opt-in, device-local memory for the Nexus MVP.
 * Data stays in this app's private SharedPreferences and is never uploaded.
 * This is not encrypted against a rooted/compromised device; do not store secrets.
 */
data class MemoryNote(val id: String, val text: String, val createdAt: Long)

class LocalMemoryStore(context: Context) {
    private val prefs = context.getSharedPreferences("nexus_local_memory", Context.MODE_PRIVATE)

    fun isEnabled(): Boolean = prefs.getBoolean("enabled", false)

    fun setEnabled(enabled: Boolean) {
        prefs.edit().putBoolean("enabled", enabled).apply()
        if (!enabled) clear()
    }

    fun list(): List<MemoryNote> {
        if (!isEnabled()) return emptyList()
        val raw = prefs.getString("notes", "[]") ?: "[]"
        return runCatching {
            val array = JSONArray(raw)
            (0 until array.length()).map { i ->
                val item = array.getJSONObject(i)
                MemoryNote(item.getString("id"), item.getString("text"), item.getLong("createdAt"))
            }
        }.getOrDefault(emptyList())
    }

    fun add(text: String): Boolean {
        val clean = text.trim()
        if (!isEnabled() || clean.isEmpty() || clean.length > 500) return false
        val notes = list().toMutableList()
        if (notes.size >= 50) return false
        notes.add(0, MemoryNote(UUID.randomUUID().toString(), clean, System.currentTimeMillis()))
        save(notes)
        return true
    }

    fun update(id: String, text: String): Boolean {
        val clean = text.trim()
        if (!isEnabled() || clean.isEmpty() || clean.length > 500) return false
        val notes = list().toMutableList()
        val index = notes.indexOfFirst { it.id == id }
        if (index < 0) return false
        notes[index] = notes[index].copy(text = clean)
        save(notes)
        return true
    }

    fun delete(id: String) {
        if (!isEnabled()) return
        save(list().filterNot { it.id == id })
    }

    fun clear() {
        prefs.edit().remove("notes").apply()
    }

    private fun save(notes: List<MemoryNote>) {
        val array = JSONArray()
        notes.forEach { note ->
            array.put(JSONObject().put("id", note.id).put("text", note.text).put("createdAt", note.createdAt))
        }
        prefs.edit().putString("notes", array.toString()).apply()
    }
}
