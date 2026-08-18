package com.example.alarm_app.alarm

import android.Manifest
import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.IBinder
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.Log
import androidx.annotation.RequiresPermission
import androidx.core.app.NotificationCompat
import com.example.alarm_app.R

import com.example.alarm_app.MainActivity

class AlarmService : Service() {

    //You need two things while the alarm is ringing.
    private var mediaPlayer: MediaPlayer? = null
    private var vibrator: Vibrator? = null
    private var ringtonePlayer: android.media.Ringtone? = null

    companion object {
        const val CHANNEL_ID = "alarm_ringing_channel"
        const val NOTIFICATION_ID = 1001
        const val ACTION_STOP_ALARM = "com.example.alarm_app.STOP_ALARM"
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }

    @RequiresPermission(Manifest.permission.VIBRATE)
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP_ALARM) {//The user wants to stop the alarm
            Log.d("AlarmService", "🛑 [STOP ALARM] Stopping ringing service...")
            stopRinging()
            stopSelf()
            return START_NOT_STICKY//If this service is killed, don't automatically recreate it
        }

        val alarmId = intent?.getStringExtra("alarm_id") ?: "1"
        val label = intent?.getStringExtra("label") ?: "Alarm"
        val ringtoneUriStr = intent?.getStringExtra("ringtone")
        val enableVibration = intent?.getBooleanExtra("vibration", true) ?: true

        Log.d("AlarmService", "🔔 [ALARM RINGING] Starting ringing service for alarm id=$alarmId ($label)")

        // Notify Flutter UI if open or active
        MainActivity.notifyFlutterAlarmRinging(alarmId, label)

        val notification = buildForegroundNotification(alarmId, label)
        startForeground(NOTIFICATION_ID, notification)

        startRingtone(ringtoneUriStr)
        if (enableVibration) {
            startVibration()
        }

        return START_STICKY
    }

    private fun startRingtone(ringtoneUriStr: String?) {
        try {
            var soundUri: Uri? = null

            // Check if ringtoneUriStr is a valid URI string
            if (!ringtoneUriStr.isNull_or_empty() && (
                    ringtoneUriStr!!.startsWith("content://") ||
                    ringtoneUriStr.startsWith("file://") ||
                    ringtoneUriStr.startsWith("android.resource://")
                )) {
                try {
                    soundUri = Uri.parse(ringtoneUriStr)
                } catch (e: Exception) {
                    Log.w("AlarmService", "⚠️ Could not parse ringtone URI: $ringtoneUriStr", e)
                }
            }

            // Fallback to System Alarm sound, Notification sound, or Ringtone sound
            if (soundUri == null) {
                soundUri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            }

            Log.d("AlarmService", "🔊 Playing alarm ringtone from URI: $soundUri")

            if (soundUri != null) {
                try {
                    mediaPlayer = MediaPlayer().apply {
                        setDataSource(applicationContext, soundUri)
                        setAudioAttributes(
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_ALARM)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build()
                        )
                        isLooping = true
                        prepare()
                        start()
                    }
                    Log.d("AlarmService", "🎶 MediaPlayer successfully playing ringtone!")
                    return
                } catch (mpEx: Exception) {
                    Log.e("AlarmService", "⚠️ MediaPlayer failed, trying RingtoneManager fallback", mpEx)
                }

                // Secondary Fallback using RingtoneManager
                try {
                    ringtonePlayer = RingtoneManager.getRingtone(applicationContext, soundUri)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                        ringtonePlayer?.isLooping = true
                    }
                    ringtonePlayer?.play()
                    Log.d("AlarmService", "🔔 RingtoneManager fallback playing ringtone!")
                } catch (rtEx: Exception) {
                    Log.e("AlarmService", "❌ RingtoneManager fallback failed", rtEx)
                }
            }
        } catch (e: Exception) {
            Log.e("AlarmService", "❌ Error starting ringtone", e)
        }
    }

    @RequiresPermission(Manifest.permission.VIBRATE)
    private fun startVibration() {
        try {
            vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vibratorManager = getSystemService(VIBRATOR_MANAGER_SERVICE) as VibratorManager
                vibratorManager.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(VIBRATOR_SERVICE) as Vibrator
            }

            val pattern = longArrayOf(0, 500, 500)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator?.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                vibrator?.vibrate(pattern, 0)
            }
        } catch (e: Exception) {
            Log.e("AlarmService", "Error starting vibration", e)
        }
    }

    @RequiresPermission(Manifest.permission.VIBRATE)
    private fun stopRinging() {
        try {
            mediaPlayer?.stop()
            mediaPlayer?.release()
            mediaPlayer = null
        } catch (e: Exception) {
            Log.e("AlarmService", "Error stopping player", e)
        }

        try {
            ringtonePlayer?.stop()
            ringtonePlayer = null
        } catch (e: Exception) {
            Log.e("AlarmService", "Error stopping ringtonePlayer", e)
        }

        try {
            vibrator?.cancel()
            vibrator = null
        } catch (e: Exception) {
            Log.e("AlarmService", "Error stopping vibrator", e)
        }
    }

    @SuppressLint("FullScreenIntentPolicy")
    private fun buildForegroundNotification(alarmId: String, label: String): Notification {
        val ringingIntent = Intent(this, AlarmRingingActivity::class.java).apply {
            putExtra("alarm_id", alarmId)
            putExtra("label", label)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }

        val fullScreenPendingIntent = PendingIntent.getActivity(
            this,
            alarmId.hashCode(),
            ringingIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val stopIntent = Intent(this, AlarmService::class.java).apply {
            action = ACTION_STOP_ALARM
        }
        val stopPendingIntent = PendingIntent.getService(
            this,
            alarmId.hashCode() + 1,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Alarm Ringing")
            .setContentText(label)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setFullScreenIntent(fullScreenPendingIntent, true)
            .setOngoing(true)
            .addAction(R.mipmap.ic_launcher, "Dismiss", stopPendingIntent)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Alarm Ringing Service",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Channel for active alarm ringing notifications"
                setSound(null, null)
                enableVibration(false)
            }
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        stopRinging()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}

private fun String?.isNull_or_empty(): Boolean = this == null || this.trim().isEmpty()
