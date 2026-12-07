import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';

/// Error state jadwal (sesuai mockup desain_error_jadwal_siswa):
/// lingkaran merah lembut dengan ikon peringatan + tombol gelap "Coba Lagi".
class ScheduleErrorState extends StatelessWidget {
  static const String defaultMessage = 'Gagal memuat data. Coba lagi.';

  final String message;
  final VoidCallback onRetry;

  const ScheduleErrorState({
    super.key,
    this.message = defaultMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 124,
              height: 124,
              decoration: BoxDecoration(
                color: AppColors.statusAlphaBg.withValues(alpha: 0.7),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.statusAlpha.withValues(alpha: 0.25),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 74,
                height: 74,
                decoration: const BoxDecoration(
                  color: AppColors.backgroundWhite,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 34,
                  color: AppColors.statusAlpha,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                key: const Key('schedule_retry_button'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded,
                    size: 18, color: AppColors.textWhite),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
