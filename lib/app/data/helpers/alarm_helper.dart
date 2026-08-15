import '../models/alarm_model.dart';

class AlarmHelper {
  static const Map<String, int> _dayToWeekday = {
    'Mon': DateTime.monday,
    'Tue': DateTime.tuesday,
    'Wed': DateTime.wednesday,
    'Thu': DateTime.thursday,
    'Fri': DateTime.friday,
    'Sat': DateTime.saturday,
    'Sun': DateTime.sunday,
  };

  /// Calculate the exact next DateTime occurrence for a given alarm model.
  static DateTime getNextOccurrence(AlarmModel alarm) {
    final now = DateTime.now();
    final todayCandidate = DateTime(
      now.year,
      now.month,
      now.day,
      alarm.hour,
      alarm.minute,
    );

    // If one-time alarm
    if (alarm.repeatDays.isEmpty || alarm.repeatDays.contains('Once')) {
      if (todayCandidate.isAfter(now)) {
        return todayCandidate;
      }
      return todayCandidate.add(const Duration(days: 1));
    }

    // If repeating alarm with selected days
    final targetWeekdays = alarm.repeatDays
        .map((d) => _dayToWeekday[d])
        .whereType<int>()
        .toSet();

    if (targetWeekdays.isEmpty) {
      if (todayCandidate.isAfter(now)) {
        return todayCandidate;
      }
      return todayCandidate.add(const Duration(days: 1));
    }

    for (int daysAhead = 0; daysAhead <= 7; daysAhead++) {
      final candidate = todayCandidate.add(Duration(days: daysAhead));
      if (candidate.isAfter(now) && targetWeekdays.contains(candidate.weekday)) {
        return candidate;
      }
    }

    return todayCandidate.add(const Duration(days: 1));
  }
}
