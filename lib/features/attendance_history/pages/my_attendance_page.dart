import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../class_leave_widget/widgets/class_leave_widget.dart';
import '../../leave_request/pages/leave_request_page.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';
import '../widgets/attendance_calendar_card.dart';
import '../widgets/daily_attendance_timeline.dart';

class MyAttendancePage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const MyAttendancePage({
    super.key,
    this.activeRole,
    this.repository,
  });

  @override
  State<MyAttendancePage> createState() => _MyAttendancePageState();
}

class _MyAttendancePageState extends State<MyAttendancePage> {
  late final StudentAttendanceRepository _repo;
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  bool _isLoading = true;
  String? _errorMessage;
  Map<DateTime, DailyAttendanceSummary> _monthlyData = {};

  UserRole? get _effectiveRole => widget.activeRole;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    final now = AttendanceDateUtils.dateOnly(_repo.currentServerTime());
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = now;
    _repo.addListener(_onRepoUpdated);
    if (RoleAccessHelper.canViewMyAttendance(_effectiveRole)) {
      _loadMonth(_focusedMonth);
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepoUpdated);
    super.dispose();
  }

  void _onRepoUpdated() {
    if (!mounted || !RoleAccessHelper.canViewMyAttendance(_effectiveRole)) {
      return;
    }
    _loadMonth(_focusedMonth, showSpinner: false);
  }

  Future<void> _loadMonth(DateTime month, {bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final data = await _repo.getMyMonthlyAttendance(
        role: _effectiveRole,
        year: month.year,
        month: month.month,
      );
      if (!mounted) return;
      setState(() {
        _monthlyData = data;
        _isLoading = false;
        _errorMessage = null;
      });
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Terjadi kesalahan saat memuat riwayat absensi.';
      });
    }
  }

  void _handleMonthChanged(DateTime nextMonth) {
    setState(() {
      _focusedMonth = nextMonth;
      final daysInNext = DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
      final clampedDay = _selectedDate.day.clamp(1, daysInNext);
      _selectedDate = DateTime(nextMonth.year, nextMonth.month, clampedDay);
    });
    _loadMonth(nextMonth);
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canViewMyAttendance(_effectiveRole)) {
      return const AppUnauthorizedView(
        requiredRoleLabel: 'Siswa / Siswa Inti',
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Riwayat Absensi Saya'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => _loadMonth(_focusedMonth),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingView(message: 'Memuat kalender absensi...');
    }

    if (_errorMessage != null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: AppErrorView(
          message: _errorMessage!,
          onRetry: () => _loadMonth(_focusedMonth),
        ),
      );
    }

    final selectedSummary =
        _monthlyData[AttendanceDateUtils.dateOnly(_selectedDate)];

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: () => _loadMonth(_focusedMonth, showSpinner: false),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.brandPrimary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.textWhite.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.textWhite,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _repo.currentStudentName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textWhite,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Kelas ${_repo.currentClassName} • Ketuk tanggal untuk melihat detail jam pelajaran',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textWhite.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ClassLeaveWidget(
              activeRole: _effectiveRole,
              repository: _repo,
            ),
            const SizedBox(height: 12),
            AppSecondaryButton(
              label: 'Pintasan: Ajukan Izin / Sakit',
              icon: Icons.edit_calendar_rounded,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LeaveRequestPage(
                      activeRole: _effectiveRole,
                      repository: _repo,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            AttendanceCalendarCard(
              focusedMonth: _focusedMonth,
              selectedDate: _selectedDate,
              monthlyRecords: _monthlyData,
              onMonthChanged: _handleMonthChanged,
              onDateSelected: (date) {
                setState(() {
                  _selectedDate = AttendanceDateUtils.dateOnly(date);
                });
              },
            ),
            const SizedBox(height: 20),
            DailyAttendanceTimeline(
              selectedDate: _selectedDate,
              summary: selectedSummary,
            ),
          ],
        ),
      ),
    );
  }
}
