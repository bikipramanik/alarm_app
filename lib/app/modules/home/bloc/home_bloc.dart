import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/alarm_model.dart';
import 'home_event.dart';
import 'home_state.dart';

export 'home_event.dart';
export 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(_initialState()) {
    on<HomeLoadAlarms>(_onLoadAlarms);
    on<HomeToggleAlarm>(_onToggleAlarm);
    on<HomeAddAlarm>(_onAddAlarm);
    on<HomeUpdateAlarm>(_onUpdateAlarm);
    on<HomeDeleteAlarm>(_onDeleteAlarm);
    on<HomeTabChanged>(_onTabChanged);
  }

  static HomeState _initialState() {
    return const HomeState(
      alarms: [
        AlarmModel(
          id: '1',
          hour: 8,
          minute: 30,
          label: 'Example',
          repeatDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
          isEnabled: false,
        ),
        AlarmModel(
          id: '2',
          hour: 9,
          minute: 0,
          label: 'Example',
          repeatDays: ['Sun', 'Sat'],
          isEnabled: false,
        ),
      ],
      status: HomeStatus.success,
    );
  }

  void _onLoadAlarms(HomeLoadAlarms event, Emitter<HomeState> emit) {
    emit(state.copyWith(status: HomeStatus.success));
  }

  void _onToggleAlarm(HomeToggleAlarm event, Emitter<HomeState> emit) {
    final updatedAlarms = state.alarms.map((alarm) {
      if (alarm.id == event.id) {
        final newEnabled = event.isEnabled ?? !alarm.isEnabled;
        return alarm.copyWith(isEnabled: newEnabled);
      }
      return alarm;
    }).toList();

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
    ));
  }

  void _onAddAlarm(HomeAddAlarm event, Emitter<HomeState> emit) {
    final updatedAlarms = List<AlarmModel>.from(state.alarms)..add(event.alarm);
    // Sort alarms by time
    updatedAlarms.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      return aMin.compareTo(bMin);
    });

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
      message: 'Alarm set for ${event.alarm.timeFormatted}',
    ));
  }

  void _onUpdateAlarm(HomeUpdateAlarm event, Emitter<HomeState> emit) {
    final updatedAlarms = state.alarms.map((alarm) {
      if (alarm.id == event.alarm.id) {
        return event.alarm;
      }
      return alarm;
    }).toList();

    updatedAlarms.sort((a, b) {
      final aMin = a.hour * 60 + a.minute;
      final bMin = b.hour * 60 + b.minute;
      return aMin.compareTo(bMin);
    });

    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
    ));
  }

  void _onDeleteAlarm(HomeDeleteAlarm event, Emitter<HomeState> emit) {
    final updatedAlarms = state.alarms.where((a) => a.id != event.id).toList();
    emit(state.copyWith(
      alarms: updatedAlarms,
      status: HomeStatus.success,
      message: 'Alarm deleted',
    ));
  }

  void _onTabChanged(HomeTabChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(selectedTabIndex: event.tabIndex));
  }
}
