import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/helpers/alarm_helper.dart';
import '../../../data/models/alarm_model.dart';
import '../../../services/native_alarm_service.dart';
import 'home_event.dart';
import 'home_state.dart';

export 'home_event.dart';
export 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  Timer? _timer;
  final Set<String> _rangThisMinute = {};

  HomeBloc() : super(_initialState()) {
    print('⏰ [ALARM APP] 🚀 Initializing HomeBloc...');
    
    // Initialize native channel callbacks
    NativeAlarmService.init(
      onRinging: (id, label) {
        print('⏰ [ALARM APP] 🔔 Received ringing callback from Native: ID=$id, Label=$label');
        add(HomeAlarmTriggered(id: id, label: label));
      },
    );

    // Setup periodic timer check for foreground alarms
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _checkForegroundAlarms());

    on<HomeLoadAlarms>(_onLoadAlarms);
    on<HomeToggleAlarm>(_onToggleAlarm);
    on<HomeAddAlarm>(_onAddAlarm);
    on<HomeUpdateAlarm>(_onUpdateAlarm);
    on<HomeDeleteAlarm>(_onDeleteAlarm);
    on<HomeAlarmTriggered>(_onAlarmTriggered);
    on<HomeStopRinging>(_onStopRinging);
    on<HomeSnoozeRinging>(_onSnoozeRinging);
    on<HomeTestRinging>(_onTestRinging);
    on<HomeTabChanged>(_onTabChanged);
  }

  static HomeState _initialState() {
    return const HomeState(
      alarms: [
        AlarmModel(
          id: '1',
          hour: 8,
          minute: 30,
          label: 'Morning Workout',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          isEnabled: false,
        ),
        AlarmModel(
          id: '2',
          hour: 9,
          minute: 0,
          label: 'Work Meeting',
          repeatDays: ['Sun', 'Sat'],
          isEnabled: false,
        ),
      ],
      status: HomeStatus.success,
    );
  }

  @override
  Future<void> close() {
    print('⏰ [ALARM APP] 🛑 Closing HomeBloc...');
    _timer?.cancel();
    return super.close();
  }

  void _checkForegroundAlarms() {
    final now = DateTime.now();
    final minuteKey = '${now.year}-${now.month}-${now.day}-${now.hour}:${now.minute}';
    
    for (final alarm in state.alarms) {
      if (alarm.isEnabled && alarm.hour == now.hour && alarm.minute == now.minute) {
        final ringKey = '$minuteKey-${alarm.id}';
        if (!_rangThisMinute.contains(ringKey)) {
          _rangThisMinute.add(ringKey);
          print('⏰ [ALARM APP] ⏱️ FOREGROUND TIMER MATCH! Triggering alarm id=${alarm.id} (${alarm.label})');
          add(HomeAlarmTriggered(id: alarm.id, label: alarm.label));
        }
      }
    }
  }

  Future<void> _onLoadAlarms(HomeLoadAlarms event, Emitter<HomeState> emit) async {
    print('⏰ [ALARM APP] 📋 Loading alarms from storage...');
    final savedAlarms = await NativeAlarmService.loadAlarms();
    if (savedAlarms != null) {
      print('⏰ [ALARM APP] 📂 Restored ${savedAlarms.length} saved alarms from persistent storage!');
      emit(state.copyWith(alarms: savedAlarms, status: HomeStatus.success));
    } else {
      print('⏰ [ALARM APP] 📌 Initial launch: Saving initial default alarms to storage...');
      await NativeAlarmService.saveAlarms(state.alarms);
      emit(state.copyWith(status: HomeStatus.success));
    }
  }

  Future<void> _onToggleAlarm(HomeToggleAlarm event, Emitter<HomeState> emit) async {
    final updatedAlarms = state.alarms.map((alarm) {
      if (alarm.id == event.id) {
        final newEnabled = event.isEnabled ?? !alarm.isEnabled;
        final updated = alarm.copyWith(isEnabled: newEnabled);

        if (newEnabled) {
          final triggerAt = AlarmHelper.getNextOccurrence(updated);
          print('⏰ [ALARM APP] 🟢 ALARM ACTIVATED: ID ${updated.id} (${updated.timeFormatted}) -> Next trigger: $triggerAt');
          NativeAlarmService.scheduleAlarm(
            id: updated.id,
            triggerAt: triggerAt,
            label: updated.label,
            ringtone: updated.ringtone,
          );
        } else {
          print('⏰ [ALARM APP] 🔴 ALARM DEACTIVATED: ID ${updated.id}');
          NativeAlarmService.cancelAlarm(updated.id);
        }

        return updated;
      }
      return alarm;
    }).toList();

    await NativeAlarmService.saveAlarms(updatedAlarms);

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
      message: 'Alarm state updated',
    ));
  }

  Future<void> _onAddAlarm(HomeAddAlarm event, Emitter<HomeState> emit) async {
    final newAlarm = event.alarm;
    print('⏰ [ALARM APP] ➕ ADDING NEW ALARM: Time ${newAlarm.timeFormatted}, Label "${newAlarm.label}", Enabled=${newAlarm.isEnabled}');
    
    final updatedAlarms = List<AlarmModel>.from(state.alarms)..add(newAlarm);
    
    // Sort alarms by time
    updatedAlarms.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      return aMin.compareTo(bMin);
    });

    if (newAlarm.isEnabled) {
      final triggerAt = AlarmHelper.getNextOccurrence(newAlarm);
      print('⏰ [ALARM APP] 🟢 Scheduling newly created alarm: $triggerAt');
      NativeAlarmService.scheduleAlarm(
        id: newAlarm.id,
        triggerAt: triggerAt,
        label: newAlarm.label,
        ringtone: newAlarm.ringtone,
      );
    }

    await NativeAlarmService.saveAlarms(updatedAlarms);

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
      message: '➕ Alarm set for ${newAlarm.timeFormatted}',
    ));
  }

  Future<void> _onUpdateAlarm(HomeUpdateAlarm event, Emitter<HomeState> emit) async {
    print('⏰ [ALARM APP] ✏️ UPDATING ALARM: ID ${event.alarm.id}');
    final updatedAlarms = state.alarms.map((alarm) {
      if (alarm.id == event.alarm.id) {
        final updated = event.alarm;
        if (updated.isEnabled) {
          final triggerAt = AlarmHelper.getNextOccurrence(updated);
          print('⏰ [ALARM APP] 🟢 Rescheduling updated alarm ID ${updated.id} for $triggerAt');
          NativeAlarmService.scheduleAlarm(
            id: updated.id,
            triggerAt: triggerAt,
            label: updated.label,
            ringtone: updated.ringtone,
          );
        } else {
          print('⏰ [ALARM APP] 🔴 Cancelling updated disabled alarm ID ${updated.id}');
          NativeAlarmService.cancelAlarm(updated.id);
        }
        return updated;
      }
      return alarm;
    }).toList();

    updatedAlarms.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      return aMin.compareTo(bMin);
    });

    await NativeAlarmService.saveAlarms(updatedAlarms);

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
      message: '✏️ Alarm updated',
    ));
  }

  Future<void> _onDeleteAlarm(HomeDeleteAlarm event, Emitter<HomeState> emit) async {
    print('⏰ [ALARM APP] 🗑️ DELETING ALARM: ID ${event.id}');
    NativeAlarmService.cancelAlarm(event.id);
    final updatedAlarms = state.alarms.where((a) => a.id != event.id).toList();
    
    await NativeAlarmService.saveAlarms(updatedAlarms);

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
      message: '🗑️ Alarm deleted',
    ));
  }

  void _onAlarmTriggered(HomeAlarmTriggered event, Emitter<HomeState> emit) {
    print('⏰ [ALARM APP] 🔔 SHOWING ALARM RINGING UI OVERLAY! ID=${event.id}, Label="${event.label}"');
    emit(state.copyWith(
      isRinging: true,
      ringingId: event.id,
      ringingLabel: event.label,
    ));
  }

  void _onStopRinging(HomeStopRinging event, Emitter<HomeState> emit) {
    print('⏰ [ALARM APP] 🛑 USER TAPPED STOP ALARM! Closing Ringing UI overlay and stopping sound...');
    NativeAlarmService.stopAlarm();
    emit(state.copyWith(
      isRinging: false,
      message: '🛑 Alarm Stopped',
    ));
  }

  void _onSnoozeRinging(HomeSnoozeRinging event, Emitter<HomeState> emit) {
    print('⏰ [ALARM APP] 💤 USER TAPPED SNOOZE (5 Min)! Scheduling snooze alarm...');
    NativeAlarmService.stopAlarm();
    
    // Schedule snooze for 5 mins later
    final snoozeTime = DateTime.now().add(const Duration(minutes: 5));
    NativeAlarmService.scheduleAlarm(
      id: '${state.ringingId}_snooze',
      triggerAt: snoozeTime,
      label: '${state.ringingLabel} (Snoozed)',
    );

    emit(state.copyWith(
      isRinging: false,
      message: '💤 Snoozed for 5 minutes',
    ));
  }

  void _onTestRinging(HomeTestRinging event, Emitter<HomeState> emit) {
    print('⏰ [ALARM APP] 🧪 TESTING ALARM RINGING UI OVERLAY AND NATIVE SOUND...');
    NativeAlarmService.testRinging();
    emit(state.copyWith(
      isRinging: true,
      ringingId: 'test_id',
      ringingLabel: '🧪 Test Ringing Alarm',
    ));
  }

  void _onTabChanged(HomeTabChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(selectedTabIndex: event.tabIndex));
  }
}

