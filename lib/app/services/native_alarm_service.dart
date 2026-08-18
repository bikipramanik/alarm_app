import 'dart:convert';
import 'package:flutter/services.dart';
import '../data/models/alarm_model.dart';

typedef OnNativeAlarmRingingCallback = void Function(String id, String label);

class NativeAlarmService {
  static const MethodChannel _channel = MethodChannel('com.example.alarm_app/alarm');
  static OnNativeAlarmRingingCallback? _onRingingCallback;

  /// Initialize channel handlers for native-to-dart messages
  static void init({OnNativeAlarmRingingCallback? onRinging}) {
    _onRingingCallback = onRinging;
    _channel.setMethodCallHandler((call) async {
      print('⏰ [ALARM APP] 📡 MethodChannel call received from native: ${call.method}');
      if (call.method == 'onAlarmRinging') {
        final Map<dynamic, dynamic> args = call.arguments as Map<dynamic, dynamic>;
        final String id = args['id']?.toString() ?? '1';
        final String label = args['label']?.toString() ?? 'Alarm';
        print('⏰ [ALARM APP] 🔔 NATIVE ALARM RINGING EVENT! ID=$id, Label=$label');
        if (_onRingingCallback != null) {
          _onRingingCallback!(id, label);
        }
      }
    });
  }

  /// Schedule an exact alarm natively via MethodChannel.
  static Future<bool> scheduleAlarm({
    required String id,
    required DateTime triggerAt,
    required String label,
    String ringtone = '',
    bool vibration = true,
  }) async {
    print('⏰ [ALARM APP] 🟢 SCHEDULING ALARM natively: ID=$id, Label="$label", TriggerAt=$triggerAt');
    try {
      final bool result = await _channel.invokeMethod('scheduleAlarm', {
        'id': id,
        'triggerAtMillis': triggerAt.millisecondsSinceEpoch,
        'label': label,
        'ringtone': ringtone,
        'vibration': vibration,
      });
      print('⏰ [ALARM APP] ✅ Alarm scheduled result: $result');
      return result;
    } on PlatformException catch (e) {
      print('⏰ [ALARM APP] ❌ Failed to schedule native alarm: ${e.message}');
      return false;
    }
  }

  /// Cancel a scheduled alarm natively by ID.
  static Future<bool> cancelAlarm(String id) async {
    print('⏰ [ALARM APP] 🔴 CANCELLING ALARM natively: ID=$id');
    try {
      final bool result = await _channel.invokeMethod('cancelAlarm', {
        'id': id,
      });
      print('⏰ [ALARM APP] 🗑️ Native alarm cancelled result: $result');
      return result;
    } on PlatformException catch (e) {
      print('⏰ [ALARM APP] ❌ Failed to cancel native alarm: ${e.message}');
      return false;
    }
  }

  /// Stop active alarm ringing.
  static Future<bool> stopAlarm() async {
    print('⏰ [ALARM APP] 🛑 STOPPING ALARM RINGING natively');
    try {
      final bool result = await _channel.invokeMethod('stopAlarm');
      print('⏰ [ALARM APP] 🔕 Native alarm stop result: $result');
      return result;
    } on PlatformException catch (e) {
      print('⏰ [ALARM APP] ❌ Failed to stop native alarm: ${e.message}');
      return false;
    }
  }

  /// Trigger test alarm ringing with sound & vibration.
  static Future<bool> testRinging() async {
    print('⏰ [ALARM APP] 🧪 Triggering native test ringing sound and vibration...');
    try {
      final bool result = await _channel.invokeMethod('testAlarmRinging');
      return result;
    } catch (e) {
      print('⏰ [ALARM APP] ⚠️ Failed to start native test alarm: $e');
      return false;
    }
  }

  /// Check exact alarm scheduling permission (Android 12+).
  static Future<bool> checkExactAlarmPermission() async {
    print('⏰ [ALARM APP] 📋 Checking exact alarm permission...');
    try {
      final bool result = await _channel.invokeMethod('checkExactAlarmPermission');
      print('⏰ [ALARM APP] 📋 Exact alarm permission state: $result');
      return result;
    } on PlatformException catch (e) {
      print('⏰ [ALARM APP] ❌ Failed to check exact alarm permission: ${e.message}');
      return false;
    }
  }

  /// Request exact alarm permission settings.
  static Future<void> requestExactAlarmPermission() async {
    print('⏰ [ALARM APP] ⚙️ Requesting exact alarm permission...');
    try {
      await _channel.invokeMethod('requestExactAlarmPermission');
    } on PlatformException catch (e) {
      print('⏰ [ALARM APP] ❌ Failed to request exact alarm permission: ${e.message}');
    }
  }

  /// Save alarms list to persistent storage via native SharedPreferences.
  static Future<bool> saveAlarms(List<AlarmModel> alarms) async {
    final jsonList = alarms.map((a) => a.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    print('⏰ [ALARM APP] 💾 Saving ${alarms.length} alarms to disk storage...');
    try {
      await _channel.invokeMethod('saveAlarmsJson', {'json': jsonString});
      return true;
    } catch (e) {
      print('⏰ [ALARM APP] ❌ Failed to save alarms: $e');
      return false;
    }
  }

  /// Load saved alarms list from persistent storage.
  static Future<List<AlarmModel>?> loadAlarms() async {
    print('⏰ [ALARM APP] 📂 Loading alarms from disk storage...');
    try {
      final String? jsonString = await _channel.invokeMethod<String>('loadAlarmsJson');
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> list = jsonDecode(jsonString) as List<dynamic>;
        final alarms = list.map((item) => AlarmModel.fromJson(item as Map<String, dynamic>)).toList();
        print('⏰ [ALARM APP] ✅ Restored ${alarms.length} saved alarms from disk!');
        return alarms;
      }
    } catch (e) {
      print('⏰ [ALARM APP] ⚠️ Could not load alarms from disk: $e');
    }
    return null;
  }
}


