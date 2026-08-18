class AlarmModel {
  final String id;
  final int hour;
  final int minute;
  final String label;
  final List<String> repeatDays;
  final bool isEnabled;
  final String ringtone;
  final bool deleteAfterDismiss;
  final String snoozeConfig;

  const AlarmModel({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = 'Example',
    this.repeatDays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    this.isEnabled = false,
    this.ringtone = 'Default ringtone',
    this.deleteAfterDismiss = false,
    this.snoozeConfig = '5 times, 5-min interval',
  });

  String get timeFormatted {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get repeatSummary {
    if (repeatDays.isEmpty || repeatDays.contains('Once')) {
      return 'Once';
    }
    if (repeatDays.length == 7) {
      return 'Every day';
    }
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final weekends = ['Sat', 'Sun'];
    if (repeatDays.length == 5 && weekdays.every((d) => repeatDays.contains(d))) {
      return 'Mon to Fri';
    }
    if (repeatDays.length == 2 && weekends.every((d) => repeatDays.contains(d))) {
      return 'Sun Sat';
    }
    return repeatDays.join(' ');
  }

  AlarmModel copyWith({
    String? id,
    int? hour,
    int? minute,
    String? label,
    List<String>? repeatDays,
    bool? isEnabled,
    String? ringtone,
    bool? deleteAfterDismiss,
    String? snoozeConfig,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      label: label ?? this.label,
      repeatDays: repeatDays ?? this.repeatDays,
      isEnabled: isEnabled ?? this.isEnabled,
      ringtone: ringtone ?? this.ringtone,
      deleteAfterDismiss: deleteAfterDismiss ?? this.deleteAfterDismiss,
      snoozeConfig: snoozeConfig ?? this.snoozeConfig,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hour': hour,
      'minute': minute,
      'label': label,
      'repeatDays': repeatDays,
      'isEnabled': isEnabled,
      'ringtone': ringtone,
      'deleteAfterDismiss': deleteAfterDismiss,
      'snoozeConfig': snoozeConfig,
    };
  }

  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      hour: json['hour'] as int? ?? 8,
      minute: json['minute'] as int? ?? 0,
      label: json['label'] as String? ?? 'Alarm',
      repeatDays: (json['repeatDays'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      isEnabled: json['isEnabled'] as bool? ?? false,
      ringtone: json['ringtone'] as String? ?? 'Default ringtone',
      deleteAfterDismiss: json['deleteAfterDismiss'] as bool? ?? false,
      snoozeConfig: json['snoozeConfig'] as String? ?? '5 times, 5-min interval',
    );
  }
}

