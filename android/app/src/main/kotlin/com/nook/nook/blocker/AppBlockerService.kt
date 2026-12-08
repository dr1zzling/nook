package com.nook.nook.blocker

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.graphics.PixelFormat
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.TextView
import com.nook.nook.R

/**
 * Menahan aplikasi yang dipilih saat sesi fokus berjalan.
 * Overlay memakai TYPE_ACCESSIBILITY_OVERLAY sehingga tidak butuh izin
 * "draw over other apps" terpisah.
 */
class AppBlockerService : AccessibilityService() {

    companion object {
        @Volatile
        var instance: AppBlockerService? = null
            private set

        /// Aplikasi darurat yang tidak pernah diblokir, walau pengguna
        /// memilihnya. Telepon masuk dan alarm harus tetap bisa dipakai.
        private val emergencyPackages = setOf(
            "com.android.dialer",
            "com.google.android.dialer",
            "com.android.phone",
            "com.android.incallui",
            "com.android.server.telecom",
            "com.android.contacts",
            "com.google.android.contacts",
            "com.android.deskclock",
            "com.google.android.deskclock",
            "com.sec.android.app.clockpackage",
        )
    }

    private var overlay: View? = null
    private var windowManager: WindowManager? = null
    private var shownPackage: String? = null
    private var homePackages: Set<String> = emptySet()

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        homePackages = resolveHomePackages()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return
        val pkg = event.packageName?.toString() ?: return

        if (!BlockerPrefs.blockingEnabled(this) ||
            pkg == packageName ||
            homePackages.contains(pkg) ||
            isSystemPackage(pkg) ||
            emergencyPackages.contains(pkg) ||
            BlockerPrefs.allowlist(this).contains(pkg) ||
            BlockerPrefs.tempAllowed(this, pkg)
        ) {
            hideOverlay()
            return
        }

        if (BlockerPrefs.blocked(this).contains(pkg)) {
            showOverlay(pkg)
        } else {
            hideOverlay()
        }
    }

    override fun onInterrupt() {
        hideOverlay()
    }

    override fun onDestroy() {
        hideOverlay()
        instance = null
        super.onDestroy()
    }

    private fun showOverlay(pkg: String) {
        if (overlay != null && shownPackage == pkg) return
        hideOverlay()

        val wm = windowManager ?: return
        val view = LayoutInflater.from(this).inflate(R.layout.blocked_overlay, null)
        val label = try {
            val info = packageManager.getApplicationInfo(pkg, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            pkg
        }

        view.findViewById<TextView>(R.id.blocked_app_name)?.text = label
        view.findViewById<TextView>(R.id.btn_home)?.setOnClickListener {
            hideOverlay()
            performGlobalAction(GLOBAL_ACTION_HOME)
        }
        view.findViewById<TextView>(R.id.btn_allow)?.setOnClickListener {
            BlockerPrefs.grantTemp(this, pkg, 5)
            hideOverlay()
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        )

        try {
            wm.addView(view, params)
            overlay = view
            shownPackage = pkg
        } catch (_: Exception) {
            overlay = null
            shownPackage = null
        }
    }

    private fun hideOverlay() {
        val view = overlay ?: return
        try {
            windowManager?.removeView(view)
        } catch (_: Exception) {
        }
        overlay = null
        shownPackage = null
    }

    private fun isSystemPackage(pkg: String): Boolean =
        pkg == "android" ||
            pkg == "com.android.systemui" ||
            pkg == "com.android.settings" ||
            pkg.contains("inputmethod")

    private fun resolveHomePackages(): Set<String> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val result = mutableSetOf<String>()
        packageManager.queryIntentActivities(intent, 0).forEach { ri ->
            ri.activityInfo?.packageName?.let { result.add(it) }
        }
        return result
    }
}
