package com.example.alarm_app.data

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import androidx.core.content.edit

data class NativeAlarmData(
    val id: String,
    val triggerAtMillis: Long,
    val label: String,
    val ringtone: String,
    val vibration: Boolean
)

class NativeAlarmStore(context: Context) {

    private val prefs: SharedPreferences =
        context.getSharedPreferences("native_alarm_prefs", Context.MODE_PRIVATE)

    fun saveAlarm(alarm: NativeAlarmData) {
        val list = getAllAlarms().toMutableList()
        list.removeAll { it.id == alarm.id }
        list.add(alarm)
        saveList(list)
    }

    fun removeAlarm(id: String) {
        val list = getAllAlarms().toMutableList()
        list.removeAll { it.id == id }
        saveList(list)
    }

    fun getAllAlarms(): List<NativeAlarmData> {
        val jsonString = prefs.getString("scheduled_alarms", "[]") ?: "[]"
        val result = mutableListOf<NativeAlarmData>()
        try {
            val array = JSONArray(jsonString)
            for (i in 0 until array.length()) {
                val obj = array.getJSONObject(i)
                result.add(
                    NativeAlarmData(
                        id = obj.getString("id"),
                        triggerAtMillis = obj.getLong("triggerAtMillis"),
                        label = obj.optString("label", "Alarm"),
                        ringtone = obj.optString("ringtone", ""),
                        vibration = obj.optBoolean("vibration", true)
                    )
                )
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        return result
    }

    private fun saveList(list: List<NativeAlarmData>) {
        val array = JSONArray()
        for (item in list) {
            val obj = JSONObject().apply {
                put("id", item.id)
                put("triggerAtMillis", item.triggerAtMillis)
                put("label", item.label)
                put("ringtone", item.ringtone)
                put("vibration", item.vibration)
            }
            array.put(obj)
        }
        prefs.edit { putString("scheduled_alarms", array.toString()) }
    }
}
