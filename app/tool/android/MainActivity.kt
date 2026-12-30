package de.adrian.replog

import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var permissionResult: MethodChannel.Result? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "replog/appearance").setMethodCallHandler { call, result ->
            if (call.method != "launcherIcon") result.notImplemented()
            else try {
                setLauncherIcon(call.argument<String>("theme") ?: "sage")
                result.success(null)
            } catch (e: Exception) { result.error("launcher_icon_error", e.javaClass.simpleName, null) }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "replog/notifications").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "configure" -> {
                        val settings = call.argument<Map<*, *>>("settings") ?: error("Missing settings")
                        val until = call.argument<Number>("pauseUntil")?.toLong()
                        ReminderScheduler.configure(this, settings, until)
                        result.success(null)
                    }
                    "status" -> result.success(mapOf("notifications" to ReminderScheduler.allowed(this), "exact" to ReminderScheduler.exact(this)))
                    "request" -> {
                        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                            if (permissionResult != null) result.error("busy", "Permission request already running", null)
                            else {
                                permissionResult = result
                                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 5201)
                            }
                        } else result.success(null)
                    }
                    "notificationSettings" -> {
                        startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
                        result.success(null)
                    }
                    "exactSettings" -> {
                        if (Build.VERSION.SDK_INT >= 31 && !ReminderScheduler.exact(this)) {
                            startActivity(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:" + packageName)))
                        }
                        result.success(null)
                    }
                    "checkRest" -> { ReminderScheduler.checkRest(this); result.success(null) }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) { result.error("notification_error", e.javaClass.simpleName, null) }
        }
    }
    private fun setLauncherIcon(theme: String) {
        val themes = listOf("sage", "concrete", "olive", "terracotta", "lavender", "indigo", "iceblue", "graphite")
        require(theme in themes)
        val pm = packageManager
        val changes = themes.mapNotNull { id ->
            val component = ComponentName(packageName, "de.adrian.replog.Launcher_" + id)
            val state = pm.getComponentEnabledSetting(component)
            val enabled = state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
                (state == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && id == "sage")
            val target = id == theme
            if (enabled == target) null else Pair(component, if (target) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED)
        }
        if (changes.isEmpty()) return
        val flags = PackageManager.DONT_KILL_APP
        if (Build.VERSION.SDK_INT >= 33) {
            pm.setComponentEnabledSettings(changes.map { PackageManager.ComponentEnabledSetting(it.first, it.second, flags) })
        } else {
            // Enable the selected alias before disabling the old one.
            changes.sortedBy { if (it.second == PackageManager.COMPONENT_ENABLED_STATE_ENABLED) 0 else 1 }.forEach {
                pm.setComponentEnabledSetting(it.first, it.second, flags)
            }
        }
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 5201) { permissionResult?.success(null); permissionResult = null }
    }
    override fun onResume() {
        super.onResume()
        ReminderScheduler.reschedule(this)
    }
}
