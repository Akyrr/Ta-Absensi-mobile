import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';

Future<StudentScheduleAttendanceRow?> showEditAttendanceModal({
  required BuildContext context,
  required StudentScheduleAttendanceRow row,
  required UserRole? activeRole,
  required StudentAttendanceRepository repository,
}) {
  return showModalBottomSheet<StudentScheduleAttendanceRow>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: EditAttendanceModal(
        row: row,
        activeRole: activeRole,
        repository: repository,
      ),
    ),
  );
}

class EditAttendanceModal extends StatefulWidget {
  final StudentScheduleAttendanceRow row;
  final UserRole? activeRole;
  final StudentAttendanceRepository repository;

  const EditAttendanceModal({
    super.key,
    required this.row,
    required this.activeRole,
    required this.repository,
  });

  @override
  State<EditAttendanceModal> createState() => _EditAttendanceModalState();
}

class _EditAttendanceModalState extends State<EditAttendanceModal> {
  late StudentAttendanceStatus _selectedStatus;
  late final TextEditingController _noteController;
  bool _isSaving = false;
  String? _errorCode;
  String? _errorMessage;

  bool get _isGuruPastDayLocked {
    if (widget.activeRole != UserRole.guruMataPelajaran) return false;
    final today = AttendanceDateUtils.dateOnly(
      widget.repository.currentServerTime(),
    );
    return AttendanceDateUtils.dateOnly(widget.row.date) != today;
  }

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.row.status;
    _noteController = TextEditingController(text: widget.row.note ?? '');
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || _isGuruPastDayLocked) return;
    setState(() {
      _isSaving = true;
      _errorCode = null;
      _errorMessage = null;
    });

    try {
      final updated = await widget.repository.updateStudentAttendanceRow(
        role: widget.activeRole,
        attendanceRowId: widget.row.id,
        newStatus: _selectedStatus,
        expectedUpdatedAt: widget.row.updatedAt,
        note: _noteController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorCode = e.code;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorCode = 'UNKNOWN';
        _errorMessage = 'Gagal menyimpan perubahan absensi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final dateStr = AttendanceDateUtils.formatShortDate(row.date);

    if (_errorCode == 'ATTENDANCE_NOT_FOUND') {
      return Container(
        decoration: const BoxDecoration(
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.all(24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.find_in_page_outlined,
                size: 44,
                color: AppColors.statusAlpha,
              ),
              const SizedBox(height: 12),
              const Text(
                'Data absensi tidak ditemukan',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              AppPrimaryButton(
                label: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      );
    }

    final isStaleError = _errorCode == 'STALE_DATA';

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderPrimary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ubah Absensi — ${row.studentName}, $dateStr, ${row.periodLabel}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_isGuruPastDayLocked) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.statusIzinBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.statusIzin.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.lock_clock_outlined,
                        color: AppColors.statusIzin,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Hanya dapat diubah pada hari yang sama',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.statusIzin,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isStaleError
                        ? AppColors.statusIzinBg
                        : AppColors.statusAlphaBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          (isStaleError
                                  ? AppColors.statusIzin
                                  : AppColors.statusAlpha)
                              .withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isStaleError
                            ? Icons.sync_problem_rounded
                            : Icons.error_outline_rounded,
                        color: isStaleError
                            ? AppColors.statusIzin
                            : AppColors.statusAlpha,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isStaleError
                              ? 'Data telah diubah pihak lain, muat ulang halaman'
                              : _errorMessage!,
                          style: TextStyle(
                            fontSize: 12,
                            color: isStaleError
                                ? AppColors.statusIzin
                                : AppColors.statusAlpha,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderPrimary),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.subjectName,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NISN ${row.studentNisn} • ${row.className} • ${row.timeRange}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Sebelumnya: ${row.status.label}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AppStatusBadge(
                          label: row.status.label,
                          statusKey: row.status.statusKey,
                          compact: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const AppInputLabel(
                'Pilih Status Kehadiran Baru',
                requiredField: true,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: StudentAttendanceStatus.values.map((status) {
                  final selected = _selectedStatus == status;
                  final style = AppStatusStyle.forAttendanceCode(
                    status.statusKey,
                  );
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: selected,
                    showCheckmark: true,
                    checkmarkColor: AppColors.textWhite,
                    selectedColor: style.foreground,
                    backgroundColor: style.background,
                    side: BorderSide(
                      color: selected
                          ? style.foreground
                          : style.foreground.withValues(alpha: 0.3),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.textWhite : style.foreground,
                    ),
                    onSelected: (_isSaving || _isGuruPastDayLocked)
                        ? null
                        : (_) => setState(() => _selectedStatus = status),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const AppInputLabel('Catatan Koreksi (Opsional)'),
              TextFormField(
                controller: _noteController,
                enabled: !_isSaving && !_isGuruPastDayLocked,
                maxLines: 2,
                maxLength: 180,
                decoration: AppInputDecoration.standard(
                  hint: 'Contoh: Dikonfirmasi lewat telepon orang tua',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Batal',
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppPrimaryButton(
                      label: _isSaving ? 'Menyimpan...' : 'Simpan',
                      icon: Icons.check_rounded,
                      isLoading: _isSaving,
                      onPressed: (_isSaving || _isGuruPastDayLocked)
                          ? null
                          : _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
