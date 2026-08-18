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
    final isEnabled = alarm.isEnabled;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isEnabled ? AppTheme.cardColorSecondary : AppTheme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEnabled
              ? AppTheme.activeGreen.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.06),
          width: 1.2,
        ),
        boxShadow: isEnabled
            ? [
                BoxShadow(
                  color: AppTheme.activeGreen.withValues(alpha: 0.08),
                  blurRadius: 16,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                )
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Active Status Badge & Switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Status Badge Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isEnabled
                            ? AppTheme.activeGreenGlow
                            : AppTheme.badgeBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isEnabled
                              ? AppTheme.activeGreen.withValues(alpha: 0.4)
                              : Colors.white.withValues(alpha: 0.08),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 7,
                            color: isEnabled
                                ? AppTheme.activeGreen
                                : AppTheme.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isEnabled ? 'ENABLED' : 'DISABLED',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: isEnabled
                                  ? AppTheme.activeGreen
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Toggle Switch
                    Switch(
                      value: isEnabled,
                      onChanged: onToggle,
                      activeThumbColor: AppTheme.activeGreen,
                      activeTrackColor: AppTheme.activeGreenGlow,
                      inactiveThumbColor: AppTheme.switchOffThumb,
                      inactiveTrackColor: AppTheme.switchOffTrack,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Middle Row: Big Digital Time & Label
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      alarm.timeFormatted,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: isEnabled ? AppTheme.textPrimary : AppTheme.textMuted,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (alarm.label.isNotEmpty)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.badgeBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.label_outline_rounded,
                                size: 14,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  alarm.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                // Bottom Row: Repeat Schedule & Chevron
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.repeat_rounded,
                          size: 15,
                          color: isEnabled
                              ? AppTheme.primaryOrange
                              : AppTheme.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          alarm.repeatSummary,
                          style: TextStyle(
                            fontSize: 13,
                            color: isEnabled
                                ? AppTheme.textPrimary
                                : AppTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Row(
                      children: [
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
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


