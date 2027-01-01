import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/report_controller.dart';
import '../models/report_models.dart';
import '../widgets/epic11_bottom_nav.dart';
import '../widgets/epic11_sheets_and_dialogs.dart';
import '../widgets/epic11_toast.dart';
import 'rekap_report_page.dart';

/// Focused Epic 11 Shell — launches directly on Beranda (Rekap Saya / Rekap Kelas Saya),
/// with complete 1-tap A1–A19 & B1–B10 Scenario Launcher in tab Profil.
class ReportShellPage extends StatefulWidget {
  final ReportController? controller;

  const ReportShellPage({super.key, this.controller});

  @override
  State<ReportShellPage> createState() => _ReportShellPageState();
}

class _ReportShellPageState extends State<ReportShellPage> {
  late final ReportController _controller;
  late final bool _ownsController;
  int _activeTab = 0; // Default directly to Beranda -> Epic 11 Rekap

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ReportController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openReportTab() {
    if (_activeTab != 0) {
      setState(() => _activeTab = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.backgroundPrimary,
          body: _activeTab == 4
              ? _Epic11ScenarioLauncher(
                  controller: _controller,
                  onBackToReport: _openReportTab,
                )
              : RekapReportPage(controller: _controller),
          bottomNavigationBar: Epic11BottomNav(
            currentIndex: _activeTab == 4 ? 4 : 0,
            onTap: (index) {
              if (index == 4) {
                setState(() => _activeTab = 4);
              } else {
                setState(() => _activeTab = 0);
              }
            },
          ),
        );
      },
    );
  }
}

class _Epic11ScenarioLauncher extends StatelessWidget {
  final ReportController controller;
  final VoidCallback onBackToReport;

  const _Epic11ScenarioLauncher({
    required this.controller,
    required this.onBackToReport,
  });

  Future<void> _launchHistoryPreview(
    BuildContext context, {
    required ReportRole role,
    bool empty = false,
    bool webOnly = false,
    bool forbidden403 = false,
    bool openWebOnlyModal = false,
    bool showForbiddenToast = false,
  }) async {
    controller.setRole(role);
    controller.configureExportSheetState(
      empty: empty,
      webOnly: webOnly,
      forbidden403: forbidden403,
    );
    onBackToReport();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!context.mounted) return;

    if (showForbiddenToast) {
      Epic11Toast.show(
        context,
        message: 'Anda tidak memiliki akses untuk mengunduh file ini',
        type: Epic11ToastType.error,
      );
    }

    if (openWebOnlyModal) {
      await showWebOnlyExportDialog(context);
      return;
    }

