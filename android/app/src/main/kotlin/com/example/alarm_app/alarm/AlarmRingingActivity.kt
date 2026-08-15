package com.example.alarm_app.alarm

import android.annotation.SuppressLint
import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.graphics.toColorInt

class AlarmRingingActivity : Activity() {

    private var alarmId: String = "1"
    private var label: String = "Alarm"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        alarmId = intent.getStringExtra("alarm_id") ?: "1"
        label = intent.getStringExtra("label") ?: "Alarm"

        setupLockscreenFlags()
        buildLayout()
    }

    private fun setupLockscreenFlags() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                        WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                        WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
                        WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            )
        }
    }

    @SuppressLint("SetTextI18n")
    private fun buildLayout() {
        val rootLayout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor("#121212".toColorInt())
            gravity = Gravity.CENTER
            setPadding(48, 48, 48, 48)
        }

        val titleView = TextView(this).apply {
            text = "⏰ ALARM RINGING"
            textSize = 24f
            setTextColor("#FF9500".toColorInt())
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
        }

        val labelView = TextView(this).apply {
            text = label
            textSize = 32f
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 32, 0, 64)
        }

        val dismissButton = Button(this).apply {
            text = "DISMISS"
            textSize = 18f
            setTextColor(Color.WHITE)
            setBackgroundColor("#FF3B30".toColorInt())
            setPadding(32, 24, 32, 24)
            setOnClickListener {
                dismissAlarm()
            }
        }

        val snoozeButton = Button(this).apply {
            text = "SNOOZE (5 Min)"
            textSize = 18f
            setTextColor(Color.WHITE)
            setBackgroundColor("#3A3A3C".toColorInt())
            setPadding(32, 24, 32, 24)
            val params = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.WRAP_CONTENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                topMargin = 32
            }
            layoutParams = params
            setOnClickListener {
                snoozeAlarm()
            }
        }

        rootLayout.addView(titleView)
        rootLayout.addView(labelView)
        rootLayout.addView(dismissButton)
        rootLayout.addView(snoozeButton)

        setContentView(rootLayout)
    }

    private fun dismissAlarm() {
        val serviceIntent = Intent(this, AlarmService::class.java).apply {
            action = AlarmService.ACTION_STOP_ALARM
        }
        startService(serviceIntent)
        finish()
    }

    private fun snoozeAlarm() {
        // Stop current ringing service
        dismissAlarm()
        
        // Schedule snooze alarm + 5 minutes
        val snoozeTimeMillis = System.currentTimeMillis() + (5 * 60 * 1000)
        val scheduler = AlarmScheduler(this)
        scheduler.schedule(alarmId, snoozeTimeMillis, "$label (Snoozed)")
    }
}
