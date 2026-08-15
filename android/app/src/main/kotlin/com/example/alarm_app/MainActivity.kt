package com.example.alarm_app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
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

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        alarmScheduler = AlarmScheduler(this)
        nativeAlarmStore = NativeAlarmStore(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    val id = call.argument<String>("id") ?: ""
                    val triggerAtMillis = call.argument<Number>("triggerAtMillis")?.toLong() ?: 0L
                    val label = call.argument<String>("label") ?: "Alarm"
                    val ringtone = call.argument<String>("ringtone") ?: ""
                    val vibration = call.argument<Boolean>("vibration") ?: true

                    if (id.isNotEmpty() && triggerAtMillis > 0) {
                        alarmScheduler.schedule(id, triggerAtMillis, label, ringtone, vibration)
                        nativeAlarmStore.saveAlarm(
                            NativeAlarmData(id, triggerAtMillis, label, ringtone, vibration)
                        )
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGS", "Invalid id or triggerAtMillis", null)
                    }
                }

                "cancelAlarm" -> {
                    val id = call.argument<String>("id") ?: ""
                    if (id.isNotEmpty()) {
                        alarmScheduler.cancel(id)
                        nativeAlarmStore.removeAlarm(id)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGS", "Invalid id", null)
                    }
                }

                "stopAlarm" -> {
                    val serviceIntent = Intent(this, AlarmService::class.java).apply {
                        action = AlarmService.ACTION_STOP_ALARM
                    }
                    startService(serviceIntent)
                    result.success(true)
                }

                "checkExactAlarmPermission" -> {
                    val hasPermission = alarmScheduler.canScheduleExactAlarms()
                    result.success(hasPermission)
                }

                "requestExactAlarmPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                            data = "package:$packageName".toUri()
                        }
                        startActivity(intent)
                    }
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }
}
