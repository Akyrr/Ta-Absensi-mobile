import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

class DailyAttendanceTimeline extends StatelessWidget {
  final DateTime selectedDate;
  final DailyAttendanceSummary? summary;

  const DailyAttendanceTimeline({
    super.key,
    required this.selectedDate,
    required this.summary,
  });

  String _buildReadableSummaryText(DailyAttendanceSummary s) {
    final total = s.records.length;
    final parts = <String>[];
    if (s.hadirCount > 0) {
      parts.add('${s.hadirCount} dari $total jam pelajaran Hadir');
    }
    if (s.izinCount > 0) {
      parts.add('${s.izinCount} Izin');
    }
    if (s.sakitCount > 0) {
      parts.add('${s.sakitCount} Sakit');
    }
    if (s.alphaCount > 0) {
      parts.add('${s.alphaCount} Alpha');
    }
    if (s.dispensasiCount > 0) {
      parts.add('${s.dispensasiCount} Dispensasi');
    }
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final records = summary?.records ?? const <LessonAttendanceRecord>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Detail Kehadiran Harian',
          subtitle: summary != null && records.isNotEmpty
              ? '${AttendanceDateUtils.formatFullDate(selectedDate)} • ${_buildReadableSummaryText(summary!)}'
              : AttendanceDateUtils.formatFullDate(selectedDate),
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          const AppEmptyView(
            icon: Icons.event_busy_outlined,
            title: 'Belum ada data absensi pada rentang tanggal ini',
            subtitle:
                'Tidak terdapat jadwal pelajaran atau catatan absensi pada tanggal yang dipilih.',
          )
        else ...[
          _DailySummaryStrip(summary: summary!),
          const SizedBox(height: 14),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              final isLast = index == records.length - 1;
              return _TimelineLessonTile(record: record, isLast: isLast);
            },
          ),
        ],
      ],
    );
  }
}

class _DailySummaryStrip extends StatelessWidget {
  final DailyAttendanceSummary summary;

  const _DailySummaryStrip({required this.summary});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Hadir',
        summary.hadirCount,
        AppColors.statusHadir,
        AppColors.statusHadirBg,
      ),
      ('Izin', summary.izinCount, AppColors.statusIzin, AppColors.statusIzinBg),
      (
        'Sakit',
        summary.sakitCount,
        AppColors.statusSakit,
        AppColors.statusSakitBg,
      ),
      (
        'Alpha',
        summary.alphaCount,
        AppColors.statusAlpha,
        AppColors.statusAlphaBg,
      ),
      (
        'Dispensasi',
        summary.dispensasiCount,
        AppColors.statusDispensasi,
        AppColors.statusDispensasiBg,
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: items.map((item) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              decoration: BoxDecoration(
                color: item.$4,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    '${item.$2}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: item.$3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.$1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: item.$3,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TimelineLessonTile extends StatelessWidget {
  final LessonAttendanceRecord record;
  final bool isLast;

  const _TimelineLessonTile({required this.record, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final style = AppStatusStyle.forAttendanceCode(record.status.statusKey);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: style.background,
                    border: Border.all(color: style.foreground, width: 2.2),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.borderPrimary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppCard(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${record.periodLabel} • ${record.timeRange}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textTertiary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              record.subjectName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppStatusBadge(
                        label: record.status.label,
                        statusKey: record.status.statusKey,
                        compact: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          record.teacherName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.meeting_room_outlined,
                        size: 14,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        record.roomName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
