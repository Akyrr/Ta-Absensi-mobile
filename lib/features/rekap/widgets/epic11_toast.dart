import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';

enum Epic11ToastType {
  success, // A10 · Rekap berhasil diunduh
  info, // A11 · Sedang memproses, kami akan memberi tahu saat file siap
  error, // A19 · Anda tidak memiliki akses untuk mengunduh file ini
}

class Epic11Toast {
  Epic11Toast._();

  static OverlayEntry? _activeEntry;
  static Timer? _timer;

  static void show(
    BuildContext context, {
    required String message,
    required Epic11ToastType type,
    Duration duration = const Duration(seconds: 3),
  }) {
    dismiss();

    final overlay = Overlay.of(context, rootOverlay: true);
    late final Color bgColor;
    late final IconData icon;

    switch (type) {
      case Epic11ToastType.success:
        bgColor = AppColors.statusSuccess;
        icon = Icons.check_rounded;
        break;
      case Epic11ToastType.info:
        bgColor = AppColors.statusInfo;
        icon = Icons.schedule_rounded;
        break;
      case Epic11ToastType.error:
        bgColor = AppColors.statusError;
        icon = Icons.error_outline_rounded;
        break;
    }

    _activeEntry = OverlayEntry(
      builder: (ctx) {
        final topInset = MediaQuery.of(ctx).padding.top;
        return Positioned(
          top: topInset + 12,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: dismiss,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPrimary.withValues(alpha: 0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.textWhite, size: 19),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_activeEntry!);
    _timer = Timer(duration, dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }
}
