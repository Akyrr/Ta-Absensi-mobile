import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/report_controller.dart';
import '../models/report_models.dart';
import '../widgets/epic11_header.dart';
import '../widgets/epic11_period_card.dart';
import '../widgets/epic11_sheets_and_dialogs.dart';
import '../widgets/epic11_states.dart';
import '../widgets/epic11_toast.dart';
import '../widgets/guru_mapel_cards.dart';
import '../widgets/wali_kelas_cards.dart';

/// Unified Epic 11 Screen covering:
/// - Guru Mata Pelajaran: Rekap Saya (A1–A19)
/// - Wali Kelas: Rekap Kelas Saya (B1–B10)
class RekapReportPage extends StatelessWidget {
  final ReportController controller;

  const RekapReportPage({super.key, required this.controller});

  Future<void> _switchRole(BuildContext context) async {
    final picked = await showReportRoleSwitcherSheet(
      context,
      currentRole: controller.role,
    );
    if (picked != null) {
      controller.setRole(picked);
    }
  }

  Future<void> _openCustomRangeSheet(BuildContext context) async {
    final result = await showCustomDateRangeSheet(
      context,
      initialStart: controller.startDate,
      initialEnd: controller.endDate,
    );
    if (result != null) {
      controller.applyCustomRange(result.startDate, result.endDate);
    }
  }

  Future<void> _handleSelectPreset(
    BuildContext context,
    ReportPeriodPreset preset,
  ) async {
    if (preset == ReportPeriodPreset.kustom) {
      await _openCustomRangeSheet(context);
      return;
    }
    controller.selectPeriodPreset(preset);
  }

  Future<void> _handleDownloadExport(BuildContext context) async {
    if (!controller.hasAnyRecapData) {
      await showNoDataExportDialog(context);
      return;
    }
    if (!controller.canExport) return;

    // A11 · Async export processing toast + spinner button
    controller.setExportSubmitting(true);
    controller.setInlineBanner(ReportInlineBanner.none);
    Epic11Toast.show(
      context,
      message: 'Sedang memproses, kami akan memberi tahu saat file siap',
      type: Epic11ToastType.info,
    );

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!context.mounted) return;

    controller.setExportSubmitting(false);
    controller.addExportJobToHistory(status: ExportJobStatus.siapDiunduh);

