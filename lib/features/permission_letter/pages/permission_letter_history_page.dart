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

class PermissionLetterHistoryPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const PermissionLetterHistoryPage({
    super.key,
    this.activeRole,
    this.repository,
  });

  @override
  State<PermissionLetterHistoryPage> createState() =>
      _PermissionLetterHistoryPageState();
}

class _PermissionLetterHistoryPageState
    extends State<PermissionLetterHistoryPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  String? _error;
  List<PermissionLetterRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    if (RoleAccessHelper.canViewPermissionLetters(widget.activeRole)) {
      _loadLetters();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadLetters() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await _repo.getPermissionLetters(role: widget.activeRole);
      if (!mounted) return;
      setState(() {
        _records = list;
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
        _error = 'Gagal memuat riwayat surat.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canViewPermissionLetters(widget.activeRole)) {
      return const AppUnauthorizedView(
        requiredRoleLabel: 'Siswa Inti / Wali Kelas / Guru',
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(title: const Text('Surat yang Diunggah')),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat riwayat surat...')
            : _error != null
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(message: _error!, onRetry: _loadLetters),
              )
            : _records.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: AppEmptyView(
                  icon: Icons.description_outlined,
                  title: 'Belum ada surat yang diunggah',
                  subtitle:
                      'Surat Pulang Tatib atau Dispensasi yang diunggah akan muncul di sini.',
                ),
              )
            : RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: _loadLetters,
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _records.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final record = _records[index];
                    final isDispensasi =
                        record.type == PermissionLetterType.dispensasi;
                    return AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isDispensasi
                                      ? AppColors.statusDispensasiBg
                                      : AppColors.statusIzinBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  isDispensasi
                                      ? Icons.workspace_premium_outlined
                                      : Icons.exit_to_app_rounded,
                                  color: isDispensasi
                                      ? AppColors.statusDispensasi
                                      : AppColors.statusIzin,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      record.targetStudentName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'NISN ${record.targetStudentNisn} • ${record.className}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              AppStatusBadge(
                                label: isDispensasi
                                    ? 'Dispensasi'
                                    : 'Pulang Tatib',
                                statusKey: isDispensasi ? 'dispensasi' : 'izin',
                                compact: true,
                              ),
                            ],
                          ),
                          if (record.note != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              record.note!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          AppAttachmentPreview(
                            attachment: record.attachment,
                            height: 130,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Diunggah oleh ${record.uploadedByName} • ${AttendanceDateUtils.formatDateTime(record.uploadedAt)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
