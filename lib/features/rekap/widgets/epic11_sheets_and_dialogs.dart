import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/report_models.dart';

class CustomDateRangeResult {
  final DateTime startDate;
  final DateTime endDate;

  const CustomDateRangeResult({
    required this.startDate,
    required this.endDate,
  });
}

/// A4 · Periode kustom (sheet tanggal)
Future<CustomDateRangeResult?> showCustomDateRangeSheet(
  BuildContext context, {
  DateTime? initialStart,
  DateTime? initialEnd,
}) {
  return showModalBottomSheet<CustomDateRangeResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundWhite,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _CustomDateRangeSheet(
      initialStart: initialStart ?? DateTime(2026, 11, 1),
      initialEnd: initialEnd ?? DateTime(2026, 11, 30),
    ),
  );
}

class _CustomDateRangeSheet extends StatefulWidget {
  final DateTime initialStart;
  final DateTime initialEnd;

  const _CustomDateRangeSheet({
    required this.initialStart,
    required this.initialEnd,
  });

  @override
  State<_CustomDateRangeSheet> createState() => _CustomDateRangeSheetState();
}

class _CustomDateRangeSheetState extends State<_CustomDateRangeSheet> {
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStart;
    _endDate = widget.initialEnd;
  }

  Future<void> _pick({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderCard,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Pilih Rentang Tanggal',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tanggal mulai',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          _DateInputTile(
            text: ReportDateFormatter.dayMonthYear(_startDate),
            onTap: () => _pick(isStart: true),
          ),
          const SizedBox(height: 14),
          const Text(
            'Tanggal selesai',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          _DateInputTile(
            text: ReportDateFormatter.dayMonthYear(_endDate),
            onTap: () => _pick(isStart: false),
          ),
          const SizedBox(height: 10),
          const Text(
            'Maksimal 1 tahun ajaran.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(
                        color: AppColors.brandPrimary,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(
                      CustomDateRangeResult(
                        startDate: _startDate,
                        endDate: _endDate,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.textWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Terapkan',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateInputTile extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _DateInputTile({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundWhite,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderCard),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// A12 · Dialog 0 data
Future<void> showNoDataExportDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    builder: (ctx) => _Epic11CenterModal(
      icon: Icons.warning_amber_rounded,
      iconBg: AppColors.statusInfoBg,
      iconColor: AppColors.statusInfo,
      title: 'Tidak ada data',
      description: 'Tidak ada data pada rentang ini untuk diekspor',
      buttonLabel: 'Mengerti',
      onPressed: () => Navigator.of(ctx).pop(),
    ),
  );
}

/// A18 · Export web-only di mobile
Future<void> showWebOnlyExportDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    builder: (ctx) => _Epic11CenterModal(
      icon: Icons.laptop_mac_rounded,
      iconBg: AppColors.statusInfoBg,
      iconColor: AppColors.statusInfo,
      title: 'Hanya untuk Web/Desktop',
      description:
          'File export lintas sekolah ini hanya dapat diunduh melalui Web atau Aplikasi Desktop',
      buttonLabel: 'Mengerti',
      onPressed: () => Navigator.of(ctx).pop(),
    ),
  );
}

class _Epic11CenterModal extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _Epic11CenterModal({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.textWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  buttonLabel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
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

/// A16, A17, A18, A19 & B10 · Bottom Sheet Riwayat Export
Future<void> showExportHistorySheet(
  BuildContext context, {
  required List<ExportHistoryItem> items,
  required ValueChanged<ExportHistoryItem> onDownload,
  required ValueChanged<ExportHistoryItem> onReExport,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundWhite,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      final bottomInset = MediaQuery.of(ctx).padding.bottom;
      final maxHeight = MediaQuery.of(ctx).size.height * 0.84;

      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderCard,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Export',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const Text(
                'File hasil export tersimpan selama 24 jam sejak selesai diproses',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                // A17 · Riwayat Export kosong
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: AppColors.backgroundSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.history_rounded,
                            size: 26,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Belum ada riwayat export',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Hasil export rekap Anda akan muncul di sini',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      return _ExportHistoryCard(
                        item: item,
                        onDownload: () => onDownload(item),
                        onReExport: () => onReExport(item),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _ExportHistoryCard extends StatelessWidget {
  final ExportHistoryItem item;
  final VoidCallback onDownload;
  final VoidCallback onReExport;

  const _ExportHistoryCard({
    required this.item,
    required this.onDownload,
    required this.onReExport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _ExportStatusPill(status: item.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.periodAndTimestamp,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          if (item.isWebOnly) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.statusInfoBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Khusus Web/Desktop',
                style: TextStyle(
                  color: AppColors.statusInfo,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.footerNote,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _buildActionButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    switch (item.status) {
      case ExportJobStatus.siapDiunduh:
        return ElevatedButton(
          onPressed: onDownload,
          style: ElevatedButton.styleFrom(
            backgroundColor: item.isWebOnly
                ? AppColors.disabledCtaBg
                : AppColors.brandPrimary,
            foregroundColor: item.isWebOnly
                ? AppColors.textPrimary
                : AppColors.textWhite,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            minimumSize: const Size(0, 38),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('Unduh'),
        );
      case ExportJobStatus.sedangDiproses:
      case ExportJobStatus.menungguAntrean:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.backgroundSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Menunggu...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case ExportJobStatus.kedaluwarsa:
      case ExportJobStatus.gagal:
        return OutlinedButton(
          onPressed: onReExport,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.brandPrimary, width: 1.1),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            minimumSize: const Size(0, 38),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('Export Ulang'),
        );
    }
  }
}

class _ExportStatusPill extends StatelessWidget {
  final ExportJobStatus status;

  const _ExportStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color bg;
    late final Color fg;
    late final IconData icon;

    switch (status) {
      case ExportJobStatus.siapDiunduh:
        label = 'Siap diunduh';
        bg = AppColors.statusSuccessBg;
        fg = AppColors.statusSuccess;
        icon = Icons.check_rounded;
        break;
      case ExportJobStatus.sedangDiproses:
        label = 'Sedang diproses';
        bg = AppColors.statusInfoBg;
        fg = AppColors.statusInfo;
        icon = Icons.sync_rounded;
        break;
      case ExportJobStatus.menungguAntrean:
        label = 'Menunggu antrean';
        bg = AppColors.statusNeutralBg;
        fg = AppColors.statusNeutral;
        icon = Icons.hourglass_empty_rounded;
        break;
      case ExportJobStatus.kedaluwarsa:
        label = 'Kedaluwarsa';
        bg = AppColors.statusWarningBg;
        fg = AppColors.statusWarning;
        icon = Icons.schedule_rounded;
        break;
      case ExportJobStatus.gagal:
        label = 'Gagal';
        bg = AppColors.statusErrorBg;
        fg = AppColors.statusError;
        icon = Icons.error_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Role Switcher Sheet for Epic 11 (Guru Mata Pelajaran ↔ Wali Kelas)
Future<ReportRole?> showReportRoleSwitcherSheet(
  BuildContext context, {
  required ReportRole currentRole,
}) {
  final bottomInset = MediaQuery.of(context).padding.bottom;
  return showModalBottomSheet<ReportRole>(
    context: context,
    backgroundColor: AppColors.backgroundWhite,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderCard,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Pilih Peran Laporan (Epic 11)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...ReportRole.values.map((role) {
            final selected = role == currentRole;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: selected
                    ? AppColors.backgroundSoft
                    : AppColors.backgroundWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: selected
                        ? AppColors.brandPrimary
                        : AppColors.borderCard,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: () => Navigator.of(ctx).pop(role),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                role.badgeLabel,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                role == ReportRole.guruMapel
                                    ? 'Rekap Saya (A1–A19)'
                                    : 'Rekap Kelas Saya (B1–B10)',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.brandPrimary,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    ),
  );
}
