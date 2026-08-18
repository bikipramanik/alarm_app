import 'package:equatable/equatable.dart';
import '../../../data/models/alarm_model.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final List<AlarmModel> alarms;
  final int selectedTabIndex;
  final HomeStatus status;
  final String? message;
  final bool isRinging;
  final String ringingLabel;
  final String ringingId;

  const HomeState({
    this.alarms = const [],
    this.selectedTabIndex = 0,
    this.status = HomeStatus.initial,
    this.message,
    this.isRinging = false,
    this.ringingLabel = 'Alarm',
    this.ringingId = '1',
  });

  int get activeCount => alarms.where((a) => a.isEnabled).length;

  String get statusMessage {
    final activeAlarms = alarms.where((a) => a.isEnabled).toList();
    if (activeAlarms.isEmpty) {
      return '🔴 All Alarms Off';
    }
    final now = DateTime.now();
    int minDifferenceMinutes = 7 * 24 * 60; // 1 week cap
    for (final alarm in activeAlarms) {
      final alarmToday = DateTime(now.year, now.month, now.day, alarm.hour, alarm.minute);
      var diff = alarmToday.difference(now).inMinutes;
      if (diff <= 0) {
        diff += 24 * 60; // next day
      }
      if (diff < minDifferenceMinutes) {
        minDifferenceMinutes = diff;
      }
    }
    final hours = minDifferenceMinutes ~/ 60;
    final mins = minDifferenceMinutes % 60;
    if (hours > 0 && mins > 0) {
      return '⏰ Next alarm in $hours hr $mins min';
    } else if (hours > 0) {
      return '⏰ Next alarm in $hours hr';
    } else {
      return '⏰ Next alarm in $mins min';
    }
  }

  HomeState copyWith({
    List<AlarmModel>? alarms,
    int? selectedTabIndex,
    HomeStatus? status,
    String? message,
    bool? isRinging,
    String? ringingLabel,
    String? ringingId,
  }) {
    return HomeState(
      alarms: alarms ?? this.alarms,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      status: status ?? this.status,
      message: message,
      isRinging: isRinging ?? this.isRinging,
      ringingLabel: ringingLabel ?? this.ringingLabel,
      ringingId: ringingId ?? this.ringingId,
    );
  }

  @override
  List<Object?> get props => [
        alarms,
        selectedTabIndex,
        status,
        message,
        isRinging,
        ringingLabel,
        ringingId,
      ];
}

