import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

class AttendanceCalendarCard extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Map<DateTime, DailyAttendanceSummary> monthlyRecords;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;

  const AttendanceCalendarCard({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.monthlyRecords,
    required this.onMonthChanged,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmptyCells = firstDayOfMonth.weekday - 1; // Mon = 1 -> 0
    final totalCells = leadingEmptyCells + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final today = AttendanceDateUtils.dateOnly(DateTime.now());

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MonthNavButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Bulan sebelumnya',
                onTap: () => onMonthChanged(
                  DateTime(focusedMonth.year, focusedMonth.month - 1, 1),
                ),
              ),
              Expanded(
                child: Text(
                  AttendanceDateUtils.formatMonthYear(focusedMonth),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _MonthNavButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Bulan berikutnya',
                onTap: () => onMonthChanged(
                  DateTime(focusedMonth.year, focusedMonth.month + 1, 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: AttendanceDateUtils.shortDayHeaders.map((day) {
              final isWeekend = day == 'Sab' || day == 'Min';
              return Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: isWeekend
                        ? AppColors.textTertiary
                        : AppColors.textSecondary,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rowCount * 7,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 4,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - leadingEmptyCells + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }

              final cellDate = DateTime(
                focusedMonth.year,
                focusedMonth.month,
                dayNumber,
              );
              final summary = monthlyRecords[cellDate];
              final isSelected =
                  cellDate == AttendanceDateUtils.dateOnly(selectedDate);
              final isToday = cellDate == today;
              final statuses = summary?.uniqueStatuses ?? const [];

              return InkWell(
                onTap: () => onDateSelected(cellDate),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.brandPrimary
                        : (isToday
                            ? AppColors.backgroundSecondary
                            : Colors.transparent),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.brandPrimary
                          : (isToday
                              ? AppColors.borderSecondary
                              : Colors.transparent),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.textWhite
                              : (cellDate.weekday >= 6
                                  ? AppColors.textTertiary
                                  : AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (statuses.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: statuses.take(3).map((status) {
                            final style = AppStatusStyle.forAttendanceCode(
                              status.statusKey,
                            );
                            return Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.textWhite
                                    : style.foreground,
                                shape: BoxShape.circle,
                              ),
                            );
                          }).toList(),
                        )
                      else
                        const SizedBox(height: 6),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _LegendDot(
                label: 'Hadir',
                color: AppColors.statusHadir,
              ),
              _LegendDot(
                label: 'Izin',
                color: AppColors.statusIzin,
              ),
              _LegendDot(
                label: 'Sakit',
                color: AppColors.statusSakit,
              ),
              _LegendDot(
                label: 'Alpha',
                color: AppColors.statusAlpha,
              ),
              _LegendDot(
                label: 'Dispensasi',
                color: AppColors.statusDispensasi,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _MonthNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSecondary,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 22, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
