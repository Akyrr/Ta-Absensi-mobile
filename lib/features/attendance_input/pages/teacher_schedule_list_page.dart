import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../attendance_history/pages/class_attendance_page.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';
import 'attendance_checklist_page.dart';

class TeacherScheduleListPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;
  final bool embedded;

  const TeacherScheduleListPage({
    super.key,
    required this.activeRole,
    this.repository,
    this.embedded = false,
  });

  @override
  State<TeacherScheduleListPage> createState() =>
      _TeacherScheduleListPageState();
}

class _TeacherScheduleListPageState extends State<TeacherScheduleListPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  String? _errorMessage;
  List<TeachingScheduleSession> _schedules = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _repo.addListener(_onRepoChanged);
    if (RoleAccessHelper.canInputTeacherChecklist(widget.activeRole)) {
      _loadSchedules();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepoChanged);
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted &&
        RoleAccessHelper.canInputTeacherChecklist(widget.activeRole)) {
      _loadSchedules(showSpinner: false);
    }
  }

  Future<void> _loadSchedules({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final list = await _repo.getTeacherSchedules(role: widget.activeRole);
      if (!mounted) return;
      setState(() {
        _schedules = list;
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
        _errorMessage = 'Gagal memuat daftar jadwal mengajar.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canInputTeacherChecklist(widget.activeRole)) {
      return const AppUnauthorizedView(
        requiredRoleLabel: 'Guru Mata Pelajaran',
      );
    }

    final content = _isLoading
        ? const AppLoadingView(message: 'Memuat jadwal mengajar hari ini...')
        : _errorMessage != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(
                  message: _errorMessage!,
                  onRetry: _loadSchedules,
                ),
              )
            : _schedules.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: AppEmptyView(
                      icon: Icons.event_note_outlined,
                      title: 'Tidak Ada Jadwal Hari Ini',
                      subtitle:
                          'Anda tidak memiliki jadwal mengajar pada hari ini.',
                    ),
                  )
                : RefreshIndicator(
                    color: AppColors.brandPrimary,
                    onRefresh: () => _loadSchedules(showSpinner: false),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        _buildInfoBanner(),
                        const SizedBox(height: 16),
                        ..._schedules.map(_buildScheduleCard),
                      ],
                    ),
                  );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Input Absensi Siswa (F5.1)'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _loadSchedules,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(child: content),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.statusSakitBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.statusSakit.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.qr_code_scanner_rounded,
            color: AppColors.statusSakit,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Jadwal ${AttendanceDateUtils.formatFullDate(_repo.currentServerTime())}: Form ceklis terbuka setelah kehadiran guru terkonfirmasi Hadir atau Guru Pengganti (Epic 6).',
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(TeachingScheduleSession schedule) {
    final isKegiatan = schedule.type == ScheduleType.kegiatan;
    final isConfirmed = schedule.teacherStatus.isConfirmed;
    final isRecorded = schedule.isAttendanceRecorded;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  schedule.className,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${schedule.periodLabel} • ${schedule.timeRange}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (isKegiatan)
                const AppStatusBadge(
                  label: 'Kegiatan Sekolah',
                  statusKey: 'dispensasi',
                  compact: true,
                )
              else if (isRecorded)
                const AppStatusBadge(
                  label: 'Sudah Tercatat',
                  statusKey: 'hadir',
                  compact: true,
                )
              else if (isConfirmed)
                const AppStatusBadge(
                  label: 'QR Terkonfirmasi',
                  statusKey: 'sakit',
                  compact: true,
                )
              else
                const AppStatusBadge(
                  label: 'Belum Scan QR',
                  statusKey: 'izin',
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            schedule.subjectName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${schedule.roomName} • Status Guru: ${schedule.teacherStatus.label}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 14),
          if (isKegiatan)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Jadwal bertipe kegiatan sekolah dikelola melalui Epic 8 (di luar cakupan F5.1).',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else if (isRecorded)
            AppSecondaryButton(
              label: 'Sudah Tercatat — Lihat / Ubah Absensi (F5.3)',
              icon: Icons.edit_note_rounded,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ClassAttendancePage(
                      activeRole: widget.activeRole,
                      initialScheduleId: schedule.id,
                      repository: _repo,
                    ),
                  ),
                );
              },
            )
          else if (!isConfirmed)
            Column(
              children: [
                AppPrimaryButton(
                  label: 'Buka Form Ceklis (Belum Scan QR)',
                  icon: Icons.lock_outline_rounded,
                  backgroundColor: AppColors.brandSecondary,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AttendanceChecklistPage(
                          scheduleId: schedule.id,
                          activeRole: widget.activeRole,
                          repository: _repo,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                AppSecondaryButton(
                  label: 'Simulasi Scan QR Hadir (Epic 6)',
                  icon: Icons.qr_code_2_rounded,
                  onPressed: () {
                    _repo.simulateTeacherConfirmation(
                      scheduleId: schedule.id,
                      status: TeacherConfirmationStatus.hadir,
                    );
                  },
                ),
              ],
            )
          else
            AppPrimaryButton(
              label: 'Buka Form Ceklis Absensi (F5.1)',
              icon: Icons.checklist_rounded,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AttendanceChecklistPage(
                      scheduleId: schedule.id,
                      activeRole: widget.activeRole,
                      repository: _repo,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
