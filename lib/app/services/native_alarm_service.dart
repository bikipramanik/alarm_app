import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NativeAlarmService {
  static const MethodChannel _channel = MethodChannel('com.example.alarm_app/alarm');

  /// Schedule an exact alarm natively via MethodChannel.
  static Future<bool> scheduleAlarm({
    required String id,
    required DateTime triggerAt,
    required String label,
    String ringtone = '',
    bool vibration = true,
  }) async {
    try {
      final bool result = await _channel.invokeMethod('scheduleAlarm', {
        'id': id,
        'triggerAtMillis': triggerAt.millisecondsSinceEpoch,
        'label': label,
        'ringtone': ringtone,
        'vibration': vibration,
      });
      return result;
    } on PlatformException catch (e) {
      debugPrint('Failed to schedule native alarm: ${e.message}');
      return false;
    }
  }

  /// Cancel a scheduled alarm natively by ID.
  static Future<bool> cancelAlarm(String id) async {
    try {
      final bool result = await _channel.invokeMethod('cancelAlarm', {
        'id': id,
      });
      return result;
    } on PlatformException catch (e) {
      debugPrint('Failed to cancel native alarm: ${e.message}');
      return false;
    }
  }

  /// Stop active alarm ringing.
  static Future<bool> stopAlarm() async {
    try {
      final bool result = await _channel.invokeMethod('stopAlarm');
      return result;
    } on PlatformException catch (e) {
      debugPrint('Failed to stop native alarm: ${e.message}');
      return false;
    }
  }

  /// Check exact alarm scheduling permission (Android 12+).
  static Future<bool> checkExactAlarmPermission() async {
    try {
      final bool result = await _channel.invokeMethod('checkExactAlarmPermission');
      return result;
    } on PlatformException catch (e) {
      debugPrint('Failed to check exact alarm permission: ${e.message}');
      return false;
    }
  }

  /// Request exact alarm permission settings.
  static Future<void> requestExactAlarmPermission() async {
    try {
      await _channel.invokeMethod('requestExactAlarmPermission');
    } on PlatformException catch (e) {
      debugPrint('Failed to request exact alarm permission: ${e.message}');
    }
  }
}
