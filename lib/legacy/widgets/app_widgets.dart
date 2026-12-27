import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../../epic6/service.dart';

// ======================================================================
// Header
// ======================================================================

/// Tinggi area status bar di desain Figma (~46). Di browser/desktop inset
/// sistem = 0, jadi dipakai nilai minimum ini agar header sama dengan desain.
double topInset(BuildContext context) =>
    math.max(MediaQuery.of(context).padding.top, 46);

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    this.badge2,
    this.onBack,
    this.onTitleLongPress,
    this.titleSize = 22,
    this.contentHeight = 138,
    this.headerTop,
  });

  final String? badge2;
  final String badge;
  final String title;
  final String subtitle;
  final VoidCallback? onBack;
  final VoidCallback? onTitleLongPress;
  final double titleSize;
  final double contentHeight;

  /// Jika diisi, contentHeight = tinggi total header (ukuran Figma).
  final double? headerTop;

  @override
  Widget build(BuildContext context) {
    final sistem = MediaQuery.of(context).padding.top;
    final atas = headerTop == null
        ? topInset(context) + 18
        : math.max(sistem + 8, headerTop!);
    final tinggi = headerTop == null
        ? topInset(context) + contentHeight
        : contentHeight + math.max(0.0, sistem - 16);

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(28),
        bottomRight: Radius.circular(28),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: tinggi),
        color: AppColors.ink,
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -50,
              child: _circle(170, AppColors.inkSoft.withAlpha(180)),
            ),
            Positioned(
              right: 60,
              bottom: -30,
              child: _circle(90, AppColors.inkSoft.withAlpha(120)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, atas, 20, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (onBack != null) ...[
                        InkWell(
                          onTap: onBack,
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(36),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_left,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      _lencana(badge),
                      if (badge2 != null) ...[
                        const SizedBox(width: 6),
                        _lencana(badge2!),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onLongPress: onTitleLongPress,
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: titleSize,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withAlpha(200),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lencana(String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha(36),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      t,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

// ======================================================================
// Kerangka halaman: header + konten + (opsional) bagian bawah + toast
// ======================================================================

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.body,
    this.badge2,
    this.onBack,
    this.onTitleLongPress,
    this.bottom,
    this.toast,
    this.centerBody = false,
    this.titleSize = 22,
    this.contentHeight = 138,
    this.headerTop,
    this.overlap = 24,
    this.sidePadding = 20,
  });

  final String badge;
  final String? badge2;
  final String title;
  final String subtitle;
  final Widget body;
  final VoidCallback? onBack;
  final VoidCallback? onTitleLongPress;
  final Widget? bottom;
  final String? toast;
  final bool centerBody;
  final double titleSize;
  final double contentHeight;

  /// Jika diisi, contentHeight = tinggi total header (ukuran Figma).
  final double? headerTop;

  /// Seberapa jauh konten menimpa header.
  final double overlap;

  final double sidePadding;
  EdgeInsets get _pad => EdgeInsets.fromLTRB(sidePadding, 0, sidePadding, 16);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final headerHeight = headerTop == null
        ? topInset(context) + contentHeight
        : contentHeight + (mq.padding.top > 16 ? mq.padding.top - 16 : 0);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppHeader(
              badge: badge,
              badge2: badge2,
              title: title,
              subtitle: subtitle,
              onBack: onBack,
              onTitleLongPress: onTitleLongPress,
              titleSize: titleSize,
              contentHeight: contentHeight,
              headerTop: headerTop,
            ),
          ),
          Positioned(
            top: headerHeight - overlap,
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              children: [
                Expanded(
                  child: centerBody
                      ? LayoutBuilder(
                          builder: (context, c) => SingleChildScrollView(
                            padding: _pad,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: c.maxHeight - _pad.vertical,
                              ),
                              child: Center(child: body),
                            ),
                          ),
                        )
                      : SingleChildScrollView(padding: _pad, child: body),
                ),
                if (bottom != null) bottom!,
              ],
            ),
          ),
          if (toast != null)
            Positioned(
              top: topInset(context) - 30,
              left: 20,
              right: 20,
              child: ErrorToast(message: toast!),
            ),
        ],
      ),
    );
  }
}

class BottomButtonBar extends StatelessWidget {
  const BottomButtonBar({super.key, required this.child, this.side = 20});
  final Widget child;
  final double side;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        8,
        side,
        20 + MediaQuery.of(context).padding.bottom,
      ),
      child: child,
    );
  }
}

class ErrorToast extends StatelessWidget {
  const ErrorToast({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.toastRed,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: Colors.white,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// Kartu & panel
// ======================================================================

class WhiteCard extends StatelessWidget {
  const WhiteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
    this.dot = false,
  });

  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Icon(Icons.circle, size: 6, color: fg),
            const SizedBox(width: 5),
          ],
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Panel info jadwal (mapel, guru, jam).
class SchedulePanel extends StatelessWidget {
  const SchedulePanel({super.key, required this.jadwal, this.bordered = true});
  final bool bordered;
  final Jadwal jadwal;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(bordered ? 16 : 0),
      decoration: bordered
          ? BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: BorderRadius.circular(10),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.menu_book_outlined,
                size: 18,
                color: AppColors.ink,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  jadwal.mapel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Pill(
                label: 'Berlangsung',
                bg: AppColors.greenSoft,
                fg: AppColors.green,
                dot: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _InfoRow(icon: Icons.person_outline, text: jadwal.guru),
          const SizedBox(height: 10),
          _InfoRow(
            icon: Icons.access_time,
            text: '${jadwal.jam} · ${jadwal.kelas}',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.muted),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

// ======================================================================
// Ilustrasi lingkaran status
// ======================================================================

enum OrbTone { neutral, success, danger, sand }

class StatusOrb extends StatelessWidget {
  const StatusOrb({
    super.key,
    required this.icon,
    this.tone = OrbTone.neutral,
    this.size = 118,
  });

  final IconData icon;
  final OrbTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    late final Color outer, inner, fg;
    switch (tone) {
      case OrbTone.neutral:
        outer = const Color(0xFFF6F1F0);
        inner = Colors.white;
        fg = AppColors.ink;
      case OrbTone.success:
        outer = const Color(0xFFEFF6F1);
        inner = const Color(0xFFDDEFE4);
        fg = AppColors.green;
      case OrbTone.danger:
        outer = const Color(0xFFF8EEED);
        inner = AppColors.redSoft;
        fg = AppColors.red;
      case OrbTone.sand:
        outer = const Color(0xFFF7F3EE);
        inner = AppColors.sand;
        fg = AppColors.sandIcon;
    }

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OrbPainter(fill: outer, ring: AppColors.line),
        child: Center(
          child: Container(
            width: size * 0.5,
            height: size * 0.5,
            decoration: BoxDecoration(color: inner, shape: BoxShape.circle),
            child: Icon(icon, size: size * 0.2, color: fg),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.fill, required this.ring});
  final Color fill;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;

    canvas.drawCircle(center, r, Paint()..color = fill);

    final stroke = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: r - 0.5));
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 3), stroke);
        d += 6;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) =>
      old.fill != fill || old.ring != ring;
}

/// Ilustrasi + judul + pesan (+ aksi opsional) untuk halaman kondisi.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.orb,
    required this.title,
    required this.message,
    this.action,
  });

  final Widget orb;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          orb,
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.muted,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

// ======================================================================
// Tombol
// ======================================================================

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.ink,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else if (icon != null)
              Icon(icon, size: 18),
            if (loading || icon != null) const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.ink, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
