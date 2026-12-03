import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';
import '../widgets/leave_history_list.dart';

/// Halaman 7 Desain Epic 5: "Status Pengajuan Saya"
class MyLeaveStatusPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const MyLeaveStatusPage({
    super.key,
    required this.activeRole,
    this.repository,
  });

  @override
  State<MyLeaveStatusPage> createState() => _MyLeaveStatusPageState();
}

class _MyLeaveStatusPageState extends State<MyLeaveStatusPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  String? _error;
  List<LeaveRequestItem> _items = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _repo.addListener(_onRepoChanged);
    if (RoleAccessHelper.canSubmitLeaveRequest(widget.activeRole)) {
      _loadItems();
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
    if (mounted) _loadItems(showSpinner: false);
  }

  Future<void> _loadItems({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final list = await _repo.getMyLeaveRequests(role: widget.activeRole);
      if (!mounted) return;
      setState(() {
        _items = list;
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
        _error = 'Gagal memuat status pengajuan.';
        _isLoading = false;
      });
    }
  }

  String _friendlyStatusSubtext(LeaveRequestStatus status) {
    return switch (status) {
      LeaveRequestStatus.draft => 'Menunggu ditinjau Wali Kelas',
      LeaveRequestStatus.disetujui =>
        'Absensi Anda sudah tercatat sesuai pengajuan',
      LeaveRequestStatus.ditolak =>
        'Pengajuan ditolak, Anda tercatat Alpha untuk hari ini',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canSubmitLeaveRequest(widget.activeRole)) {
      return const AppUnauthorizedView(
        requiredRoleLabel: 'Siswa / Siswa Inti',
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(title: const Text('Status Pengajuan Saya')),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat status pengajuan...')
            : _error != null
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: AppErrorView(
                      message: _error!,
                      onRetry: _loadItems,
                    ),
                  )
                : _items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: AppEmptyView(
                          icon: Icons.inbox_outlined,
                          title: 'Belum ada riwayat pengajuan',
                          subtitle:
                              'Anda belum pernah mengajukan Form Izin Tidak Masuk atau Izin Sakit.',
                          actionLabel: 'Ajukan Izin/Sakit',
                          onAction: () => Navigator.of(context).maybePop(),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.brandPrimary,
                        onRefresh: _loadItems,
                        child: ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            _buildLatestStatusCard(_items.first),
                            const SizedBox(height: 20),
                            LeaveHistoryList(items: _items),
                          ],
                        ),
                      ),
      ),
    );
  }

  Widget _buildLatestStatusCard(LeaveRequestItem latest) {
    final style = AppStatusStyle.forAttendanceCode(latest.status.statusKey);

    return AppCard(
      padding: const EdgeInsets.all(18),
      borderColor: style.foreground.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Status Pengajuan Terkini',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              AppStatusBadge(
                label: latest.status.label,
                statusKey: latest.status.statusKey,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            latest.type.label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AttendanceDateUtils.formatFullDate(latest.date),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(style.icon, color: style.foreground, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _friendlyStatusSubtext(latest.status),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: style.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            latest.reason,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          AppAttachmentPreview(
            attachment: latest.attachment,
            height: 140,
          ),
        ],
      ),
    );
  }
}
