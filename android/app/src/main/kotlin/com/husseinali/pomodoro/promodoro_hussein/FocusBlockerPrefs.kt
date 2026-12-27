package com.husseinali.pomodoro.promodoro_hussein

import android.content.Context

object FocusBlockerPrefs {
    private const val PREFS_NAME = "promodoro_focus_blocker"
    private const val KEY_LOCKED = "is_locked"
    private const val KEY_END_MS = "lock_end_ms"
    private const val KEY_HARD_LOCK = "hard_lock"
    private const val KEY_PACKAGES = "locked_packages"
    private const val KEY_OWNER = "owner_name"
    private const val KEY_ATTEMPTS = "blocked_attempts"

    fun setLockState(
        context: Context,
        locked: Boolean,
        endTimeMs: Long,
        packages: List<String>,
        hardLock: Boolean,
        ownerName: String
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putBoolean(KEY_LOCKED, locked)
            .putLong(KEY_END_MS, endTimeMs)
            .putBoolean(KEY_HARD_LOCK, hardLock)
            .putStringSet(KEY_PACKAGES, packages.toSet())
            .putString(KEY_OWNER, ownerName)
            .apply()
    }

    fun clearLock(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putBoolean(KEY_LOCKED, false)
            .putLong(KEY_END_MS, 0L)
            .apply()
    }

    fun isCurrentlyLocked(context: Context): Boolean {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val locked = prefs.getBoolean(KEY_LOCKED, false)
        if (!locked) return false
        val endMs = prefs.getLong(KEY_END_MS, 0L)
        if (endMs > 0L && System.currentTimeMillis() >= endMs) {
            clearLock(context)
            return false
        }
        return true
    }

    fun getEndMs(context: Context): Long {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getLong(KEY_END_MS, 0L)
    }

    fun getLockedPackages(context: Context): Set<String> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getStringSet(KEY_PACKAGES, emptySet()) ?: emptySet()
    }

    fun getOwnerName(context: Context): String {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString(KEY_OWNER, "حسين علي") ?: "حسين علي"
    }

    fun incrementAttempts(context: Context) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val current = prefs.getInt(KEY_ATTEMPTS, 0)
        prefs.edit().putInt(KEY_ATTEMPTS, current + 1).apply()
    }

    fun getAttempts(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getInt(KEY_ATTEMPTS, 0)
    }
}
