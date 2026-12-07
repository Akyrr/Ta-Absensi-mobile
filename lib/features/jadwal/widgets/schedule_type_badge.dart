import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../models/schedule_model.dart';

/// Warna & ikon pembeda jenis jadwal — dipakai konsisten di kartu, timeline, dan detail.
class ScheduleTypeStyle {
  ScheduleTypeStyle._();

  // Pelajaran: kombinasi brand Primary/Secondary dengan latar lembut kebiruan.
  static const Color lessonForeground = AppColors.brandSecondary;
  static const Color lessonBadgeBg = AppColors.statusBackgroundInfo;
  static const Color lessonDot = AppColors.brandPrimary;

  // Kegiatan Sekolah: aksen hangat (berbeda dari Pelajaran).
  static const Color activityForeground = AppColors.statusWarning;
  static const Color activityBadgeBg = AppColors.backgroundWhite;
  static const Color activityCardBg = AppColors.statusBackgroundWarning;
  static const Color activityCardBorder = Color(0xFFE6D5BF);
  static const Color activityDot = AppColors.statusWarning;

  static IconData icon(ScheduleType type) => type == ScheduleType.activity
      ? Icons.outlined_flag_rounded
      : Icons.menu_book_outlined;

  static Color foreground(ScheduleType type) =>
      type == ScheduleType.activity ? activityForeground : lessonForeground;

  static Color dot(ScheduleType type) =>
      type == ScheduleType.activity ? activityDot : lessonDot;

  static String label(ScheduleType type, {bool compact = false}) {
    if (type == ScheduleType.activity) {
      return compact ? 'Kegiatan' : 'Kegiatan Sekolah';
    }
    return 'Pelajaran';
  }
}

/// Badge pembeda "Pelajaran" dan "Kegiatan (Sekolah)".
/// `compact: true` dipakai di kartu (sesuai mockup), `false` di halaman detail.
class ScheduleTypeBadge extends StatelessWidget {
  final ScheduleType type;
  final bool compact;

  const ScheduleTypeBadge({
    super.key,
    required this.type,
    this.compact = true,
  });

  @override
  Widget build(BuildContext context) {
    final isActivity = type == ScheduleType.activity;
    final fg = ScheduleTypeStyle.foreground(type);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: isActivity
            ? ScheduleTypeStyle.activityBadgeBg
            : ScheduleTypeStyle.lessonBadgeBg,
        borderRadius: BorderRadius.circular(8),
        border: isActivity
            ? Border.all(color: ScheduleTypeStyle.activityCardBorder)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ScheduleTypeStyle.icon(type), size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            ScheduleTypeStyle.label(type, compact: compact),
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              color: isActivity ? fg : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