    await showExportHistorySheet(
      context,
      items: controller.activeExportHistory,
      onDownload: (item) async {
        if (item.isWebOnly) {
          await showWebOnlyExportDialog(context);
          return;
        }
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
      onReExport: (_) {
        Navigator.of(context).pop();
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
    final topInset = MediaQuery.of(context).padding.top;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, topInset + 22, 20, 40),
            decoration: const BoxDecoration(
              color: AppColors.brandPrimary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    controller.role.badgeLabel,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Pratinjau Epic 11',
                  style: TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Uji langsung seluruh 29 layar (A1–A19 & B1–B10)',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionBox(
                    title: 'Guru Mata Pelajaran — Rekap Saya (A1–A19)',
                    children: [
                      _Chip(
                        label: 'A1 · Default (Bulan ini)',
                        onTap: () {
                          controller.loadPresetA1Default();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A2 · Absensi Expand',
                        onTap: () {
                          controller.loadPresetA2AbsensiExpanded();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A3 · Jurnal Expand',
                        onTap: () {
                          controller.loadPresetA3JurnalExpanded();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A4 · Sheet Tanggal Kustom',
                        onTap: () async {
                          controller.loadPresetA1Default();
                          onBackToReport();
                          await Future<void>.delayed(
                            const Duration(milliseconds: 80),
                          );
                          if (context.mounted) {
                            final res = await showCustomDateRangeSheet(context);
                            if (res != null) {
                              controller.applyCustomRange(
                                res.startDate,
                                res.endDate,
                              );
                            }
                          }
                        },
                      ),
                      _Chip(
                        label: 'A5 · > 1 Tahun Ajaran',
                        onTap: () {
                          controller.loadPresetA5OverOneYear();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A6 · Periode Belum Diisi',
                        onTap: () {
                          controller.loadPresetA6PeriodEmpty();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A7 · Kartu Kosong',
                        onTap: () {
                          controller.loadPresetA7EmptyCards();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A8 · Loading Skeleton',
                        onTap: () {
                          controller.loadPresetA8Loading();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A9 · Gagal Memuat',
                        onTap: () {
                          controller.loadPresetA9Error();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A10 · Toast Berhasil Diunduh',
                        onTap: () {
                          controller.loadPresetA1Default();
                          onBackToReport();
                          Epic11Toast.show(
                            context,
                            message: 'Rekap berhasil diunduh',
                            type: Epic11ToastType.success,
                          );
                        },
                      ),
                      _Chip(
                        label: 'A11 · Export Asinkron',
                        onTap: () {
                          controller.loadPresetA1Default();
                          controller.setExportSubmitting(true);
                          onBackToReport();
                          Epic11Toast.show(
                            context,
                            message:
                                'Sedang memproses, kami akan memberi tahu saat file siap',
                            type: Epic11ToastType.info,
                          );
                        },
                      ),
                      _Chip(
                        label: 'A12 · Dialog 0 Data',
                        onTap: () async {
                          controller.loadPresetA1Default();
                          onBackToReport();
                          await Future<void>.delayed(
                            const Duration(milliseconds: 80),
                          );
                          if (context.mounted) {
                            await showNoDataExportDialog(context);
                          }
                        },
                      ),
                      _Chip(
                        label: 'A13 · Link Kedaluwarsa (410)',
                        onTap: () {
                          controller.loadPresetA13Expired410();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A14 · Export Gagal',
                        onTap: () {
                          controller.loadPresetA14ExportFailed();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A15 · Status Sedang Diproses',
                        onTap: () {
                          controller.loadPresetA15ProcessingBanner();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'A16 · Riwayat Export (5 Status)',
                        onTap: () => _launchHistoryPreview(
                          context,
                          role: ReportRole.guruMapel,
                        ),
                      ),
                      _Chip(
                        label: 'A17 · Riwayat Export Kosong',
                        onTap: () => _launchHistoryPreview(
                          context,
                          role: ReportRole.guruMapel,
                          empty: true,
                        ),
                      ),
                      _Chip(
                        label: 'A18 · Export Web-Only',
                        onTap: () => _launchHistoryPreview(
                          context,
                          role: ReportRole.guruMapel,
                          webOnly: true,
                          openWebOnlyModal: true,
                        ),
                      ),
                      _Chip(
                        label: 'A19 · Unduh Ditolak (403)',
                        onTap: () => _launchHistoryPreview(
                          context,
                          role: ReportRole.guruMapel,
                          forbidden403: true,
                          showForbiddenToast: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SectionBox(
                    title: 'Wali Kelas — Rekap Kelas Saya (B1–B10)',
                    children: [
                      _Chip(
                        label: 'B1 · Default (Semester ini)',
                        onTap: () {
                          controller.loadPresetB1Default();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B2 · Pelajaran Expand (Tabel Siswa)',
                        onTap: () {
                          controller.loadPresetB2LessonExpanded();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B3 · Kegiatan Expand',
                        onTap: () {
                          controller.loadPresetB3ActivityExpanded();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B4 · Kegiatan Kosong',
                        onTap: () {
                          controller.loadPresetB4ActivityEmpty();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B5 · Pelajaran Kosong',
                        onTap: () {
                          controller.loadPresetB5LessonEmpty();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B6 · Periode Tidak Valid',
                        onTap: () {
                          controller.loadPresetB6InvalidPeriod();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B7 · Loading Skeleton',
                        onTap: () {
                          controller.loadPresetB7Loading();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B8 · Gagal Memuat',
                        onTap: () {
                          controller.loadPresetB8Error();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B9 · Belum Ditugaskan Wali Kelas',
                        onTap: () {
                          controller.loadPresetB9Unassigned();
                          onBackToReport();
                        },
                      ),
                      _Chip(
                        label: 'B10 · Riwayat Export Wali Kelas',
                        onTap: () => _launchHistoryPreview(
                          context,
                          role: ReportRole.waliKelas,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionBox extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionBox({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: children,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSoft,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
