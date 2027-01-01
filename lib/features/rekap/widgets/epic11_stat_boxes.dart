import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/report_models.dart';

class Epic11ProgressBar extends StatelessWidget {
  final double progress;
  final bool muted;

  const Epic11ProgressBar({
    super.key,
    required this.progress,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 6,
        width: double.infinity,
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          backgroundColor: AppColors.progressTrack,
          valueColor: AlwaysStoppedAnimation<Color>(
            muted
                ? AppColors.progressFill.withValues(alpha: 0.65)
                : AppColors.progressFill,
          ),
        ),
      ),
    );
  }
}

class Epic11AttendanceStatStrip extends StatelessWidget {
  final AttendanceSummary summary;
  final bool muted;

  const Epic11AttendanceStatStrip({
    super.key,
    required this.summary,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: muted ? 0.72 : 1.0,
      child: Row(
        children: [
          Expanded(
            child: _StatMiniBox(
              value: '${summary.hadir}',
              label: 'Hadir',
              bgColor: AppColors.hadirBg,
              fgColor: AppColors.hadirFg,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _StatMiniBox(
              value: '${summary.izin}',
              label: 'Izin',
              bgColor: AppColors.izinBg,
              fgColor: AppColors.izinFg,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _StatMiniBox(
              value: '${summary.sakit}',
              label: 'Sakit',
              bgColor: AppColors.sakitBg,
              fgColor: AppColors.sakitFg,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _StatMiniBox(
              value: '${summary.alpha}',
              label: 'Alpha',
              bgColor: AppColors.alphaBg,
              fgColor: AppColors.alphaFg,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _StatMiniBox(
              value: '${summary.dispensasi}',
              label: 'Dispensasi',
              bgColor: AppColors.dispensasiBg,
              fgColor: AppColors.dispensasiFg,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatMiniBox extends StatelessWidget {
  final String value;
  final String label;
  final Color bgColor;
  final Color fgColor;

  const _StatMiniBox({
    required this.value,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              color: fgColor,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: fgColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
