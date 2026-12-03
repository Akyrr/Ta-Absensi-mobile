import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../attendance_input/pages/attendance_checklist_page.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';

class FallbackScheduleListPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;
  final bool embedded;

  const FallbackScheduleListPage({
    super.key,
    required this.activeRole,
    this.repository,
    this.embedded = false,
  });

  @override
  State<FallbackScheduleListPage> createState() =>
      _FallbackScheduleListPageState();
}

class _FallbackScheduleListPageState extends State<FallbackScheduleListPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  String? _errorMessage;
  List<TeachingScheduleSession> _schedules = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _repo.addListener(_onRepoChanged);
    if (RoleAccessHelper.canInputFallbackChecklist(widget.activeRole)) {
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
        RoleAccessHelper.canInputFallbackChecklist(widget.activeRole)) {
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
      final list = await _repo.getHomeroomSchedulesForFallback(
        role: widget.activeRole,
      );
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
        _errorMessage = 'Gagal memuat daftar jadwal kelas binaan.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canInputFallbackChecklist(widget.activeRole)) {
      return const AppUnauthorizedView(requiredRoleLabel: 'Wali Kelas');
    }

    final content = _isLoading
        ? const AppLoadingView(message: 'Memeriksa jadwal kelas binaan...')
        : _errorMessage != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(
                  message: _errorMessage!,
                  onRetry: _loadSchedules,
                ),
              )
            : RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: () => _loadSchedules(showSpinner: false),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildFallbackRulesBanner(),
                    const SizedBox(height: 16),
                    ..._schedules
                        .where((s) => s.type == ScheduleType.pelajaran)
                        .map(_buildFallbackCard),
                  ],
                ),
              );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Input Absensi Fallback (F5.2)'),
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

  Widget _buildFallbackRulesBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.statusIzinBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.statusIzin.withValues(alpha: 0.35)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: AppColors.statusIzin,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jalur Cadangan (Fallback) Wali Kelas',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.statusIzin,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tombol "Absen Sekarang (Guru Tidak Hadir)" hanya aktif apabila: (1) waktu selesai jadwal sudah terlewati, (2) belum ada kehadiran guru terkonfirmasi, dan (3) tidak ada guru pengganti terdeteksi.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackCard(TeachingScheduleSession schedule) {
    final now = _repo.currentServerTime();
    final isEndTimePassed = now.isAfter(schedule.endTime);
    final isTeacherUnconfirmed = !schedule.teacherStatus.isConfirmed;
    final isNoSubstitute = !schedule.hasSubstituteDetected;
    final isEligible = schedule.isEligibleForFallback(now);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      borderColor: isEligible
          ? AppColors.statusIzin.withValues(alpha: 0.5)
          : AppColors.borderPrimary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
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
              if (schedule.isAttendanceRecorded)
                AppStatusBadge(
                  label: schedule.recordedSource ==
                          AttendanceRecordSource.fallbackWaliKelas
                      ? 'Tercatat (Fallback)'
                      : 'Tercatat (Guru)',
                  statusKey: 'hadir',
                  compact: true,
                )
              else if (isEligible)
                const AppStatusBadge(
                  label: 'Perlu Fallback',
                  statusKey: 'izin',
                  compact: true,
                )
              else
                const AppStatusBadge(
                  label: 'Normal / Menunggu',
                  statusKey: 'sakit',
                  compact: true,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            schedule.subjectName,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Guru Jadwal: ${schedule.teacherName} • ${schedule.roomName}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _conditionRow(
                  'Waktu selesai pelajaran sudah terlewati',
                  isEndTimePassed,
                ),
                const SizedBox(height: 4),
                _conditionRow(
                  'Belum ada kehadiran guru terkonfirmasi',
                  isTeacherUnconfirmed,
                ),
                const SizedBox(height: 4),
                _conditionRow(
                  'Tidak ada guru pengganti terdeteksi',
                  isNoSubstitute,
                ),
              ],
            ),
          ),
          if (isEligible) ...[
            const SizedBox(height: 14),
            AppPrimaryButton(
              key: Key('fallback_button_${schedule.id}'),
              label: 'Absen Sekarang (Guru Tidak Hadir)',
              icon: Icons.warning_amber_rounded,
              backgroundColor: AppColors.statusIzin,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AttendanceChecklistPage(
                      scheduleId: schedule.id,
                      activeRole: widget.activeRole,
                      isFallbackMode: true,
                      repository: _repo,
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _conditionRow(String text, bool met) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.cancel_outlined,
          size: 15,
          color: met ? AppColors.statusHadir : AppColors.textTertiary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              color: met ? AppColors.textPrimary : AppColors.textTertiary,
              fontWeight: met ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
