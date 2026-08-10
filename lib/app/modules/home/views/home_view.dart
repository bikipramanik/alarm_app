import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/alarm_model.dart';
import '../../../theme/app_theme.dart';
import '../bloc/home_bloc.dart';
import 'new_alarm_view.dart';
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
        final currentTab = state.selectedTabIndex;

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppBar(
            backgroundColor: AppTheme.backgroundColor,
            elevation: 0,
            title: const Text(
              'Alarm',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert, color: Colors.white, size: 26),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: IndexedStack(
            index: currentTab,
            children: [
              _buildAlarmTab(context, state),
              _buildDummyTab('World Clock', Icons.public),
              _buildDummyTab('Stopwatch', Icons.timer_outlined),
              _buildDummyTab('Timer', Icons.hourglass_empty),
            ],
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: currentTab == 0
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryOrange.withValues(alpha: 0.45),
                          blurRadius: 24,
                          spreadRadius: 6,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      heroTag: 'add_alarm_btn',
                      backgroundColor: AppTheme.primaryOrange,
                      elevation: 4,
                      onPressed: () => _openNewAlarmView(context),
                      child: const Icon(
                        Icons.add,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              : null,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: currentTab,
            onTap: (index) {
              context.read<HomeBloc>().add(HomeTabChanged(index));
            },
            backgroundColor: AppTheme.backgroundColor,
            selectedItemColor: AppTheme.primaryOrange,
            unselectedItemColor: AppTheme.textSecondary,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.alarm_on_rounded, size: 26),
                ),
                label: 'Alarm',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.public, size: 26),
                ),
                label: 'World Clock',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.timer_outlined, size: 26),
                ),
                label: 'Stopwatch',
              ),
              BottomNavigationBarItem(
                icon: Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.hourglass_empty_rounded, size: 26),
                ),
                label: 'Timer',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlarmTab(BuildContext context, HomeState state) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Center(
          child: Text(
            state.statusMessage,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: state.alarms.isEmpty
              ? const Center(
                  child: Text(
                    'No alarms set',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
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
    );
  }

  Widget _buildDummyTab(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
