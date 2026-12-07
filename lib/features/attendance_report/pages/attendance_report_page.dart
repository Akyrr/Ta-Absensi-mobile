import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../alpha_warning/widgets/alpha_warning_badge.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';
import '../../student_attendance/utils/xlsx_exporter.dart';

class AttendanceReportPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const AttendanceReportPage({super.key, this.activeRole, this.repository});

  @override
  State<AttendanceReportPage> createState() => _AttendanceReportPageState();
}

class _AttendanceReportPageState extends State<AttendanceReportPage> {
  late final StudentAttendanceRepository _repo;
  final _searchController = TextEditingController();

  ReportPeriodPreset _selectedPreset = ReportPeriodPreset.mingguIni;
  late DateTime _startDate;
  late DateTime _endDate;

  bool _isLoading = true;
  bool _isExporting = false;
  String? _error;
  String _searchQuery = '';
  ClassAttendanceReport? _report;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    final (start, end) = AttendanceDateUtils.currentWeekRange(
      _repo.currentServerTime(),
    );
    _startDate = start;
    _endDate = end;

    if (RoleAccessHelper.canViewAttendanceReport(widget.activeRole)) {
      _loadReport();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadReport() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final report = await _repo.getHomeroomAttendanceReport(
        role: widget.activeRole,
        startDate: _startDate,
        endDate: _endDate,
      );
      if (!mounted) return;
      setState(() {
        _report = report;
        _isLoading = false;
      });
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat rekap absensi kelas.';
        _isLoading = false;
      });
    }
  }

  Future<void> _selectPreset(ReportPeriodPreset preset) async {
    final now = _repo.currentServerTime();
    if (preset == ReportPeriodPreset.mingguIni) {
      final (s, e) = AttendanceDateUtils.currentWeekRange(now);
      setState(() {
        _selectedPreset = preset;
        _startDate = s;
        _endDate = e;
      });
      await _loadReport();
      return;
    }

    if (preset == ReportPeriodPreset.bulanIni) {
      final (s, e) = AttendanceDateUtils.currentMonthRange(now);
      setState(() {
        _selectedPreset = preset;
        _startDate = s;
        _endDate = e;
      });
      await _loadReport();
      return;
    }

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      helpText: 'Pilih Rentang Tanggal Rekap',
      saveText: 'Terapkan',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandPrimary,
              onPrimary: AppColors.textWhite,
              surface: AppColors.backgroundWhite,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedPreset = ReportPeriodPreset.kustom;
      _startDate = AttendanceDateUtils.dateOnly(picked.start);
      _endDate = AttendanceDateUtils.dateOnly(picked.end);
    });
    await _loadReport();
  }

  Future<void> _exportExcel() async {
    final report = _report;
    if (report == null || _isExporting) return;

    setState(() => _isExporting = true);
    try {
      final result = await AttendanceXlsxExporter.exportAndShare(report);
      _repo.recordExportEvent(
        role: widget.activeRole,
        startDate: report.startDate,
        endDate: report.endDate,
      );
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusHadir,
            content: Text('File ${result.fileName} siap dibagikan/diunduh.'),
          ),
        );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text('Gagal mengekspor Excel: $e'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canViewAttendanceReport(widget.activeRole)) {
      return const AppUnauthorizedView(requiredRoleLabel: 'Wali Kelas');
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Rekap Absensi Kelas'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _isLoading ? null : _loadReport,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Menghitung rekap absensi kelas...')
            : _error != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(message: _error!, onRetry: _loadReport),
              )
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    final report = _report;
    if (report == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: AppEmptyView(
          icon: Icons.bar_chart_rounded,
          title: 'Rekap Belum Tersedia',
          subtitle: 'Belum ada data kehadiran pada periode yang dipilih.',
        ),
      );
    }

    final filteredStudents = report.students.where((s) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return s.studentName.toLowerCase().contains(q) || s.nisn.contains(q);
    }).toList();

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadReport,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeaderCard(report),
          const SizedBox(height: 16),
          _buildPeriodSegmentedControl(),
          const SizedBox(height: 16),
          _buildSummaryStatistics(report),
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: _isExporting
                ? 'Menyiapkan File Excel...'
                : 'Export Excel (.xlsx)',
            icon: Icons.file_download_outlined,
            isLoading: _isExporting,
            onPressed: _isExporting ? null : _exportExcel,
          ),
          const SizedBox(height: 20),
          AppSectionHeader(
            title: 'Rekap Per Siswa',
            subtitle:
                '${filteredStudents.length} dari ${report.students.length} siswa',
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: AppInputDecoration.standard(
              hint: 'Cari nama atau NISN siswa...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.brandTertiary,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          if (filteredStudents.isEmpty)
            const AppEmptyView(
              icon: Icons.person_search_outlined,
              title: 'Siswa Tidak Ditemukan',
              subtitle: 'Coba ubah kata kunci pencarian Anda.',
            )
          else
            ...filteredStudents.map(_buildStudentRecapCard),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(ClassAttendanceReport report) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rekap Kelas ${report.className}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textWhite,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${report.attendanceRatePercent.toStringAsFixed(1)}% Hadir',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Wali Kelas: ${report.homeroomTeacher}',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textWhite.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Periode: ${AttendanceDateUtils.formatShortDate(report.startDate)} – ${AttendanceDateUtils.formatShortDate(report.endDate)}',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textWhite.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSegmentedControl() {
    return AppCard(
      padding: const EdgeInsets.all(6),
      borderRadius: 14,
      child: Row(
        children: ReportPeriodPreset.values.map((preset) {
          final selected = _selectedPreset == preset;
          return Expanded(
            child: InkWell(
              onTap: () => _selectPreset(preset),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                decoration: BoxDecoration(
                  color: selected ? AppColors.brandPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  preset.label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? AppColors.textWhite
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSummaryStatistics(ClassAttendanceReport report) {
    final stats = [
      (
        'Hadir',
        report.totalHadir,
        AppColors.statusHadir,
        AppColors.statusHadirBg,
      ),
      ('Izin', report.totalIzin, AppColors.statusIzin, AppColors.statusIzinBg),
      (
        'Sakit',
        report.totalSakit,
        AppColors.statusSakit,
        AppColors.statusSakitBg,
      ),
      (
        'Alpha',
        report.totalAlpha,
        AppColors.statusAlpha,
        AppColors.statusAlphaBg,
      ),
      (
        'Dispensasi',
        report.totalDispensasi,
        AppColors.statusDispensasi,
        AppColors.statusDispensasiBg,
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Kehadiran Periode Ini',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: stats.map((s) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 4,
                  ),
                  decoration: BoxDecoration(
                    color: s.$4,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${s.$2}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: s.$3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: s.$3,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentRecapCard(StudentAttendanceRecap student) {
    final isWaliKelas = widget.activeRole == UserRole.waliKelas;
    final alphaSummary = isWaliKelas
        ? _repo.getAlphaWarningForStudent(student.studentId)
        : null;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      student.studentName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (alphaSummary != null && alphaSummary.hasWarning)
                      AlphaWarningBadge(summary: alphaSummary),
                  ],
                ),
              ),
              Text(
                '${student.nisn} • ${student.totalSessions > 0 ? (((student.hadir + student.dispensasi) / student.totalSessions) * 100).toStringAsFixed(0) : 0}% Hadir',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _miniCountPill(
                'H',
                student.hadir,
                AppColors.statusHadir,
                AppColors.statusHadirBg,
              ),
              const SizedBox(width: 6),
              _miniCountPill(
                'I',
                student.izin,
                AppColors.statusIzin,
                AppColors.statusIzinBg,
              ),
              const SizedBox(width: 6),
              _miniCountPill(
                'S',
                student.sakit,
                AppColors.statusSakit,
                AppColors.statusSakitBg,
              ),
              const SizedBox(width: 6),
              _miniCountPill(
                'A',
                student.alpha,
                AppColors.statusAlpha,
                AppColors.statusAlphaBg,
              ),
              const SizedBox(width: 6),
              _miniCountPill(
                'D',
                student.dispensasi,
                AppColors.statusDispensasi,
                AppColors.statusDispensasiBg,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniCountPill(String code, int count, Color fg, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$code: $count',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ),
    );
  }
}
