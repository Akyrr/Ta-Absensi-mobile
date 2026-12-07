import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../alpha_warning/widgets/alpha_warning_badge.dart';
import '../../attendance_edit/widgets/edit_attendance_modal.dart';
import '../../attendance_input/pages/attendance_checklist_page.dart';
import '../../permission_letter/pages/permission_letter_history_page.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

/// F5.4 (Guru & Wali Kelas) — Halaman Lihat & Filter Absensi Kelas,
/// dilengkapi F5.3 (Edit Absensi) dan F5.10 (Badge Peringatan Akumulasi Alpha).
class ClassAttendancePage extends StatefulWidget {
  final UserRole? activeRole;
  final String? initialScheduleId;
  final StudentAttendanceRepository? repository;
  final bool embedded;

  const ClassAttendancePage({
    super.key,
    required this.activeRole,
    this.initialScheduleId,
    this.repository,
    this.embedded = false,
  });

  @override
  State<ClassAttendancePage> createState() => _ClassAttendancePageState();
}

class _ClassAttendancePageState extends State<ClassAttendancePage> {
  late final StudentAttendanceRepository _repo;
  final _searchController = TextEditingController();

  late DateTime _selectedDate;
  String? _selectedScheduleId;
  StudentAttendanceStatus? _statusFilter;
  String _searchQuery = '';

