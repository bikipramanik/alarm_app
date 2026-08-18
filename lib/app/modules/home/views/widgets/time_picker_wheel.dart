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
    const double itemExtent = 52.0;
    const double wheelHeight = 220.0;

    return Container(
      height: wheelHeight,
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Center Highlight Box
          Container(
            height: itemExtent,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: AppTheme.cardColorSecondary,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.primaryOrange.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
          ),
          // Wheels Row
          Row(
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
                            fontSize: isSelected ? 36 : 24,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: isSelected
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted.withValues(alpha: 0.4),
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
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryOrange,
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
                            fontSize: isSelected ? 36 : 24,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: isSelected
                                ? AppTheme.textPrimary
                                : AppTheme.textMuted.withValues(alpha: 0.4),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

