import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/alarm_model.dart';
import '../../../theme/app_theme.dart';
import '../bloc/home_bloc.dart';
import 'widgets/time_picker_wheel.dart';

class NewAlarmView extends StatefulWidget {
  final AlarmModel? existingAlarm;

  const NewAlarmView({super.key, this.existingAlarm});

  @override
  State<NewAlarmView> createState() => _NewAlarmViewState();
}

class _NewAlarmViewState extends State<NewAlarmView> {
  late int _selectedHour;
  late int _selectedMinute;
  late String _label;
  late List<String> _repeatDays;
  late String _ringtone;
  late bool _deleteAfterDismiss;
  late String _snoozeConfig;

  static const List<String> _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    final alarm = widget.existingAlarm;
    if (alarm != null) {
      _selectedHour = alarm.hour;
      _selectedMinute = alarm.minute;
      _label = alarm.label;
      _repeatDays = List.from(alarm.repeatDays);
      _ringtone = alarm.ringtone;
      _deleteAfterDismiss = alarm.deleteAfterDismiss;
      _snoozeConfig = alarm.snoozeConfig;
    } else {
      final now = DateTime.now();
      _selectedHour = now.hour;
      _selectedMinute = now.minute;
      _label = '';
      _repeatDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
      _ringtone = 'Default ringtone';
      _deleteAfterDismiss = false;
      _snoozeConfig = '5 times, 5-min interval';
    }
  }

  void _saveAlarm() {
    final newAlarm = AlarmModel(
      id: widget.existingAlarm?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      hour: _selectedHour,
      minute: _selectedMinute,
      label: _label.isEmpty ? 'Alarm' : _label,
      repeatDays: _repeatDays,
      isEnabled: true,
      ringtone: _ringtone,
      deleteAfterDismiss: _deleteAfterDismiss,
      snoozeConfig: _snoozeConfig,
    );

    if (widget.existingAlarm != null) {
      context.read<HomeBloc>().add(HomeUpdateAlarm(newAlarm));
    } else {
      context.read<HomeBloc>().add(HomeAddAlarm(newAlarm));
    }
    Navigator.of(context).pop();
  }

  void _toggleDay(String day) {
    setState(() {
      _repeatDays.remove('Once');
      if (_repeatDays.contains(day)) {
        _repeatDays.remove(day);
      } else {
        _repeatDays.add(day);
      }
      if (_repeatDays.isEmpty) {
        _repeatDays = ['Once'];
      }
    });
  }

  void _showLabelDialog() {
    final controller = TextEditingController(text: _label);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColorSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Alarm Label',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: 'e.g. Work Meeting, Morning Gym',
            hintStyle: const TextStyle(color: AppTheme.textMuted),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            filled: true,
            fillColor: AppTheme.cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryOrange),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOrange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              setState(() {
                _label = controller.text.trim();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String get _repeatSummaryText {
    if (_repeatDays.contains('Once')) return 'Once';
    if (_repeatDays.length == 7) return 'Every day';
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final weekends = ['Sat', 'Sun'];
    if (_repeatDays.length == 5 && weekdays.every((d) => _repeatDays.contains(d))) {
      return 'Mon to Fri';
    }
    if (_repeatDays.length == 2 && weekends.every((d) => _repeatDays.contains(d))) {
      return 'Weekends';
    }
    return _repeatDays.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppTheme.textPrimary, size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          widget.existingAlarm != null ? 'Edit Alarm' : 'Set Alarm',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton(
              onPressed: _saveAlarm,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: AppTheme.primaryOrange,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'TIME SCHEDULE',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            // Time Picker Wheel
            TimePickerWheel(
              initialHour: _selectedHour,
              initialMinute: _selectedMinute,
              onTimeChanged: (h, m) {
                _selectedHour = h;
                _selectedMinute = m;
              },
            ),

            const SizedBox(height: 24),

            // Section Header
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'REPEAT SCHEDULE',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            // Inline Day Selectors Container
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Repeat Days',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        _repeatSummaryText,
                        style: const TextStyle(
                          color: AppTheme.primaryOrange,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _weekDays.map((day) {
                      final isSelected = _repeatDays.contains(day) && !_repeatDays.contains('Once');
                      return InkWell(
                        onTap: () => _toggleDay(day),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primaryOrange : AppTheme.cardColorSecondary,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryOrange
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              day.substring(0, 1),
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppTheme.textSecondary,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section Header
            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'PREFERENCES',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),

            // Grouped Settings Card
            _buildCardGroup([
              _buildSettingRow(
                icon: Icons.label_outline_rounded,
                title: 'Label',
                value: _label.isNotEmpty ? _label : 'None',
                onTap: _showLabelDialog,
              ),
              const Divider(color: AppTheme.dividerColor, height: 1),
              _buildSettingRow(
                icon: Icons.notifications_none_rounded,
                title: 'Ringtone',
                value: _ringtone,
                onTap: () {},
              ),
              const Divider(color: AppTheme.dividerColor, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.cardColorSecondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.auto_delete_outlined,
                        color: AppTheme.textSecondary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Auto-delete after dismiss',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Removes alarm automatically after ringing',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: _deleteAfterDismiss,
                      onChanged: (val) {
                        setState(() {
                          _deleteAfterDismiss = val;
                        });
                      },
                      activeThumbColor: AppTheme.activeGreen,
                      activeTrackColor: AppTheme.activeGreenGlow,
                      inactiveThumbColor: AppTheme.switchOffThumb,
                      inactiveTrackColor: AppTheme.switchOffTrack,
                    ),
                  ],
                ),
              ),
            ]),

            const SizedBox(height: 28),

            // Save Alarm Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _saveAlarm,
                child: const Text(
                  'Save Alarm',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),

            if (widget.existingAlarm != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  onPressed: () {
                    context.read<HomeBloc>().add(HomeDeleteAlarm(widget.existingAlarm!.id));
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: const Text(
                    'Delete Alarm',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCardGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSettingRow({
    required IconData icon,
    required String title,
    String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.cardColorSecondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: AppTheme.textSecondary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (value != null && value.isNotEmpty) ...[
              Text(
                value,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
