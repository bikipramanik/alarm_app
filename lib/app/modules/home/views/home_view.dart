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
              content: Text(
                state.message!,
                style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
              ),
              backgroundColor: AppTheme.cardColorSecondary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            // Main Alarm Screen
            Scaffold(
              backgroundColor: AppTheme.backgroundColor,
              appBar: AppBar(
                backgroundColor: AppTheme.backgroundColor,
                elevation: 0,
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrangeGlow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.alarm_rounded,
                        color: AppTheme.primaryOrange,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Alarms',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                actions: [
                  // Test Ringing Action Button
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textPrimary,
                        backgroundColor: AppTheme.cardColor,
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      onPressed: () {
                        context.read<HomeBloc>().add(const HomeTestRinging());
                      },
                      icon: const Icon(Icons.science_outlined, size: 16, color: AppTheme.primaryOrange),
                      label: const Text(
                        'Test Ringing',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // Active Alarms Banner Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: state.activeCount > 0
                              ? [const Color(0xFF10261E), const Color(0xFF0E1A16)]
                              : [AppTheme.cardColor, const Color(0xFF10131B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: state.activeCount > 0
                              ? AppTheme.activeGreen.withValues(alpha: 0.4)
                              : Colors.white.withValues(alpha: 0.08),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: state.activeCount > 0
                                  ? AppTheme.activeGreenGlow
                                  : AppTheme.cardColorSecondary,
                            ),
                            child: Icon(
                              state.activeCount > 0 ? Icons.access_time_filled_rounded : Icons.access_time_rounded,
                              color: state.activeCount > 0 ? AppTheme.activeGreen : AppTheme.textMuted,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.activeCount > 0
                                      ? '${state.activeCount} Alarm${state.activeCount > 1 ? 's' : ''} Active'
                                      : 'All Alarms Off',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: state.activeCount > 0
                                        ? AppTheme.activeGreen
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.statusMessage,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Alarms List Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'YOUR ALARMS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        Text(
                          '${state.alarms.length} Total',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w500,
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
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cardColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                                    ),
                                    child: const Icon(
                                      Icons.alarm_off_rounded,
                                      size: 48,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'No alarms created yet',
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Tap the button below to add your first alarm.',
                                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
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
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryOrange.withValues(alpha: 0.35),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton.extended(
                    heroTag: 'add_alarm_btn',
                    backgroundColor: AppTheme.primaryOrange,
                    elevation: 4,
                    onPressed: () => _openNewAlarmView(context),
                    icon: const Icon(Icons.add_rounded, size: 22, color: Colors.white),
                    label: const Text(
                      'Add Alarm',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.3,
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
