package com.nook.nook.blocker

import android.content.Context

/**
 * Status pembatas disimpan di SharedPreferences supaya service tetap tahu
 * keadaannya walau proses Flutter sudah dimatikan.
 */
object BlockerPrefs {
    private const val PREFS = "nook_blocker"
    private const val KEY_BLOCKED = "blocked_packages"
    private const val KEY_ALLOW = "allow_packages"
    private const val KEY_ENABLED = "blocking_enabled"
    private const val KEY_UNTIL = "blocking_until"
    private const val KEY_TEMP = "temp_allow"

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun blocked(ctx: Context): Set<String> =
        prefs(ctx).getStringSet(KEY_BLOCKED, emptySet()) ?: emptySet()

    fun setBlocked(ctx: Context, packages: List<String>) {
        prefs(ctx).edit().putStringSet(KEY_BLOCKED, packages.toSet()).apply()
    }

    fun allowlist(ctx: Context): Set<String> =
        prefs(ctx).getStringSet(KEY_ALLOW, emptySet()) ?: emptySet()

    fun setAllowlist(ctx: Context, packages: List<String>) {
        prefs(ctx).edit().putStringSet(KEY_ALLOW, packages.toSet()).apply()
    }

    /** enabled + batas waktu, supaya pembatas berhenti sendiri bila app dimatikan. */
    fun setBlocking(ctx: Context, enabled: Boolean, untilMs: Long) {
        prefs(ctx).edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putLong(KEY_UNTIL, untilMs)
            .apply()
    }

    fun blockingEnabled(ctx: Context): Boolean {
        val p = prefs(ctx)
        if (!p.getBoolean(KEY_ENABLED, false)) return false
        val until = p.getLong(KEY_UNTIL, 0L)
        return until <= 0L || System.currentTimeMillis() < until
    }

    fun grantTemp(ctx: Context, pkg: String, minutes: Int) {
        val until = System.currentTimeMillis() + minutes * 60_000L
        val current = prefs(ctx).getStringSet(KEY_TEMP, emptySet())?.toMutableSet() ?: mutableSetOf()
        current.removeAll { it.startsWith("$pkg|") }
        current.add("$pkg|$until")
        prefs(ctx).edit().putStringSet(KEY_TEMP, current).apply()
    }

    fun tempAllowed(ctx: Context, pkg: String): Boolean {
        val now = System.currentTimeMillis()
        val current = prefs(ctx).getStringSet(KEY_TEMP, emptySet()) ?: return false
        val live = current.filter { entry ->
            val parts = entry.split("|")
            parts.size == 2 && parts[1].toLongOrNull()?.let { it > now } == true
        }
        if (live.size != current.size) {
            prefs(ctx).edit().putStringSet(KEY_TEMP, live.toSet()).apply()
        }
        return live.any { it.startsWith("$pkg|") }
    }
}
