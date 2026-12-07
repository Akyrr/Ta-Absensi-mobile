import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../leave_approval/pages/leave_approval_detail_page.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

/// F5.9 — Widget Izin / Sakit Sekelas.
/// Menampilkan ringkasan pengajuan izin/sakit teman satu kelas pada hari ini
/// TANPA menampilkan keterangan maupun bukti foto/URL.
class ClassLeaveWidget extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const ClassLeaveWidget({
    super.key,
    required this.activeRole,
    this.repository,
  });

  @override
  State<ClassLeaveWidget> createState() => _ClassLeaveWidgetState();
}

class _ClassLeaveWidgetState extends State<ClassLeaveWidget> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  String? _error;
  List<ClassLeaveSummaryItem> _items = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _repo.addListener(_onRepoChanged);
    _loadSummaries();
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepoChanged);
    super.dispose();
  }

  void _onRepoChanged() {
    if (mounted) _loadSummaries(showSpinner: false);
  }

  Future<void> _loadSummaries({bool showSpinner = true}) async {
    if (!RoleAccessHelper.canViewClassLeaveWidget(widget.activeRole)) {
      return;
    }

    if (showSpinner) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final list = await _repo.getTodayClassLeaveSummaries(
        role: widget.activeRole,
      );
      if (!mounted) return;
      setState(() {
        _items = list;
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
        _error = 'Gagal memuat ringkasan izin/sakit sekelas.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openReviewIfAllowed(ClassLeaveSummaryItem item) async {
    final isWaliKelas = RoleAccessHelper.canApproveLeaveRequests(
      widget.activeRole,
    );
    if (!isWaliKelas || item.status != LeaveRequestStatus.draft) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LeaveApprovalDetailPage(
          requestId: item.id,
          activeRole: widget.activeRole,
          repository: _repo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canViewClassLeaveWidget(widget.activeRole)) {
      return const SizedBox.shrink();
    }

    final isWaliKelas = RoleAccessHelper.canApproveLeaveRequests(
      widget.activeRole,
    );
    final todayStr = AttendanceDateUtils.formatShortDate(
      _repo.currentServerTime(),
    );

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  size: 20,
                  color: AppColors.brandPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Izin / Sakit Sekelas Hari Ini',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${_repo.currentClassName} • $todayStr',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!_isLoading && _error == null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_items.length} siswa',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ),
            )
          else if (_error != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.statusAlpha,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _loadSummaries,
                  child: const Text('Muat Ulang'),
                ),
              ],
            )
          else if (_items.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: AppColors.statusHadir,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tidak ada pengajuan izin/sakit hari ini',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Column(
              children: [
                ..._items.map((item) {
                  final canReview =
                      isWaliKelas && item.status == LeaveRequestStatus.draft;
                  return InkWell(
                    onTap: canReview ? () => _openReviewIfAllowed(item) : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: canReview
                              ? AppColors.statusIzin.withValues(alpha: 0.35)
                              : AppColors.borderPrimary.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: AppColors.backgroundWhite,
                            child: Text(
                              item.studentName.isNotEmpty
                                  ? item.studentName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.studentName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  item.type.label,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textTertiary,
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
                          if (canReview) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.brandSecondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
                if (isWaliKelas &&
                    _items.any((e) => e.status == LeaveRequestStatus.draft))
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text(
                        'Ketuk pengajuan berstatus Draft untuk meninjau.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
