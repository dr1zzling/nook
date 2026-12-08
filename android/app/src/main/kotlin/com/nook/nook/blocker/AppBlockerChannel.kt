package com.nook.nook.blocker

import android.accessibilityservice.AccessibilityServiceInfo
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class AppBlockerChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "nook/blocker"
    }

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "listApps" -> listApps(result)
            "isAccessibilityEnabled" -> result.success(isAccessibilityEnabled())
            "isBlocking" -> result.success(BlockerPrefs.blockingEnabled(context))
            "isIgnoringBatteryOptimizations" ->
                result.success(isIgnoringBatteryOptimizations())
            "setBlockedApps" -> {
                val packages = call.argument<List<String>>("packages") ?: emptyList()
                BlockerPrefs.setBlocked(context, packages)
                result.success(null)
            }
            "setAllowlist" -> {
                val packages = call.argument<List<String>>("packages") ?: emptyList()
                BlockerPrefs.setAllowlist(context, packages)
                result.success(null)
            }
            "setBlocking" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                val until = (call.argument<Number>("until") ?: 0).toLong()
                BlockerPrefs.setBlocking(context, enabled, until)
                result.success(null)
            }
            "openAccessibilitySettings" -> {
                val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(intent)
                result.success(null)
            }
            "openBatteryOptimizationSettings" -> {
                val flags = Intent.FLAG_ACTIVITY_NEW_TASK
                try {
                    context.startActivity(
                        Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).addFlags(flags),
                    )
                } catch (_: Exception) {
                    context.startActivity(
                        Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.parse("package:${context.packageName}"),
                        ).addFlags(flags),
                    )
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun listApps(result: MethodChannel.Result) {
        Thread {
            val pm = context.packageManager
            val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
            val activities = pm.queryIntentActivities(intent, PackageManager.GET_META_DATA)
            val seen = mutableSetOf<String>()
            val apps = mutableListOf<Map<String, Any?>>()

            for (info in activities) {
                val pkg = info.activityInfo?.packageName ?: continue
                if (pkg == context.packageName || !seen.add(pkg)) continue
                val label = info.loadLabel(pm).toString()
                apps.add(
                    mapOf(
                        "packageName" to pkg,
                        "label" to label,
                        "icon" to iconBytes(info.activityInfo?.loadIcon(pm)),
                    ),
                )
            }
            apps.sortBy { (it["label"] as String).lowercase() }

            Handler(Looper.getMainLooper()).post { result.success(apps) }
        }.start()
    }

    private fun iconBytes(drawable: Drawable?): ByteArray? {
        if (drawable == null) return null
        return try {
            val size = 96
            val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
                drawable.bitmap
            } else {
                Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888).also { bmp ->
                    val canvas = Canvas(bmp)
                    drawable.setBounds(0, 0, size, size)
                    drawable.draw(canvas)
                }
            }
            ByteArrayOutputStream().use { out ->
                bitmap.compress(Bitmap.CompressFormat.PNG, 90, out)
                out.toByteArray()
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun isAccessibilityEnabled(): Boolean {
        val manager = context.getSystemService(Context.ACCESSIBILITY_SERVICE) as? AccessibilityManager
            ?: return false
        val services = manager.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
        return services.any { it.resolveInfo?.serviceInfo?.packageName == context.packageName }
    }

    /// True bila Android tidak lagi membatasi proses Nook di background.
    private fun isIgnoringBatteryOptimizations(): Boolean {
        val power = context.getSystemService(Context.POWER_SERVICE) as? PowerManager
            ?: return false
        return power.isIgnoringBatteryOptimizations(context.packageName)
    }
}
