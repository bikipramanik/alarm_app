import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/alarm_model.dart';
import '../../../theme/app_theme.dart';
import '../bloc/home_bloc.dart';
import 'new_alarm_view.dart';
import 'ringing_view.dart';
import 'widgets/alarm_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc()..add(const HomeLoadAlarms()),
      child: const _HomeViewBody(),
    );
  }
}

class _HomeViewBody extends StatelessWidget {
  const _HomeViewBody();

  void _openNewAlarmView(BuildContext context, {AlarmModel? existingAlarm}) {
    final homeBloc = context.read<HomeBloc>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => BlocProvider.value(
          value: homeBloc,
          child: NewAlarmView(existingAlarm: existingAlarm),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
      listener: (context, state) {
        if (state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message!),
              backgroundColor: AppTheme.cardColorSecondary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            // Main Simple Alarm Screen
            Scaffold(
              backgroundColor: AppTheme.backgroundColor,
              appBar: AppBar(
                backgroundColor: AppTheme.backgroundColor,
                elevation: 0,
                title: const Row(
                  children: [
                    Text('⏰ ', style: TextStyle(fontSize: 26)),
                    Text(
                      'My Alarms',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                centerTitle: false,
                actions: [
                  // Test Ringing UI Button
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFF2C2C2E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        context.read<HomeBloc>().add(const HomeTestRinging());
                      },
                      icon: const Text('🧪', style: TextStyle(fontSize: 16)),
                      label: const Text(
                        'Test Ringing',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Active Alarms Status Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: state.activeCount > 0
                              ? [const Color(0xFF1E3A2B), const Color(0xFF14241B)]
                              : [const Color(0xFF2A2A2E), const Color(0xFF1C1C1E)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: state.activeCount > 0
                              ? const Color(0xFF34C759).withValues(alpha: 0.4)
                              : Colors.white12,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: state.activeCount > 0
                                  ? const Color(0xFF34C759).withValues(alpha: 0.2)
                                  : Colors.white10,
                            ),
                            child: Text(
                              state.activeCount > 0 ? '🟢' : '🔴',
                              style: const TextStyle(fontSize: 22),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.activeCount > 0
                                      ? '${state.activeCount} Alarm${state.activeCount > 1 ? 's' : ''} Activated'
                                      : 'No Alarms Activated',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: state.activeCount > 0
                                        ? const Color(0xFF34C759)
                                        : Colors.white60,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.statusMessage,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xDDFFFFFF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Alarms Header Title
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '📋 Alarm List',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Tap card to edit',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Alarms List
                    Expanded(
                      child: state.alarms.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('⏰', style: TextStyle(fontSize: 48)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No alarms created yet',
                                    style: TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Tap the ➕ button below to add your first alarm!',
                                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: state.alarms.length,
                              itemBuilder: (context, index) {
                                final alarm = state.alarms[index];
                                return AlarmCard(
                                  alarm: alarm,
                                  onToggle: (enabled) {
                                    context
                                        .read<HomeBloc>()
                                        .add(HomeToggleAlarm(alarm.id, isEnabled: enabled));
                                  },
                                  onTap: () => _openNewAlarmView(context, existingAlarm: alarm),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
              floatingActionButton: Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryOrange.withValues(alpha: 0.45),
                        blurRadius: 20,
                        spreadRadius: 4,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton.extended(
                    heroTag: 'add_alarm_btn',
                    backgroundColor: AppTheme.primaryOrange,
                    elevation: 4,
                    onPressed: () => _openNewAlarmView(context),
                    icon: const Text('➕', style: TextStyle(fontSize: 20)),
                    label: const Text(
                      'ADD ALARM',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Ringing UI Overlay when Alarm is Ringing
            if (state.isRinging)
              Positioned.fill(
                child: RingingView(alarmLabel: state.ringingLabel),
              ),
          ],
        );
      },
    );
  }
}

