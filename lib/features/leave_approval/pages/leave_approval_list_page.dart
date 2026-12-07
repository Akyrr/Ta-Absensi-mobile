import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../class_leave_widget/widgets/class_leave_widget.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';
import 'leave_approval_detail_page.dart';

enum LeaveApprovalFilter { semua, draft, disetujui, ditolak }

class LeaveApprovalListPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const LeaveApprovalListPage({super.key, this.activeRole, this.repository});

  @override
  State<LeaveApprovalListPage> createState() => _LeaveApprovalListPageState();
}

class _LeaveApprovalListPageState extends State<LeaveApprovalListPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  String? _processingRequestId;
  String? _error;
  List<LeaveRequestItem> _requests = [];
  LeaveApprovalFilter _activeFilter = LeaveApprovalFilter.semua;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _repo.addListener(_onRepoChanged);
    if (RoleAccessHelper.canApproveLeaveRequests(widget.activeRole)) {
      _loadRequests();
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
        RoleAccessHelper.canApproveLeaveRequests(widget.activeRole)) {
      _loadRequests(showSpinner: false);
    }
  }

  Future<void> _loadRequests({bool showSpinner = true}) async {
    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final list = await _repo.getHomeroomLeaveRequests(
        role: widget.activeRole,
      );
      if (!mounted) return;
      setState(() {
        _requests = list;
        _isLoading = false;
        _error = null;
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
        _error = 'Gagal memuat daftar pengajuan izin/sakit.';
        _isLoading = false;
      });
    }
  }

  List<LeaveRequestItem> get _filteredRequests {
    return switch (_activeFilter) {
      LeaveApprovalFilter.semua => _requests,
      LeaveApprovalFilter.draft =>
        _requests.where((e) => e.status == LeaveRequestStatus.draft).toList(),
      LeaveApprovalFilter.disetujui =>
        _requests
            .where((e) => e.status == LeaveRequestStatus.disetujui)
            .toList(),
      LeaveApprovalFilter.ditolak =>
        _requests.where((e) => e.status == LeaveRequestStatus.ditolak).toList(),
    };
  }

  int _countByStatus(LeaveRequestStatus status) =>
      _requests.where((e) => e.status == status).length;

  Future<void> _confirmAndReviewFromCard(
    LeaveRequestItem item, {
    required bool approve,
  }) async {
    if (_processingRequestId != null) return;

    final targetStatusText = approve
        ? item.type.targetAttendanceStatus.label
        : 'Alpha';
    final hasExistingManual = _repo.hasManualAttendanceOnDate(
      studentId: item.studentId,
      date: item.date,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          approve ? 'Setujui Pengajuan?' : 'Tolak Pengajuan?',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              approve
                  ? 'Menyetujui akan mengubah seluruh jadwal ${item.studentName} hari ini menjadi $targetStatusText.'
                  : 'Menolak akan mencatat ${item.studentName} Alpha 1 hari penuh.',
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            if (hasExistingManual) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.statusIzinBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.statusIzin.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: AppColors.statusIzin,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Siswa ini sudah memiliki data absensi manual pada tanggal ini yang akan ditimpa',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statusIzin,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: approve
                  ? AppColors.statusHadir
                  : AppColors.statusAlpha,
              foregroundColor: AppColors.textWhite,
              minimumSize: const Size(96, 40),
            ),
            child: Text(approve ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _processingRequestId = item.id);

    try {
      await _repo.reviewLeaveRequest(
        role: widget.activeRole,
        requestId: item.id,
        approve: approve,
        expectedVersion: item.version,
      );
      if (!mounted) return;
      setState(() => _processingRequestId = null);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: approve
                ? AppColors.statusHadir
                : AppColors.statusAlpha,
            content: Text(
              approve
                  ? 'Pengajuan ${item.studentName} disetujui.'
                  : 'Pengajuan ${item.studentName} ditolak.',
            ),
          ),
        );
      await _loadRequests(showSpinner: false);
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() => _processingRequestId = null);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text(e.message),
          ),
        );
      await _loadRequests(showSpinner: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canApproveLeaveRequests(widget.activeRole)) {
      return const AppUnauthorizedView(requiredRoleLabel: 'Wali Kelas');
    }

    final draftCount = _countByStatus(LeaveRequestStatus.draft);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Persetujuan Izin / Sakit'),
        actions: [
          if (draftCount > 0)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.statusIzinBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '$draftCount Draft',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.statusIzin,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat pengajuan kelas...')
            : _error != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(message: _error!, onRetry: _loadRequests),
              )
            : Column(
                children: [
                  _buildHeaderAndFilters(),
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.brandPrimary,
                      onRefresh: () => _loadRequests(showSpinner: false),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          ClassLeaveWidget(
                            activeRole: widget.activeRole,
                            repository: _repo,
                          ),
                          const SizedBox(height: 16),
                          if (_filteredRequests.isEmpty)
                            const AppEmptyView(
                              icon: Icons.inbox_outlined,
                              title:
                                  'Tidak ada pengajuan yang menunggu ditinjau',
                              subtitle:
                                  'Belum ada pengajuan izin atau sakit untuk filter yang dipilih.',
                            )
                          else
                            ..._filteredRequests.map(_buildRequestCard),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildHeaderAndFilters() {
    return Container(
      width: double.infinity,
      color: AppColors.backgroundWhite,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tinjau Pengajuan Izin/Sakit • Kelas ${_repo.currentClassName}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip(
                  filter: LeaveApprovalFilter.semua,
                  label: 'Semua (${_requests.length})',
                ),
                const SizedBox(width: 8),
                _filterChip(
                  filter: LeaveApprovalFilter.draft,
                  label: 'Draft (${_countByStatus(LeaveRequestStatus.draft)})',
                ),
                const SizedBox(width: 8),
                _filterChip(
                  filter: LeaveApprovalFilter.disetujui,
                  label:
                      'Disetujui (${_countByStatus(LeaveRequestStatus.disetujui)})',
                ),
                const SizedBox(width: 8),
                _filterChip(
                  filter: LeaveApprovalFilter.ditolak,
                  label:
                      'Ditolak (${_countByStatus(LeaveRequestStatus.ditolak)})',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required LeaveApprovalFilter filter,
    required String label,
  }) {
    final selected = _activeFilter == filter;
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
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.textWhite : AppColors.textSecondary,
      ),
      onSelected: (_) => setState(() => _activeFilter = filter),
    );
  }

  Widget _buildRequestCard(LeaveRequestItem item) {
    final isDraft = item.status == LeaveRequestStatus.draft;
    final isProcessingThis = _processingRequestId == item.id;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 14),
      borderColor: isDraft
          ? AppColors.statusIzin.withValues(alpha: 0.45)
          : AppColors.borderPrimary,
      padding: const EdgeInsets.all(16),
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LeaveApprovalDetailPage(
              requestId: item.id,
              activeRole: widget.activeRole,
              repository: _repo,
            ),
          ),
        );
        if (mounted) _loadRequests(showSpinner: false);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isDraft)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: const BoxDecoration(
                              color: AppColors.statusIzin,
                              shape: BoxShape.circle,
                            ),
                          ),
                        Expanded(
                          child: Text(
                            item.studentName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item.type.label} • ${AttendanceDateUtils.formatShortDate(item.date)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppStatusBadge(
                label: item.status.label,
                statusKey: item.status.statusKey,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          // Desain Epic 5 Halaman 8: Pratinjau bukti langsung sebagai thumbnail di kartu (tap untuk perbesar)
          AppAttachmentPreview(attachment: item.attachment, height: 120),
          if (isDraft) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessingThis
                        ? null
                        : () => _confirmAndReviewFromCard(item, approve: false),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.statusAlpha,
                      side: const BorderSide(color: AppColors.statusAlpha),
                      minimumSize: const Size(0, 40),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isProcessingThis
                        ? null
                        : () => _confirmAndReviewFromCard(item, approve: true),
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.statusHadir,
                      foregroundColor: AppColors.textWhite,
                      minimumSize: const Size(0, 40),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
