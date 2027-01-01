import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/report_models.dart';
import 'epic11_stat_boxes.dart';

/// A1 / A2 / A7 · Kartu "Absensi Siswa yang Diajar"
class GuruAbsensiCard extends StatelessWidget {
  final AttendanceSummary summary;
  final List<TaughtClassRow> classes;
  final bool expanded;
  final bool isEmpty;
  final bool compactWhenOtherExpanded;
  final VoidCallback onToggle;

  const GuruAbsensiCard({
    super.key,
    required this.summary,
    required this.classes,
    required this.expanded,
    required this.isEmpty,
    this.compactWhenOtherExpanded = false,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderCard),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: isEmpty ? null : onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.groups_outlined,
                        size: 20,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Absensi Siswa yang Diajar',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                  ],
                ),

                if (isEmpty) ...[
                  const SizedBox(height: 16),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Belum ada jadwal mengajar pada rentang ini',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ] else if (!compactWhenOtherExpanded) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${summary.attendancePercent}%',
                        style: const TextStyle(
                          color: AppColors.hadirFg,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        summary.subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Epic11ProgressBar(progress: summary.progress),
                  const SizedBox(height: 14),
                  Epic11AttendanceStatStrip(summary: summary),

                  // A2 · Expanded class breakdown table
                  if (expanded) ...[
                    const SizedBox(height: 14),
                    const Divider(color: AppColors.dividerLight, height: 1),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              'Kelas',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '% Hadir',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Alpha',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Pert.',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...List.generate(classes.length, (idx) {
                      final row = classes[idx];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: idx < classes.length - 1
                              ? const Border(
                                  bottom: BorderSide(
                                    color: AppColors.dividerLight,
                                  ),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                row.className,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${row.attendancePercent}%',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: AppColors.hadirFg,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${row.alphaCount}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: AppColors.alphaFg,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${row.meetingsCount}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A1 / A3 / A7 · Kartu "Jurnal Saya"
class GuruJurnalCard extends StatelessWidget {
  final JournalRecapSummary summary;
  final bool expanded;
  final bool isEmpty;
  final bool compactWhenOtherExpanded;
  final VoidCallback onToggle;

  const GuruJurnalCard({
    super.key,
    required this.summary,
    required this.expanded,
    required this.isEmpty,
    this.compactWhenOtherExpanded = false,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderCard),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: isEmpty ? null : onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        size: 19,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Jurnal Saya',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondary,
                      size: 22,
                    ),
                  ],
                ),

                if (isEmpty) ...[
                  const SizedBox(height: 16),
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Belum ada jadwal mengajar pada rentang ini',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ] else if (!compactWhenOtherExpanded) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${summary.filledDays}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        '/${summary.totalDays}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'hari jurnal terisi',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Epic11ProgressBar(progress: summary.progress),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _JournalPill(
                        label: '${summary.terisiCount} Terisi',
                        icon: Icons.check_rounded,
                        bgColor: AppColors.statusSuccessBg,
                        fgColor: AppColors.statusSuccess,
                      ),
                      _JournalPill(
                        label: '${summary.belumDiisiCount} Belum Diisi',
                        icon: Icons.edit_outlined,
                        bgColor: AppColors.statusInfoBg,
                        fgColor: AppColors.statusInfo,
                      ),
                      _JournalPill(
                        label: '${summary.tidakMengisiCount} Tidak Mengisi',
                        icon: Icons.lock_outline_rounded,
                        bgColor: AppColors.statusErrorBg,
                        fgColor: AppColors.statusError,
                      ),
                    ],
                  ),

                  // A3 · Expanded journal rows
                  if (expanded) ...[
                    const SizedBox(height: 14),
                    const Divider(color: AppColors.dividerLight, height: 1),
                    const SizedBox(height: 10),
                    ...summary.rows.map(
                      (row) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    row.title,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w500,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                if (row.status !=
                                    JournalRowStatus.guruPenggantiReadOnly) ...[
                                  const SizedBox(width: 8),
                                  _buildRowStatusBadge(row.status),
                                ],
                              ],
                            ),
                            if (row.footnote != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                row.footnote!,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRowStatusBadge(JournalRowStatus status) {
    switch (status) {
      case JournalRowStatus.terisi:
        return const _JournalPill(
          label: 'Terisi',
          icon: Icons.check_rounded,
          bgColor: AppColors.statusSuccessBg,
          fgColor: AppColors.statusSuccess,
        );
      case JournalRowStatus.tidakMengisi:
        return const _JournalPill(
          label: 'Tidak Mengisi Jurnal',
          icon: Icons.lock_outline_rounded,
          bgColor: AppColors.statusErrorBg,
          fgColor: AppColors.statusError,
        );
      case JournalRowStatus.belumDiisi:
        return const _JournalPill(
          label: 'Belum Diisi',
          icon: Icons.edit_outlined,
          bgColor: AppColors.statusInfoBg,
          fgColor: AppColors.statusInfo,
        );
      case JournalRowStatus.guruPenggantiTerisi:
        return const _JournalPill(
          label: 'Guru Pengganti · Terisi',
          bgColor: AppColors.statusInfoBg,
          fgColor: AppColors.statusInfo,
        );
      case JournalRowStatus.guruPenggantiReadOnly:
        return const SizedBox.shrink();
    }
  }
}

class _JournalPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color bgColor;
  final Color fgColor;

  const _JournalPill({
    required this.label,
    this.icon,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fgColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
