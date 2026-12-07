import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../models/schedule_model.dart';
import 'schedule_type_badge.dart';

/// Informasi tambahan pada kartu sesuai role.
/// - [teacher]: Wali Kelas, Siswa, Siswa Inti (nama guru pengampu).
/// - [className]: Guru (nama kelas yang diajar).
enum ScheduleInfoMode { teacher, className }

/// Kartu jadwal reusable berbentuk baris timeline (sesuai mockup Desain Epic 4):
/// kolom jam (mulai tebal + selesai), garis & titik timeline, lalu kartu berisi
/// judul (mapel / activity_name), info guru/kelas, dan badge jenis jadwal.
class ScheduleCard extends StatelessWidget {
  final ScheduleItem schedule;
  final ScheduleInfoMode infoMode;
  final VoidCallback? onTap;
  final bool isFirst;
  final bool isLast;

  const ScheduleCard({
    super.key,
    required this.schedule,
    required this.infoMode,
    this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isActivity = schedule.isActivity;
    final infoText = infoMode == ScheduleInfoMode.className
        ? schedule.className
        : schedule.teacherName;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kolom jam
          SizedBox(
            width: 44,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule.startTime,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    schedule.endTime,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Garis & titik timeline
          SizedBox(
            width: 18,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: isFirst ? 18 : 0,
                  bottom: isLast ? null : 0,
                  height: isLast ? 18 : null,
                  child: Container(width: 1.4, color: AppColors.borderPrimary),
                ),
                Positioned(
                  top: 15,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: ScheduleTypeStyle.dot(schedule.type),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Kartu
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: isActivity
                    ? ScheduleTypeStyle.activityCardBg
                    : AppColors.backgroundWhite,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  key: Key('schedule_card_${schedule.id}'),
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isActivity
                            ? ScheduleTypeStyle.activityCardBorder
                            : AppColors.borderPrimary,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          schedule.displayTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              infoMode == ScheduleInfoMode.className
                                  ? Icons.groups_2_outlined
                                  : Icons.person_outline_rounded,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                infoText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ScheduleTypeBadge(type: schedule.type),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul section per tanggal pada mode rentang tanggal, mis. "SENIN, 16 NOVEMBER 2026".
class ScheduleDaySectionHeader extends StatelessWidget {
  final String label;
  final int count;

  const ScheduleDaySectionHeader({
    super.key,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            '$count jadwal',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
