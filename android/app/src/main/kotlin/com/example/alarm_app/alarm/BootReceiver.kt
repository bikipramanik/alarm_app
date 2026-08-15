package com.example.alarm_app.alarm

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import com.example.alarm_app.data.NativeAlarmStore

class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        Log.d("BootReceiver", "Received intent action: $action")

        if (action == Intent.ACTION_BOOT_COMPLETED || action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            val store = NativeAlarmStore(context)
            val scheduler = AlarmScheduler(context)
            val currentTime = System.currentTimeMillis()

            val alarms = store.getAllAlarms()
            Log.d("BootReceiver", "Rescheduling ${alarms.size} alarms after boot")

            for (alarm in alarms) {
                if (alarm.triggerAtMillis > currentTime) {
                    scheduler.schedule(
                        id = alarm.id,
                        triggerAtMillis = alarm.triggerAtMillis,
                        label = alarm.label,
                        ringtone = alarm.ringtone,
                        vibration = alarm.vibration
                    )
                    Log.d("BootReceiver", "Rescheduled alarm ${alarm.id} for timestamp ${alarm.triggerAtMillis}")
                } else {
                    store.removeAlarm(alarm.id)
                }
            }
        }
    }
}
