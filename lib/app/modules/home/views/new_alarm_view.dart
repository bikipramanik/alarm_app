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
  late String _dateText;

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
      _dateText = 'Tomorrow';
    } else {
      final now = DateTime.now();
      _selectedHour = now.hour;
      _selectedMinute = now.minute;
      _label = '';
      _repeatDays = ['Once'];
      _ringtone = 'Default ringtone';
      _deleteAfterDismiss = false;
      _snoozeConfig = '5 times, 5-min interval';
      _dateText = 'Tomorrow';
    }
  }

  void _saveAlarm() {
    final newAlarm = AlarmModel(
      id: widget.existingAlarm?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      hour: _selectedHour,
      minute: _selectedMinute,
      label: _label.isEmpty ? 'Example' : _label,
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

  void _showRepeatDialog() {
    final daysOfWeek = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.cardColor,
              title: const Text('Repeat', style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: const Text('Once', style: TextStyle(color: Colors.white)),
                      trailing: _repeatDays.contains('Once')
                          ? const Icon(Icons.check, color: AppTheme.primaryOrange)
                          : null,
                      onTap: () {
                        setState(() => _repeatDays = ['Once']);
                        setDialogState(() {});
                        Navigator.pop(ctx);
                      },
                    ),
                    const Divider(color: AppTheme.dividerColor),
                    ...daysOfWeek.map((day) {
                      final isSelected = _repeatDays.contains(day) && !_repeatDays.contains('Once');
                      return CheckboxListTile(
                        title: Text(day, style: const TextStyle(color: Colors.white)),
                        value: isSelected,
                        activeColor: AppTheme.primaryOrange,
                        onChanged: (checked) {
                          setDialogState(() {
                            setState(() {
                              _repeatDays.remove('Once');
                              if (checked == true) {
                                if (!_repeatDays.contains(day)) _repeatDays.add(day);
                              } else {
                                _repeatDays.remove(day);
                              }
                              if (_repeatDays.isEmpty) {
                                _repeatDays = ['Once'];
                              }
                            });
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Done', style: TextStyle(color: AppTheme.primaryOrange)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showLabelDialog() {
    final controller = TextEditingController(text: _label);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Alarm Label', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter label name',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppTheme.dividerColor),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppTheme.primaryOrange),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _label = controller.text.trim();
              });
              Navigator.pop(ctx);
            },
            child: const Text('OK', style: TextStyle(color: AppTheme.primaryOrange)),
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
      return 'Sun Sat';
    }
    return _repeatDays.join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: Text(
          widget.existingAlarm != null ? '✏️ Edit Alarm' : '➕ Set New Alarm',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: _saveAlarm,
              icon: const Text('💾', style: TextStyle(fontSize: 16)),
              label: const Text('SAVE', style: TextStyle(color: AppTheme.primaryOrange, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header label
            const Center(
              child: Text(
                '⏰ Select Time',
                style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 12),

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

            // Settings Group 1: Repeat & Date
            _buildCardGroup([
              _buildSettingRow(
                title: '📅 Repeat Days',
                value: _repeatSummaryText,
                onTap: _showRepeatDialog,
              ),
              const Divider(color: AppTheme.dividerColor, height: 1),
              _buildSettingRow(
                title: '📆 Target Date',
                value: _dateText,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppTheme.primaryOrange,
                            surface: AppTheme.cardColor,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null) {
                    setState(() {
                      _dateText = '${picked.day}/${picked.month}/${picked.year}';
                    });
                  }
                },
              ),
            ]),

            const SizedBox(height: 16),

            // Settings Group 2: Label & Sound
            _buildCardGroup([
              _buildSettingRow(
                title: '📝 Alarm Label',
                value: _label.isNotEmpty ? _label : 'Tap to add name',
                onTap: _showLabelDialog,
              ),
              const Divider(color: AppTheme.dividerColor, height: 1),
              _buildSettingRow(
                title: '🔔 Ringtone & Sound',
                value: _ringtone,
                onTap: () {},
              ),
              const Divider(color: AppTheme.dividerColor, height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            '🗑️ Auto-delete after dismiss',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Automatically removes this alarm when dismissed while ringing.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: _deleteAfterDismiss,
                      onChanged: (val) {
                        setState(() {
                          _deleteAfterDismiss = val;
                        });
                      },
                      activeThumbColor: const Color(0xFF34C759),
                      activeTrackColor: const Color(0xFF1E4627),
                      inactiveThumbColor: AppTheme.switchOffThumb,
                      inactiveTrackColor: AppTheme.switchOffTrack,
                    ),
                  ],
                ),
              ),
            ]),

            const SizedBox(height: 24),

            // Save Alarm Big Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _saveAlarm,
                icon: const Text('💾', style: TextStyle(fontSize: 22)),
                label: const Text(
                  'SAVE ALARM',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),
            ),

            if (widget.existingAlarm != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A1515),
                    foregroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    context.read<HomeBloc>().add(HomeDeleteAlarm(widget.existingAlarm!.id));
                    Navigator.of(context).pop();
                  },
                  icon: const Text('🗑️', style: TextStyle(fontSize: 20)),
                  label: const Text('DELETE ALARM', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSettingRow({
    required String title,
    String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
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
              Icons.chevron_right,
              color: AppTheme.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