    // A10 · Success downloaded toast
    Epic11Toast.show(
      context,
      message: 'Rekap berhasil diunduh',
      type: Epic11ToastType.success,
    );
  }

  Future<void> _openExportHistory(BuildContext context) async {
    await showExportHistorySheet(
      context,
      items: controller.activeExportHistory,
      onDownload: (item) async {
        // A18 · Export web-only di mobile
        if (item.isWebOnly) {
          await showWebOnlyExportDialog(context);
          return;
        }
        // A19 · Unduh ditolak (403)
        if (item.isForbidden403) {
          Epic11Toast.show(
            context,
            message: 'Anda tidak memiliki akses untuk mengunduh file ini',
            type: Epic11ToastType.error,
          );
          return;
        }
        Navigator.of(context).pop();
        Epic11Toast.show(
          context,
          message: 'Rekap berhasil diunduh',
          type: Epic11ToastType.success,
        );
      },
      onReExport: (item) {
        Navigator.of(context).pop();
        controller.addExportJobToHistory(status: ExportJobStatus.sedangDiproses);
        Epic11Toast.show(
          context,
          message: 'Sedang memproses, kami akan memberi tahu saat file siap',
          type: Epic11ToastType.info,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.screenState;
        final isFullScreenState = state == ReportScreenState.error ||
            state == ReportScreenState.expiredLink410 ||
            state == ReportScreenState.unassignedHomeroom;

        return Column(
          children: [
            Expanded(
              child: isFullScreenState
                  ? _buildFullScreenState(context, state)
                  : _buildMainScrollable(context, state),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFullScreenState(
    BuildContext context,
    ReportScreenState state,
  ) {
    return Column(
      children: [
        Epic11Header(
          roleLabel: controller.role.badgeLabel,
          title: controller.role.pageTitle,
          subtitle: controller.headerSubtitle,
          onTapRole: () => _switchRole(context),
          onBack: controller.retryLoad,
          bottomPadding: 26,
        ),
        Expanded(
          child: Center(
            child: _buildFullStateIllustration(context, state),
          ),
        ),
      ],
    );
  }

  Widget _buildFullStateIllustration(
    BuildContext context,
    ReportScreenState state,
  ) {
    switch (state) {
      // A9 & B8 · Gagal memuat
      case ReportScreenState.error:
        return Epic11DashedIllustration(
          icon: Icons.wifi_rounded,
          iconColor: AppColors.statusError,
          innerBgColor: AppColors.statusErrorBg,
          title: 'Gagal memuat data',
          subtitle: 'Gagal memuat data. Coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: controller.retryLoad,
        );
      // A13 · Link kedaluwarsa (410)
      case ReportScreenState.expiredLink410:
        return Epic11DashedIllustration(
          icon: Icons.schedule_rounded,
          iconColor: AppColors.statusWarning,
          innerBgColor: AppColors.statusWarningBg,
          title: 'Link unduh kedaluwarsa',
          subtitle: 'Link unduh sudah kedaluwarsa, silakan export ulang',
          actionLabel: 'Export Ulang',
          fullWidthAction: true,
          onAction: () {
            controller.retryLoad();
            Epic11Toast.show(
              context,
              message: 'Sedang memproses, kami akan memberi tahu saat file siap',
              type: Epic11ToastType.info,
            );
          },
        );
      // B9 · Belum ditugaskan sebagai Wali Kelas
      case ReportScreenState.unassignedHomeroom:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderCard),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Belum ada kelas perwalian',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Anda belum ditugaskan sebagai Wali Kelas pada kelas aktif saat ini. Hubungi Admin untuk penetapan kelas.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildMainScrollable(
    BuildContext context,
    ReportScreenState state,
  ) {
    final isGuru = controller.role == ReportRole.guruMapel;
    final hasInvalidRange = controller.hasPeriodError &&
        state == ReportScreenState.normal;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Epic11Header(
            roleLabel: controller.role.badgeLabel,
            title: controller.role.pageTitle,
            subtitle: controller.headerSubtitle,
            onTapRole: () => _switchRole(context),
            onBack: () => _switchRole(context),
            bottomPadding: 48,
          ),
          Transform.translate(
            offset: const Offset(0, -24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Epic11PeriodCard(
                    selectedPreset: controller.periodPreset,
                    dateRangeText: controller.formattedDateRange,
                    isPlaceholderText: controller.isPeriodMissing,
                    errorMessage: controller.periodErrorMessage,
                    onSelectPreset: (p) => _handleSelectPreset(context, p),
                    onTapDateRange: () => _openCustomRangeSheet(context),
                  ),

                  // Inline Status Banner (A14 Export gagal / A15 Sedang diproses)
                  if (controller.inlineBanner != ReportInlineBanner.none) ...[
                    const SizedBox(height: 12),
                    Epic11InlineStatusBanner(banner: controller.inlineBanner),
                  ],

                  const SizedBox(height: 14),

                  // Body Content by State
                  if (state == ReportScreenState.loading)
                    const Epic11SkeletonCards()
                  else if (state == ReportScreenState.periodEmpty)
                    // A6 · Periode belum diisi
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 56),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.backgroundWhite,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.borderCard),
                            ),
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              size: 26,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Pilih periode terlebih dahulu untuk\nmenampilkan rekap Anda',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isGuru)
                    _buildGuruCards()
                  else
                    _buildWaliCards(muted: hasInvalidRange),

                  // Footer Export CTA Row + Caption
                  const SizedBox(height: 18),
                  _buildExportActionRow(context),
                  const SizedBox(height: 8),
                  Text(
                    controller.exportCaption,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuruCards() {
    final absensiExpanded = controller.primaryCardExpanded;
    final jurnalExpanded = controller.secondaryCardExpanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!jurnalExpanded) ...[
          GuruAbsensiCard(
            summary: controller.teacherAttendanceSummary,
            classes: controller.taughtClasses,
            expanded: absensiExpanded,
            isEmpty: controller.primaryCardEmpty,
            onToggle: controller.togglePrimaryCard,
          ),
          const SizedBox(height: 12),
        ],
        GuruJurnalCard(
          summary: controller.teacherJournalSummary,
          expanded: jurnalExpanded,
          isEmpty: controller.secondaryCardEmpty,
          compactWhenOtherExpanded: absensiExpanded,
          onToggle: controller.toggleSecondaryCard,
        ),
        if (!absensiExpanded &&
            !jurnalExpanded &&
            !controller.primaryCardEmpty &&
            !controller.hasPeriodError) ...[
          const SizedBox(height: 12),
          const Text(
            'Tidak termasuk data kehadiran Anda sebagai guru.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWaliCards({required bool muted}) {
    final lessonExpanded = controller.primaryCardExpanded;
    final activityExpanded = controller.secondaryCardExpanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WaliPelajaranCard(
          summary: controller.homeroomLessonSummary,
          students: controller.homeroomStudents,
          expanded: lessonExpanded,
          isEmpty: controller.primaryCardEmpty,
          muted: muted,
          onToggle: controller.togglePrimaryCard,
        ),
        const SizedBox(height: 12),
        WaliKegiatanCard(
          summary: controller.homeroomActivitySummary,
          expanded: activityExpanded,
          isEmpty: controller.secondaryCardEmpty,
          compactWhenOtherExpanded: lessonExpanded,
          muted: muted,
          onToggle: controller.toggleSecondaryCard,
        ),
      ],
    );
  }

  Widget _buildExportActionRow(BuildContext context) {
    final isSubmitting = controller.isExportSubmitting;
    final isProcessingBanner =
        controller.inlineBanner == ReportInlineBanner.exportProcessing;
    final enabled = controller.canExport;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: enabled ? () => _handleDownloadExport(context) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandPrimary,
                foregroundColor: AppColors.textWhite,
                disabledBackgroundColor: isSubmitting
                    ? AppColors.brandPrimary
                    : AppColors.disabledCtaBg,
                disabledForegroundColor: AppColors.textWhite,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: isSubmitting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textWhite,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          isProcessingBanner
                              ? 'Unduh Rekap Gabungan'
                              : 'Memproses...',
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Unduh Rekap Gabungan',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: AppColors.backgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.borderCard),
          ),
          child: InkWell(
            onTap: () => _openExportHistory(context),
            borderRadius: BorderRadius.circular(14),
            child: const SizedBox(
              width: 50,
              height: 50,
              child: Icon(
                Icons.history_rounded,
                color: AppColors.brandPrimary,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
