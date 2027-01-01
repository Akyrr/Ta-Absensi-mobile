import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/report_models.dart';

class Epic11DashedIllustration extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color innerBgColor;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool fullWidthAction;

  const Epic11DashedIllustration({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.innerBgColor,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.fullWidthAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 152,
            height: 152,
            child: CustomPaint(
              painter: _DashedCirclePainter(),
              child: Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: innerBgColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderCard, width: 1),
                  ),
                  child: Icon(icon, size: 30, color: iconColor),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: fullWidthAction ? double.infinity : null,
              height: 48,
              child: ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.textWhite,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;
    final paint = Paint()
      ..color = AppColors.borderCard
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const dashCount = 48;
    const step = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * step,
        step * 0.5,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Inline banner for A14 (Export gagal) & A15 (Status sedang diproses)
class Epic11InlineStatusBanner extends StatelessWidget {
  final ReportInlineBanner banner;

  const Epic11InlineStatusBanner({super.key, required this.banner});

  @override
  Widget build(BuildContext context) {
    if (banner == ReportInlineBanner.none) return const SizedBox.shrink();

    final isFailed = banner == ReportInlineBanner.exportFailed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isFailed ? AppColors.statusErrorBg : AppColors.statusInfoBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              isFailed
                  ? Icons.warning_amber_rounded
                  : Icons.schedule_rounded,
              size: 18,
              color: isFailed ? AppColors.statusError : AppColors.statusInfo,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isFailed
                  ? 'Export gagal diproses: data rekap tidak dapat disusun. Silakan coba lagi.'
                  : 'Sedang diproses, coba lagi nanti',
              style: TextStyle(
                color: isFailed ? AppColors.statusError : AppColors.statusInfo,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton placeholder cards for A8 & B7
class Epic11SkeletonCards extends StatelessWidget {
  const Epic11SkeletonCards({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 176,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.skeletonBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderCard),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          height: 176,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.skeletonBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderCard),
          ),
        ),
      ],
    );
  }
}
