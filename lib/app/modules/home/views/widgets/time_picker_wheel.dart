import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';

class TimePickerWheel extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final Function(int hour, int minute) onTimeChanged;

  const TimePickerWheel({
    super.key,
    required this.initialHour,
    required this.initialMinute,
    required this.onTimeChanged,
  });

  @override
  State<TimePickerWheel> createState() => _TimePickerWheelState();
}

class _TimePickerWheelState extends State<TimePickerWheel> {
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late int _selectedHour;
  late int _selectedMinute;

  @override
  void initState() {
    super.initState();
    _selectedHour = widget.initialHour;
    _selectedMinute = widget.initialMinute;
    _hourController = FixedExtentScrollController(initialItem: _selectedHour);
    _minuteController = FixedExtentScrollController(initialItem: _selectedMinute);
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _notifyChange() {
    widget.onTimeChanged(_selectedHour, _selectedMinute);
  }

  @override
  Widget build(BuildContext context) {
    const double itemExtent = 48.0;
    const double wheelHeight = 220.0;

    return Container(
      height: wheelHeight,
      color: Colors.black,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Hours Wheel
          SizedBox(
            width: 90,
            child: ListWheelScrollView.useDelegate(
              controller: _hourController,
              itemExtent: itemExtent,
              perspective: 0.003,
              diameterRatio: 1.5,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (index) {
                setState(() {
                  _selectedHour = index % 24;
                });
                _notifyChange();
              },
              childDelegate: ListWheelChildLoopingListDelegate(
                children: List.generate(24, (index) {
                  final isSelected = index == _selectedHour;
                  return Center(
                    child: Text(
                      index.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: isSelected ? 34 : 26,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textMuted.withValues(alpha: 0.5),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          // Colon Separator
          const SizedBox(
            width: 30,
            child: Center(
              child: Text(
                ':',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          // Minutes Wheel
          SizedBox(
            width: 90,
            child: ListWheelScrollView.useDelegate(
              controller: _minuteController,
              itemExtent: itemExtent,
              perspective: 0.003,
              diameterRatio: 1.5,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (index) {
                setState(() {
                  _selectedMinute = index % 60;
                });
                _notifyChange();
              },
              childDelegate: ListWheelChildLoopingListDelegate(
                children: List.generate(60, (index) {
                  final isSelected = index == _selectedMinute;
                  return Center(
                    child: Text(
                      index.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: isSelected ? 34 : 26,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? AppTheme.textPrimary
                            : AppTheme.textMuted.withValues(alpha: 0.5),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
