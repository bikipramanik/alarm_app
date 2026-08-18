package com.example.alarm_app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import com.example.alarm_app.alarm.AlarmScheduler
import com.example.alarm_app.alarm.AlarmService
import com.example.alarm_app.data.NativeAlarmData
import com.example.alarm_app.data.NativeAlarmStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.net.toUri

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.example.alarm_app/alarm"
    private lateinit var alarmScheduler: AlarmScheduler
    private lateinit var nativeAlarmStore: NativeAlarmStore

    companion object {
        private const val TAG = "⏰ [ALARM_APP_NATIVE]"
        private var methodChannel: MethodChannel? = null

        fun notifyFlutterAlarmRinging(id: String, label: String) {
            Log.d(TAG, "🔔 [NOTIFY FLUTTER] Sending onAlarmRinging callback to Flutter UI for alarm $id ($label)")
            Handler(Looper.getMainLooper()).post {
                methodChannel?.invokeMethod("onAlarmRinging", mapOf(
                    "id" to id,
                    "label" to label
                ))
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        alarmScheduler = AlarmScheduler(this)
        nativeAlarmStore = NativeAlarmStore(this)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)

        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    val id = call.argument<String>("id") ?: ""
                    val triggerAtMillis = call.argument<Number>("triggerAtMillis")?.toLong() ?: 0L
                    val label = call.argument<String>("label") ?: "Alarm"
                    val ringtone = call.argument<String>("ringtone") ?: ""
                    val vibration = call.argument<Boolean>("vibration") ?: true

                    Log.d(TAG, "⏰ [SCHEDULE] Scheduling alarm id=$id, label='$label', triggerAt=$triggerAtMillis")
                    if (id.isNotEmpty() && triggerAtMillis > 0) {
                        alarmScheduler.schedule(id, triggerAtMillis, label, ringtone, vibration)
                        nativeAlarmStore.saveAlarm(
                            NativeAlarmData(id, triggerAtMillis, label, ringtone, vibration)
                        )
                        result.success(true)
                    } else {
                        Log.e(TAG, "❌ [SCHEDULE FAILED] Invalid arguments provided")
                        result.error("INVALID_ARGS", "Invalid id or triggerAtMillis", null)
                    }
                }

                "cancelAlarm" -> {
                    val id = call.argument<String>("id") ?: ""
                    Log.d(TAG, "🔴 [CANCEL] Cancelling alarm id=$id")
                    if (id.isNotEmpty()) {
                        alarmScheduler.cancel(id)
                        nativeAlarmStore.removeAlarm(id)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGS", "Invalid id", null)
                    }
                }

                "stopAlarm" -> {
                    Log.d(TAG, "🛑 [STOP] Stopping ringing alarm service")
                    val serviceIntent = Intent(this, AlarmService::class.java).apply {
                        action = AlarmService.ACTION_STOP_ALARM
                    }
                    startService(serviceIntent)
                    result.success(true)
                }

                "checkExactAlarmPermission" -> {
                    val hasPermission = alarmScheduler.canScheduleExactAlarms()
                    Log.d(TAG, "📋 [PERMISSION CHECK] canScheduleExactAlarms=$hasPermission")
                    result.success(hasPermission)
                }

                "requestExactAlarmPermission" -> {
                    Log.d(TAG, "⚙️ [PERMISSION REQUEST] Opening settings for exact alarm permission")
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                            data = "package:$packageName".toUri()
                        }
                        startActivity(intent)
                    }
                    result.success(true)
                }

                "saveAlarmsJson" -> {
                    val jsonStr = call.argument<String>("json") ?: "[]"
                    Log.d(TAG, "💾 [SAVE ALARMS JSON] Saving Flutter alarms to SharedPreferences: $jsonStr")
                    val prefs = getSharedPreferences("flutter_alarm_store", MODE_PRIVATE)
                    prefs.edit().putString("flutter_alarms_json", jsonStr).apply()
                    result.success(true)
                }

                "loadAlarmsJson" -> {
                    val prefs = getSharedPreferences("flutter_alarm_store", MODE_PRIVATE)
                    val jsonStr = prefs.getString("flutter_alarms_json", null)
                    Log.d(TAG, "📂 [LOAD ALARMS JSON] Loaded Flutter alarms from SharedPreferences: $jsonStr")
                    result.success(jsonStr)
                }

                "testAlarmRinging" -> {
                    Log.d(TAG, "🧪 [TEST ALARM] Starting native test alarm ringing service with sound & vibration")
                    val serviceIntent = Intent(this, AlarmService::class.java).apply {
                        putExtra("alarm_id", "test_id")
                        putExtra("label", "🧪 Test Ringing Alarm")
                        putExtra("vibration", true)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(serviceIntent)
                    } else {
                        startService(serviceIntent)
                    }
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }
}

