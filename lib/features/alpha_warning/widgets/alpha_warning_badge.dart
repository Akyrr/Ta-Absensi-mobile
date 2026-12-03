import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

/// F5.10 — Badge peringatan kecil di samping nama siswa pada halaman Wali Kelas
/// ketika akumulasi hari Alpha (>75% jam pelajaran Alpha murni) mencapai 3, 5, atau 9 hari.
class AlphaWarningBadge extends StatelessWidget {
  final StudentAlphaWarningSummary summary;

  const AlphaWarningBadge({
    super.key,
    required this.summary,
  });

  (Color, Color) _progressiveColors() {
    if (summary.totalAlphaDays >= 9) {
      return (AppColors.statusAlpha, AppColors.statusAlphaBg);
    }
    if (summary.totalAlphaDays >= 5) {
      return (const Color(0xFF9C5D38), const Color(0xFFF5E9E0));
    }
    return (AppColors.statusIzin, AppColors.statusIzinBg);
  }

  void _showDetailDialog(BuildContext context) {
    final (fg, bg) = _progressiveColors();
    final threshold = summary.highestThresholdReached;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.warning_amber_rounded, color: fg, size: 20),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Peringatan Akumulasi Alpha',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              summary.studentName,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'NISN ${summary.studentNisn} • Tahun Ajaran ${summary.academicYearName}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: fg.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Akumulasi: ${summary.totalAlphaDays} Hari Alpha',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    threshold != null
                        ? 'Ambang peringatan tertinggi tercapai: $threshold Hari Alpha.'
                        : 'Belum mencapai ambang peringatan (3 hari).',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Aturan Perhitungan (F5.10):',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '• 1 hari Alpha dihitung apabila >75% total jam pelajaran pada tanggal tersebut berstatus Alpha murni (Izin, Sakit, dan Dispensasi tidak dihitung Alpha).\n'
              '• Peringatan dicatat satu kali setiap pencapaian ambang 3, 5, dan 9 hari pada tahun ajaran aktif.',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            if (summary.triggeredLogs.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Riwayat Ambang Tercatat:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              ...summary.triggeredLogs.map(
                (log) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.bolt_rounded, size: 14, color: fg),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Ambang ${log.threshold} Hari • ${AttendanceDateUtils.formatShortDate(log.triggeredAt)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!summary.hasWarning) return const SizedBox.shrink();

    final (fg, bg) = _progressiveColors();
    return InkWell(
      key: Key('alpha_warning_badge_${summary.studentId}'),
      onTap: () => _showDetailDialog(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: fg.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning_amber_rounded, size: 12.5, color: fg),
            const SizedBox(width: 3),
            Text(
              '${summary.totalAlphaDays}A',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
