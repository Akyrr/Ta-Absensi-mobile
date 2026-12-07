import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

class LeaveApprovalDetailPage extends StatefulWidget {
  final String requestId;
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const LeaveApprovalDetailPage({
    super.key,
    required this.requestId,
    this.activeRole,
    this.repository,
  });

  @override
  State<LeaveApprovalDetailPage> createState() =>
      _LeaveApprovalDetailPageState();
}

class _LeaveApprovalDetailPageState extends State<LeaveApprovalDetailPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  bool _isProcessing = false;
  String? _errorMessage;
  LeaveRequestItem? _item;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    if (RoleAccessHelper.canApproveLeaveRequests(widget.activeRole)) {
      _loadDetail();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final detail = await _repo.getLeaveRequestDetail(
        role: widget.activeRole,
        requestId: widget.requestId,
      );
      if (!mounted) return;
      setState(() {
        _item = detail;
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
        _errorMessage = 'Gagal memuat detail pengajuan.';
        _isLoading = false;
      });
    }
  }

  Future<void> _confirmAndProcess({required bool approve}) async {
    final current = _item;
    if (current == null ||
        current.status != LeaveRequestStatus.draft ||
        _isProcessing) {
      return;
    }

    final targetStatusText = approve
        ? current.type.targetAttendanceStatus.label
        : 'Alpha';
    final hasExistingManual = _repo.hasManualAttendanceOnDate(
      studentId: current.studentId,
      date: current.date,
    );
    final manualWarning = hasExistingManual
        ? '\n\nPerhatian (Edge Case E1): Siswa ini sudah memiliki data absensi pada tanggal tersebut. Keputusan ini akan menimpa seluruh jadwal hari itu menjadi $targetStatusText.'
        : '';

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
        content: Text(
          approve
              ? 'Status pengajuan ${current.studentName} akan diubah menjadi Disetujui, dan seluruh jadwal pada ${AttendanceDateUtils.formatShortDate(current.date)} otomatis menjadi $targetStatusText.$manualWarning'
              : 'Status pengajuan ${current.studentName} akan diubah menjadi Ditolak, dan seluruh jadwal pada ${AttendanceDateUtils.formatShortDate(current.date)} otomatis menjadi $targetStatusText.$manualWarning',
          style: const TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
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
            child: Text(approve ? 'Ya, Setujui' : 'Ya, Tolak'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isProcessing = true);

    try {
      final updated = await _repo.reviewLeaveRequest(
        role: widget.activeRole,
        requestId: current.id,
        approve: approve,
        expectedVersion: current.version,
      );
      if (!mounted) return;
      setState(() {
        _item = updated;
        _isProcessing = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: approve
                ? AppColors.statusHadir
                : AppColors.statusAlpha,
            content: Text(
              approve
                  ? 'Pengajuan disetujui. Jadwal tanggal tersebut diubah menjadi $targetStatusText.'
                  : 'Pengajuan ditolak. Jadwal tanggal tersebut diubah menjadi Alpha.',
            ),
          ),
        );
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text(e.message),
          ),
        );
      await _loadDetail();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text('Terjadi kesalahan saat memproses pengajuan.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canApproveLeaveRequests(widget.activeRole)) {
      return const AppUnauthorizedView(requiredRoleLabel: 'Wali Kelas');
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(title: const Text('Detail Pengajuan Izin / Sakit')),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat detail pengajuan...')
            : _errorMessage != null || _item == null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(
                  message: _errorMessage ?? 'Data pengajuan tidak tersedia.',
                  onRetry: _loadDetail,
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildStudentIdentityCard(_item!),
                  const SizedBox(height: 14),
                  _buildRequestContentCard(_item!),
                  const SizedBox(height: 14),
                  _buildAttachmentCard(_item!),
                  const SizedBox(height: 20),
                  _buildActionSection(_item!),
                ],
              ),
      ),
    );
  }

  Widget _buildStudentIdentityCard(LeaveRequestItem item) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.brandPrimary,
            child: Text(
              item.studentName.isNotEmpty
                  ? item.studentName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textWhite,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.studentName,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'NISN ${item.studentNisn} • ${item.className}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppStatusBadge(
            label: item.status.label,
            statusKey: item.status.statusKey,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestContentCard(LeaveRequestItem item) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Pengajuan',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _InfoRow(label: 'Jenis Pengajuan', value: item.type.label),
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Tanggal Izin/Sakit',
            value: AttendanceDateUtils.formatFullDate(item.date),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            label: 'Dikirim Pada',
            value: AttendanceDateUtils.formatDateTime(item.submittedAt),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Keterangan Siswa',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.reason,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentCard(LeaveRequestItem item) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bukti Lampiran',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ketuk pratinjau untuk memperbesar dokumen atau foto bukti.',
            style: TextStyle(fontSize: 11.5, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 12),
          AppAttachmentPreview(
            attachment: item.attachment,
            caption: 'Bukti ${item.type.label} — ${item.studentName}',
            height: 200,
          ),
        ],
      ),
    );
  }

  Widget _buildActionSection(LeaveRequestItem item) {
    if (item.status != LeaveRequestStatus.draft) {
      final isApproved = item.status == LeaveRequestStatus.disetujui;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isApproved ? AppColors.statusHadirBg : AppColors.statusAlphaBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: (isApproved ? AppColors.statusHadir : AppColors.statusAlpha)
                .withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isApproved ? Icons.task_alt_rounded : Icons.cancel_outlined,
              color: isApproved ? AppColors.statusHadir : AppColors.statusAlpha,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengajuan Sudah ${item.status.label}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isApproved
                          ? AppColors.statusHadir
                          : AppColors.statusAlpha,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pengajuan yang sudah diproses${item.reviewedBy != null ? ' oleh ${item.reviewedBy}' : ''} tidak dapat disetujui atau ditolak kembali.',
                    style: const TextStyle(
                      fontSize: 12,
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

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppPrimaryButton(
                label: _isProcessing ? 'Memproses...' : 'Tolak',
                icon: Icons.close_rounded,
                backgroundColor: AppColors.statusAlpha,
                isLoading: _isProcessing,
                onPressed: _isProcessing
                    ? null
                    : () => _confirmAndProcess(approve: false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppPrimaryButton(
                label: _isProcessing ? 'Memproses...' : 'Setujui',
                icon: Icons.check_rounded,
                backgroundColor: AppColors.statusHadir,
                isLoading: _isProcessing,
                onPressed: _isProcessing
                    ? null
                    : () => _confirmAndProcess(approve: true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 128,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
