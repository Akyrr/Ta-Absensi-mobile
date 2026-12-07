import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

class LeaveCutoffBanner extends StatelessWidget {
  final Duration remainingToCutoff;
  final bool isExpired;

  const LeaveCutoffBanner({
    super.key,
    required this.remainingToCutoff,
    required this.isExpired,
  });

  /// Prinsip 4 Desain Epic 5: berubah warna progresif (hijau -> kuning -> merah)
  /// saat mendekati pukul 09.00.
  (Color, Color) _progressiveColors() {
    if (isExpired || remainingToCutoff.inMinutes < 15) {
      return (AppColors.statusAlpha, AppColors.statusAlphaBg);
    }
    if (remainingToCutoff.inMinutes <= 60) {
      return (AppColors.statusIzin, AppColors.statusIzinBg);
    }
    return (AppColors.statusHadir, AppColors.statusHadirBg);
  }

  @override
  Widget build(BuildContext context) {
    final (fgColor, bgColor) = _progressiveColors();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: fgColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isExpired ? Icons.timer_off_outlined : Icons.timer_outlined,
              color: fgColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isExpired
                      ? 'Batas Waktu Pengajuan Berakhir'
                      : 'Sisa waktu pengajuan hari ini: ${AttendanceDateUtils.formatCountdown(remainingToCutoff)}',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: fgColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isExpired
                      ? 'Pengajuan untuk hari ini sudah ditutup (batas pukul 09.00)'
                      : 'Batas pengajuan pukul 09.00 WIB (divalidasi menggunakan waktu server).',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isExpired ? FontWeight.w600 : FontWeight.w500,
                    color: fgColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
