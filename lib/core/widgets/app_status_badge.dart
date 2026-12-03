import 'package:flutter/material.dart';

import '../constants/app_color.dart';

class AppStatusStyle {
  final Color foreground;
  final Color background;
  final IconData icon;

  const AppStatusStyle({
    required this.foreground,
    required this.background,
    required this.icon,
  });

  factory AppStatusStyle.forAttendanceCode(String code) {
    switch (code.toLowerCase()) {
      case 'hadir':
      case 'h':
        return const AppStatusStyle(
          foreground: AppColors.statusHadir,
          background: AppColors.statusHadirBg,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'izin':
      case 'i':
      case 'izin_tidak_masuk':
      case 'draft':
        return const AppStatusStyle(
          foreground: AppColors.statusIzin,
          background: AppColors.statusIzinBg,
          icon: Icons.event_note_rounded,
        );
      case 'alpha':
      case 'alpa':
      case 'a':
      case 'ditolak':
        return const AppStatusStyle(
          foreground: AppColors.statusAlpha,
          background: AppColors.statusAlphaBg,
          icon: Icons.cancel_outlined,
        );
      case 'sakit':
      case 's':
      case 'izin_sakit':
        return const AppStatusStyle(
          foreground: AppColors.statusSakit,
          background: AppColors.statusSakitBg,
          icon: Icons.medical_services_outlined,
        );
      case 'dispensasi':
      case 'd':
        return const AppStatusStyle(
          foreground: AppColors.statusDispensasi,
          background: AppColors.statusDispensasiBg,
          icon: Icons.verified_outlined,
        );
      case 'disetujui':
        return const AppStatusStyle(
          foreground: AppColors.statusHadir,
          background: AppColors.statusHadirBg,
          icon: Icons.task_alt_rounded,
        );
      default:
        return const AppStatusStyle(
          foreground: AppColors.brandSecondary,
          background: AppColors.backgroundSecondary,
          icon: Icons.info_outline_rounded,
        );
    }
  }
}

class AppStatusBadge extends StatelessWidget {
  final String label;
  final String statusKey;
  final IconData? icon;
  final bool compact;

  const AppStatusBadge({
    super.key,
    required this.label,
    required this.statusKey,
    this.icon,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppStatusStyle.forAttendanceCode(statusKey);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: style.foreground.withValues(alpha: 0.22),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? style.icon,
            size: compact ? 12 : 14,
            color: style.foreground,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
