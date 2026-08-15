package com.example.alarm_app.alarm

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.core.content.ContextCompat
//"Create an Android BroadcastReceiver called AlarmReceiver."
//
//BroadcastReceiver is an Android component designed to receive broadcasts/events
class AlarmReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val alarmId = intent.getStringExtra("alarm_id") ?: "unknown" //"Give me the String stored under the key alarm_id."
        val label = intent.getStringExtra("label") ?: "Alarm"
        
        Log.d("AlarmReceiver", "🔥 ALARM TRIGGERED! ID: $alarmId, Label: $label")

        val serviceIntent = Intent(context, AlarmService::class.java).apply {
            putExtras(intent)
        }

        try {
            ContextCompat.startForegroundService(context, serviceIntent)//Android, start my AlarmService as a foreground service
            //Because your alarm needs to continue running while your application isn't in the foreground.
        } catch (e: Exception) {
            Log.e("AlarmReceiver", "Failed to start AlarmService", e)
        }
    }
}
