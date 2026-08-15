package com.example.alarm_app.alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log

//Take an alarm from Flutter and tell Android:
// "At this exact time, wake up and send this information to my AlarmReceiver."
class AlarmScheduler(private val context: Context) {
//    gets Android's system alarm manager.
//
//    Think of AlarmManager as an Android alarm clock service.
//
//    You tell it:
//
//    Wake me at 8:30 AM.
//
//    Android keeps track of that request.
//
//    Later:
//
//    8:30 AM
//    ↓
//    Android triggers your PendingIntent
//    ↓
//    AlarmReceiver
//
//    Important:
//
//    AlarmManager does NOT play your ringtone.
//
//    It only says:
//
//    "At this time, execute this action."
//
//    The ringtone, vibration, UI, etc. will happen later in your AlarmReceiver / AlarmService.
    private val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager


    fun schedule(id: String, triggerAtMillis: Long, label: String, ringtone: String = "", vibration: Boolean = true) {
//        putExtra() means:
//
//        Attach additional data to the Intent.

        //later when we need to ring the alarm we need this information that is why we have put this extra things
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra("alarm_id", id)
            putExtra("label", label)
            putExtra("ringtone", ringtone)
            putExtra("vibration", vibration)
        }

        val requestCode = id.hashCode()
//Android, keep this instruction and execute it later on my behalf
        //Android, create a PendingIntent that will broadcast this Intent to my AlarmReceiver.
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        //FLAG_UPDATE_CURRENT : If Android already has an equivalent PendingIntent, update its extras with the new Intent data.
            //FLAG_IMMUTABLE : The PendingIntent cannot be modified by the receiver/other app after we create it.
        )

        val alarmClockInfo = AlarmManager.AlarmClockInfo(triggerAtMillis, pendingIntent)//when and what

        if (canScheduleExactAlarms()) {
            //Schedule this as an alarm-clock alarm.
            alarmManager.setAlarmClock(alarmClockInfo, pendingIntent)

            Log.d("AlarmScheduler", "Alarm scheduled successfully for id: $id at $triggerAtMillis")
        } else {
            Log.w("AlarmScheduler", "Cannot schedule exact alarm: exact alarm permission not granted.")
        }
    }

    fun cancel(id: String) {
        val intent = Intent(context, AlarmReceiver::class.java)
        val requestCode = id.hashCode()

        val pendingIntent = PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
            //FLAG_NO_CREATE : Don't create a new PendingIntent. Just give me the existing one if it already exists
        )

        if (pendingIntent != null) {
            //Remove this scheduled alarm from Android's AlarmManager
            alarmManager.cancel(pendingIntent)
            pendingIntent.cancel() //invalidates the PendingIntent itself.
            Log.d("AlarmScheduler", "Alarm cancelled for id: $id")
        }
    }

    fun canScheduleExactAlarms(): Boolean { //Am I currently allowed to schedule exact alarms?
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) { //Android 12+
            try {
                val method = AlarmManager::class.java.getMethod("canScheduleExactAlarm")
                (method.invoke(alarmManager) as? Boolean) ?: true
            } catch (e: Exception) {
                true
            }
        } else {
            true
        }
    }
}