  bool _isLoading = true;
  String? _errorMessage;
  List<StudentScheduleAttendanceRow> _rows = [];
  List<TeachingScheduleSession> _eligibleFallbackSchedules = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _selectedDate = AttendanceDateUtils.dateOnly(_repo.currentServerTime());
    _selectedScheduleId = widget.initialScheduleId;
    _repo.addListener(_onRepoChanged);
    if (RoleAccessHelper.canViewClassAttendance(widget.activeRole)) {
      _loadRows();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepoChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted &&
        RoleAccessHelper.canViewClassAttendance(widget.activeRole)) {
      _loadRows(showSpinner: false);
    }
  }

  Future<void> _loadRows({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final list = await _repo.getClassAttendanceRows(
        role: widget.activeRole,
        date: _selectedDate,
        scheduleId: _selectedScheduleId,
        statusFilter: _statusFilter,
        studentSearchQuery: _searchQuery,
      );
      List<TeachingScheduleSession> fallbackList = const [];
      if (widget.activeRole == UserRole.waliKelas) {
        final schedules = await _repo.getHomeroomSchedulesForFallback(
          role: widget.activeRole,
          date: _selectedDate,
        );
        final now = _repo.currentServerTime();
        fallbackList = schedules
            .where((s) => s.isEligibleForFallback(now))
            .toList();
      }
      if (!mounted) return;
      setState(() {
        _rows = list;
        _eligibleFallbackSchedules = fallbackList;
        _isLoading = false;
      });
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data absensi kelas.';
        _isLoading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = _repo.currentServerTime();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 1, 1, 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = AttendanceDateUtils.dateOnly(picked);
      _selectedScheduleId = null;
    });
    await _loadRows();
  }

  Future<void> _openEditModal(StudentScheduleAttendanceRow row) async {
    final updated = await showEditAttendanceModal(
      context: context,
      row: row,
      activeRole: widget.activeRole,
      repository: _repo,
    );
    if (updated != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusHadir,
            content: Text(
              'Status ${updated.studentName} diperbarui menjadi ${updated.status.label}.',
            ),
          ),
        );
      await _loadRows(showSpinner: false);
    }
  }

  int _countStatus(StudentAttendanceStatus st) =>
      _rows.where((r) => r.status == st).length;

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canViewClassAttendance(widget.activeRole)) {
      return const AppUnauthorizedView(
        requiredRoleLabel: 'Guru Mata Pelajaran / Wali Kelas',
      );
    }

    final isWaliKelas = widget.activeRole == UserRole.waliKelas;

    final body = Column(
      children: [
        _buildFilterBar(isWaliKelas),
        Expanded(
          child: _isLoading
              ? const AppLoadingView(message: 'Memuat data absensi kelas...')
              : _errorMessage != null
                  ? Padding(
                      padding: const EdgeInsets.all(20),
                      child: AppErrorView(
                        message: _errorMessage!,
                        onRetry: _loadRows,
                      ),
                    )
                  : RefreshIndicator(
                      color: AppColors.brandPrimary,
                      onRefresh: () => _loadRows(showSpinner: false),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          if (isWaliKelas &&
                              _eligibleFallbackSchedules.isNotEmpty) ...[
                            ..._eligibleFallbackSchedules
                                .map(_buildFallbackTriggerBanner),
                            const SizedBox(height: 12),
                          ],
                          _buildDailySummaryCard(),
                          const SizedBox(height: 14),
                          if (_rows.isEmpty)
                            const AppEmptyView(
                              icon: Icons.event_busy_outlined,
                              title:
                                  'Belum ada data absensi pada rentang tanggal ini',
                              subtitle:
                                  'Coba pilih tanggal lain atau ubah filter status kehadiran.',
                            )
                          else
                            ..._rows.map(
                              (row) => _buildAttendanceRowCard(
                                row,
                                showAlphaWarning: isWaliKelas,
                              ),
                            ),
                        ],
                      ),
                    ),
        ),
      ],
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: Text(
          isWaliKelas
              ? 'Absensi Kelas ${_repo.currentClassName}'
              : 'Riwayat & Edit Absensi Kelas',
        ),
        actions: [
          IconButton(
            tooltip: 'Surat Pulang / Dispensasi (F5.8)',
            icon: const Icon(Icons.description_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PermissionLetterHistoryPage(
                    activeRole: widget.activeRole,
                    repository: _repo,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _buildFilterBar(bool isWaliKelas) {
    final today = AttendanceDateUtils.dateOnly(_repo.currentServerTime());
    final yesterday = today.subtract(const Duration(days: 1));
    final isToday = _selectedDate == today;
    final isYesterday = _selectedDate == yesterday;

    return Container(
      color: AppColors.backgroundWhite,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _quickDateChip(
                label: 'Hari Ini',
                selected: isToday,
                onTap: () {
                  setState(() {
                    _selectedDate = today;
                    _selectedScheduleId = null;
                  });
                  _loadRows();
                },
              ),
              const SizedBox(width: 8),
              _quickDateChip(
                label: 'Kemarin',
                selected: isYesterday,
                onTap: () {
                  setState(() {
                    _selectedDate = yesterday;
                    _selectedScheduleId = null;
                  });
                  _loadRows();
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderPrimary),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: AppColors.brandPrimary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            AttendanceDateUtils.formatShortDate(_selectedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (val) {
              setState(() => _searchQuery = val);
              _loadRows(showSpinner: false);
            },
            decoration: AppInputDecoration.standard(
              hint: 'Cari nama atau NISN siswa...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 18,
                color: AppColors.brandTertiary,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                        _loadRows(showSpinner: false);
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statusFilterChip('Semua Status', null),
                ...StudentAttendanceStatus.values.map(
                  (st) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: _statusFilterChip(st.label, st),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickDateChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected ? AppColors.brandPrimary : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.brandPrimary : AppColors.borderPrimary,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.textWhite : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _statusFilterChip(String label, StudentAttendanceStatus? status) {
    final selected = _statusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.brandPrimary,
      backgroundColor: AppColors.backgroundSecondary,
      side: BorderSide(
        color: selected ? AppColors.brandPrimary : AppColors.borderPrimary,
      ),
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.textWhite : AppColors.textSecondary,
      ),
      onSelected: (_) {
        setState(() => _statusFilter = status);
        _loadRows(showSpinner: false);
      },
    );
  }

  Widget _buildDailySummaryCard() {
    final items = [
      (
        'Hadir',
        _countStatus(StudentAttendanceStatus.hadir),
        AppColors.statusHadir,
        AppColors.statusHadirBg,
      ),
      (
        'Izin',
        _countStatus(StudentAttendanceStatus.izin),
        AppColors.statusIzin,
        AppColors.statusIzinBg,
      ),
      (
        'Sakit',
        _countStatus(StudentAttendanceStatus.sakit),
        AppColors.statusSakit,
        AppColors.statusSakitBg,
      ),
      (
        'Alpha',
        _countStatus(StudentAttendanceStatus.alpha),
        AppColors.statusAlpha,
        AppColors.statusAlphaBg,
      ),
      (
        'Dispensasi',
        _countStatus(StudentAttendanceStatus.dispensasi),
        AppColors.statusDispensasi,
        AppColors.statusDispensasiBg,
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan ${AttendanceDateUtils.formatFullDate(_selectedDate)} (${_rows.length} baris)',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: items.map((item) {
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: item.$4,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${item.$2}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: item.$3,
                        ),
                      ),
                      Text(
                        item.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: item.$3,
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

  Widget _buildFallbackTriggerBanner(TeachingScheduleSession schedule) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.statusIzinBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.statusIzin.withValues(alpha: 0.5),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.statusIzin,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${schedule.subjectName} (${schedule.periodLabel})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Guru (${schedule.teacherName}) belum tercatat hadir & jam selesai lewat.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AttendanceChecklistPage(
                    scheduleId: schedule.id,
                    activeRole: widget.activeRole,
                    isFallbackMode: true,
                    repository: _repo,
                  ),
                ),
              );
              if (mounted) _loadRows(showSpinner: false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusIzin,
              foregroundColor: AppColors.textWhite,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Absen Sekarang\n(Guru Tidak Hadir)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceRowCard(
    StudentScheduleAttendanceRow row, {
    required bool showAlphaWarning,
  }) {
    final alphaSummary = showAlphaWarning
        ? _repo.getAlphaWarningForStudent(row.studentId)
        : null;
    // Desain Epic 5 Halaman 3: Sembunyikan ikon Ubah sama sekali jika Guru membuka ceklis milik guru lain
    final canShowEditIcon = widget.activeRole == UserRole.waliKelas ||
        (widget.activeRole == UserRole.guruMataPelajaran &&
            row.recordedByUserId == _repo.currentSubjectTeacherId);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Text(
                          row.studentName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (alphaSummary != null && alphaSummary.hasWarning)
                          AlphaWarningBadge(summary: alphaSummary),
                        if (row.isEdited)
                          Tooltip(
                            message:
                                'Dikoreksi manual (sebelumnya: ${row.previousStatus?.label ?? "-"})',
                            child: const Icon(
                              Icons.history_rounded,
                              size: 15,
                              color: AppColors.brandSecondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NISN ${row.studentNisn} • ${row.periodLabel} (${row.subjectName})',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppStatusBadge(
                label: row.status.label,
                statusKey: row.status.statusKey,
                compact: true,
              ),
              if (canShowEditIcon) ...[
                const SizedBox(width: 4),
                IconButton(
                  key: Key('edit_attendance_btn_${row.id}'),
                  tooltip: 'Ubah Absensi (F5.3)',
                  onPressed: () => _openEditModal(row),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.brandPrimary,
                  ),
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                ),
              ],
            ],
          ),
          if (row.note != null && row.note!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Catatan: ${row.note}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                'Sumber: ${row.source.code}',
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textTertiary,
                ),
              ),
              if (row.previousStatus != null) ...[
                const SizedBox(width: 8),
                Text(
                  '• Sebelumnya: ${row.previousStatus!.label}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
