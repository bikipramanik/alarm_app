import 'package:equatable/equatable.dart';
import '../../../data/models/alarm_model.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeLoadAlarms extends HomeEvent {
  const HomeLoadAlarms();
}

class HomeToggleAlarm extends HomeEvent {
  final String id;
  final bool? isEnabled;

  const HomeToggleAlarm(this.id, {this.isEnabled});

  @override
  List<Object?> get props => [id, isEnabled];
}

class HomeAddAlarm extends HomeEvent {
  final AlarmModel alarm;

  const HomeAddAlarm(this.alarm);

  @override
  List<Object?> get props => [alarm];
}

class HomeUpdateAlarm extends HomeEvent {
  final AlarmModel alarm;

  const HomeUpdateAlarm(this.alarm);

  @override
  List<Object?> get props => [alarm];
}

class HomeDeleteAlarm extends HomeEvent {
  final String id;

  const HomeDeleteAlarm(this.id);

  @override
  List<Object?> get props => [id];
}

class HomeTabChanged extends HomeEvent {
  final int tabIndex;

  const HomeTabChanged(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}
