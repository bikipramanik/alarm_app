import 'package:flutter/material.dart';
import '../../../../data/models/alarm_model.dart';
import '../../../../theme/app_theme.dart';

class AlarmCard extends StatelessWidget {
  final AlarmModel alarm;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;

  const AlarmCard({
    super.key,
    required this.alarm,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: alarm.isEnabled ? const Color(0xFF1E222A) : AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: alarm.isEnabled
              ? const Color(0xFF34C759).withValues(alpha: 0.5)
              : Colors.white10,
          width: alarm.isEnabled ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Status Badge Pill & Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Status Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: alarm.isEnabled
                            ? const Color(0xFF1E4627)
                            : const Color(0xFF2C2C2E),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: alarm.isEnabled
                              ? const Color(0xFF34C759)
                              : Colors.white24,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            alarm.isEnabled ? '🟢 ACTIVATED' : '🔴 OFF',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: alarm.isEnabled
                                  ? const Color(0xFF34C759)
                                  : Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Toggle Switch
                    Switch(
                      value: alarm.isEnabled,
                      onChanged: onToggle,
                      activeThumbColor: const Color(0xFF34C759),
                      activeTrackColor: const Color(0xFF1E4627),
                      inactiveThumbColor: AppTheme.switchOffThumb,
                      inactiveTrackColor: AppTheme.switchOffTrack,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Middle Row: Time & Label
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      alarm.timeFormatted,
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: alarm.isEnabled ? Colors.white : Colors.white60,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (alarm.label.isNotEmpty)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.badgeBackground,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '📝 ${alarm.label}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xDDFFFFFF),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                // Bottom Row: Repeat Summary & Tap to Edit hint
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '📅 ${alarm.repeatSummary}',
                      style: TextStyle(
                        fontSize: 14,
                        color: alarm.isEnabled
                            ? AppTheme.primaryOrange
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Row(
                      children: [
                        Text(
                          'Tap to edit ✏️',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

