package de.adrian.replog

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/** Native, process-independent reminders. Flutter owns the editable SQLite settings. */
object ReminderScheduler {
    private const val FIRE = "de.adrian.replog.REMINDER_FIRE"
    private const val REST = "de.adrian.replog.REST_FIRE"
    private const val PREFS = "replog_alarm_schedule"
    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private fun alarms(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    private fun notifications(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    fun exact(c: Context) = Build.VERSION.SDK_INT < 31 || alarms(c).canScheduleExactAlarms()
    fun allowed(c: Context): Boolean =
        (Build.VERSION.SDK_INT < 33 || c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) &&
        (Build.VERSION.SDK_INT < 24 || notifications(c).areNotificationsEnabled())
    private fun list(c: Context) = JSONArray(prefs(c).getString("items", "[]"))
    private fun intent(c: Context, action: String, id: String, deadline: Long = 0): PendingIntent {
        val i = Intent(c, ReminderReceiver::class.java).apply {
            this.action = action
            data = Uri.Builder().scheme("replog").authority("alarm").appendPath(action).appendPath(id).build()
            putExtra("id", id)
            putExtra("deadline", deadline)
        }
        return PendingIntent.getBroadcast(c, 0, i, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }
    private fun launch(c: Context, action: String, id: String, whenMs: Long) {
        val p = intent(c, action, id, whenMs)
        val a = alarms(c)
        try {
            if (exact(c)) a.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, whenMs, p)
            else a.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, whenMs, p)
        } catch (_: SecurityException) {
            a.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, whenMs, p)
        }
    }
    private fun cancel(c: Context, action: String, id: String) {
        alarms(c).cancel(intent(c, action, id))
    }
    private fun next(item: JSONObject, now: Long): Long? {
        val days = item.getJSONArray("days")
        val enabledDays = (0 until days.length()).map { days.getInt(it) }.toSet()
        for (offset in 0..7) {
            val at = Calendar.getInstance().apply {
                timeInMillis = now
                add(Calendar.DAY_OF_YEAR, offset)
                set(Calendar.HOUR_OF_DAY, item.getInt("hour"))
                set(Calendar.MINUTE, item.getInt("minute"))
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val isoDay = (at.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
            if (isoDay in enabledDays && at.timeInMillis > now) return at.timeInMillis
        }
        return null
    }
    private fun schedule(c: Context, item: JSONObject) {
        val id = item.getString("id")
        cancel(c, FIRE, id)
        if (item.optBoolean("enabled")) next(item, System.currentTimeMillis())?.let { launch(c, FIRE, id, it) }
    }
    private fun scheduleRest(c: Context, notifyOverdue: Boolean = false) {
        cancel(c, REST, "rest")
        val p = prefs(c)
        val deadline = p.getLong("restDeadline", 0)
        if (!p.getBoolean("restEnabled", true) || deadline == 0L) return
        if (deadline > System.currentTimeMillis()) launch(c, REST, "rest", deadline)
        else if (notifyOverdue) checkRest(c)
    }
    /** Called after SQLite commits. Keep old Android alarms unless schedule actually changed. */
    fun configure(c: Context, settings: Map<*, *>, until: Long?) {
        val raw = settings["reminders"] as? List<*> ?: emptyList<Any>()
        val items = JSONArray()
        for (entry in raw) {
            val m = entry as Map<*, *>
            val o = JSONObject()
            for ((key, value) in m) {
                o.put(key as String, if (value is List<*>) JSONArray(value) else value)
            }
            items.put(o)
        }
        val p = prefs(c)
        val old = list(c)
        val changed = p.getString("items", "[]") != items.toString()
        if (changed) for (i in 0 until old.length()) cancel(c, FIRE, old.getJSONObject(i).getString("id"))
        // Never re-arm an expired or already delivered pause during a later app launch.
        val deadline = until?.takeIf { it > System.currentTimeMillis() } ?: 0L
        p.edit().putString("items", items.toString())
            .putLong("restDeadline", deadline)
            .putBoolean("restEnabled", settings["restEnabled"] as? Boolean ?: true)
            .putBoolean("restSound", settings["restSound"] as? Boolean ?: false).commit()
        if (changed) for (i in 0 until items.length()) schedule(c, items.getJSONObject(i))
        scheduleRest(c)
    }
    fun reschedule(c: Context) {
        val items = list(c)
        for (i in 0 until items.length()) schedule(c, items.getJSONObject(i))
        scheduleRest(c, notifyOverdue = true)
    }
    private fun show(c: Context, tag: String, title: String, body: String, sound: Boolean, rest: Boolean) {
        if (!allowed(c)) return
        val nm = notifications(c)
        val channel = "replog_" + (if (rest) "rest" else "reminders") + (if (sound) "_sound_v1" else "_silent_v1")
        val tone = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        if (Build.VERSION.SDK_INT >= 26) {
            val name = (if (rest) "Satzpausen" else "Erinnerungen") + (if (sound) " mit Ton" else " ohne Ton")
            val nc = NotificationChannel(channel, name, if (sound) NotificationManager.IMPORTANCE_DEFAULT else NotificationManager.IMPORTANCE_LOW)
            if (sound) nc.setSound(tone, AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION).build())
            else { nc.setSound(null, null); nc.enableVibration(false) }
            nm.createNotificationChannel(nc)
        }
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, channel) else Notification.Builder(c)
        val open = Intent(c, MainActivity::class.java).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP }
        builder.setContentIntent(PendingIntent.getActivity(c, 0, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
        builder.setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle(title).setContentText(body)
            .setCategory(Notification.CATEGORY_REMINDER).setAutoCancel(true)
        if (Build.VERSION.SDK_INT < 26 && sound) builder.setSound(tone)
        try { nm.notify(tag, 1, builder.build()) } catch (_: SecurityException) { }
    }
    fun checkRest(c: Context) {
        val p = prefs(c)
        val deadline = p.getLong("restDeadline", 0)
        if (deadline == 0L || deadline > System.currentTimeMillis()) return
        val enabled = p.getBoolean("restEnabled", true)
        val sound = p.getBoolean("restSound", false)
        p.edit().putLong("restDeadline", 0).commit()
        cancel(c, REST, "rest")
        if (enabled) show(c, "rest", "Satzpause beendet", "Du kannst mit dem nächsten Satz weitermachen.", sound, true)
    }
    fun receive(c: Context, i: Intent) {
        when (i.action) {
            FIRE -> {
                val id = i.getStringExtra("id") ?: return
                val items = list(c)
                for (n in 0 until items.length()) {
                    val item = items.getJSONObject(n)
                    if (item.getString("id") != id) continue
                    if (item.optBoolean("enabled")) {
                        show(c, "reminder_" + id, item.getString("title"), "Deine RepLog-Erinnerung", item.optBoolean("sound"), false)
                        schedule(c, item)
                    }
                    break
                }
            }
            REST -> checkRest(c)
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_MY_PACKAGE_REPLACED, "android.app.action.SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED" -> reschedule(c)
        }
    }
}
class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) { ReminderScheduler.receive(context, intent) }
}
