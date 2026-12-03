import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/models/student_attendance_models.dart';

/// Komponen Form Ceklis Absensi Bersama (DRY) sesuai Desain Epic 5 Halaman 1 & 2:
/// - F5.1 Input Absensi Siswa oleh Guru (`isFallbackMode = false`)
/// - F5.2 Input Absensi Fallback oleh Wali Kelas (`isFallbackMode = true`)
class SharedAttendanceChecklistForm extends StatelessWidget {
  final TeachingScheduleSession schedule;
  final List<ChecklistStudentRow> students;
  final Map<String, StudentAttendanceStatus?> selectedStatuses;
  final bool isFallbackMode;
  final bool isSubmitting;
  final bool highlightUnassignedErrors;
  final VoidCallback onSelectAllPresent;
  final void Function(String studentId, StudentAttendanceStatus status)
  onStatusChanged;
  final VoidCallback onSubmit;

  const SharedAttendanceChecklistForm({
    super.key,
    required this.schedule,
    required this.students,
    required this.selectedStatuses,
    required this.isFallbackMode,
    required this.isSubmitting,
    this.highlightUnassignedErrors = false,
    required this.onSelectAllPresent,
    required this.onStatusChanged,
    required this.onSubmit,
  });

  int get _assignedCount =>
      students.where((s) => selectedStatuses[s.studentId] != null).length;

  int _countStatus(StudentAttendanceStatus target) =>
      students.where((s) => selectedStatuses[s.studentId] == target).length;

  String _buildCompactCountSummary() {
    final parts = <String>[];
    for (final st in StudentAttendanceStatus.values) {
      final c = _countStatus(st);
      if (c > 0) {
        parts.add('$c ${st.label}');
      }
    }
    if (parts.isEmpty) return 'Belum ada status dipilih';
    return parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final total = students.length;
    final assigned = _assignedCount;
    final unassigned = total - assigned;
    final progress = total > 0 ? assigned / total : 0.0;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            children: [
              if (isFallbackMode)
                _buildFallbackModeBanner()
              else
                _buildTeacherConfirmedBanner(),
              const SizedBox(height: 14),
              _buildScheduleHeaderCard(),
              const SizedBox(height: 14),
              _buildToolbarAndProgressCard(
                assigned: assigned,
                total: total,
                progress: progress,
              ),
              const SizedBox(height: 16),
              ...students.asMap().entries.map((entry) {
                final idx = entry.key;
                final student = entry.value;
                return _StudentChecklistCard(
                  indexNumber: idx + 1,
                  student: student,
                  selectedStatus: selectedStatuses[student.studentId],
                  highlightError:
                      highlightUnassignedErrors &&
                      selectedStatuses[student.studentId] == null,
                  enabled: !isSubmitting,
                  onSelect: (st) => onStatusChanged(student.studentId, st),
                );
              }),
            ],
          ),
        ),
        _buildBottomSubmitBar(
          assigned: assigned,
          total: total,
          unassigned: unassigned,
        ),
      ],
    );
  }

  /// Banner info hijau kecil untuk F5.1 sesuai Desain Epic 5 Halaman 1.
  Widget _buildTeacherConfirmedBanner() {
    final isSubstitute =
        schedule.teacherStatus == TeacherConfirmationStatus.guruPengganti;
    final text = isSubstitute
        ? 'Kehadiran Anda terkonfirmasi sebagai Guru Pengganti'
        : 'Kehadiran Anda terkonfirmasi Hadir';

    return Container(
      key: const Key('teacher_confirmed_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.statusHadirBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.statusHadir.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_rounded,
            color: AppColors.statusHadir,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.statusHadir,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Banner kuning/oranye untuk F5.2 sesuai Desain Epic 5 Halaman 2.
  Widget _buildFallbackModeBanner() {
    return Container(
      key: const Key('fallback_mode_banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.statusIzinBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.statusIzin.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.backgroundWhite,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.statusIzin,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mode Fallback — Guru mata pelajaran tidak hadir dan tidak ada guru pengganti',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.statusIzin,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Diisi oleh Wali Kelas karena guru mapel (${schedule.teacherName}) tidak hadir.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.35,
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

  Widget _buildScheduleHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  schedule.className,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${schedule.periodLabel} (${schedule.timeRange})',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textWhite.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            schedule.subjectName,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 14,
                color: AppColors.textWhite.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Guru Pengampu: ${schedule.teacherName} • ${schedule.roomName}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textWhite.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarAndProgressCard({
    required int assigned,
    required int total,
    required double progress,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status Ditentukan: $assigned dari $total Siswa',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      assigned == total
                          ? 'Seluruh siswa telah memiliki status kehadiran.'
                          : 'Wajib memilih status untuk seluruh siswa.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: assigned == total
                            ? AppColors.statusHadir
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                key: const Key('select_all_hadir_button'),
                onPressed: isSubmitting ? null : onSelectAllPresent,
                icon: const Icon(Icons.done_all_rounded, size: 16),
                label: const Text('Pilih Semua Hadir'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.statusHadir,
                  foregroundColor: AppColors.textWhite,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.backgroundSecondary,
              color: assigned == total
                  ? AppColors.statusHadir
                  : AppColors.brandPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _summaryChip(
                'H: ${_countStatus(StudentAttendanceStatus.hadir)}',
                AppColors.statusHadir,
                AppColors.statusHadirBg,
              ),
              const SizedBox(width: 6),
              _summaryChip(
                'I: ${_countStatus(StudentAttendanceStatus.izin)}',
                AppColors.statusIzin,
                AppColors.statusIzinBg,
              ),
              const SizedBox(width: 6),
              _summaryChip(
                'S: ${_countStatus(StudentAttendanceStatus.sakit)}',
                AppColors.statusSakit,
                AppColors.statusSakitBg,
              ),
              const SizedBox(width: 6),
              _summaryChip(
                'A: ${_countStatus(StudentAttendanceStatus.alpha)}',
                AppColors.statusAlpha,
                AppColors.statusAlphaBg,
              ),
              const SizedBox(width: 6),
              _summaryChip(
                'D: ${_countStatus(StudentAttendanceStatus.dispensasi)}',
                AppColors.statusDispensasi,
                AppColors.statusDispensasiBg,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryChip(String text, Color fg, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSubmitBar({
    required int assigned,
    required int total,
    required int unassigned,
  }) {
    final summaryText = _buildCompactCountSummary();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.backgroundWhite,
        border: Border(top: BorderSide(color: AppColors.borderPrimary)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    unassigned > 0
                        ? Icons.info_outline_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 14,
                    color: unassigned > 0
                        ? AppColors.statusIzin
                        : AppColors.statusHadir,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      unassigned > 0
                          ? '$summaryText • $unassigned siswa belum dipilih'
                          : summaryText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: unassigned > 0
                            ? AppColors.statusIzin
                            : AppColors.statusHadir,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppPrimaryButton(
              label: isSubmitting
                  ? 'Menyimpan Absensi...'
                  : 'Simpan Absensi ($assigned/$total)',
              icon: Icons.save_outlined,
              isLoading: isSubmitting,
              onPressed: isSubmitting ? null : onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentChecklistCard extends StatelessWidget {
  final int indexNumber;
  final ChecklistStudentRow student;
  final StudentAttendanceStatus? selectedStatus;
  final bool highlightError;
  final bool enabled;
  final ValueChanged<StudentAttendanceStatus> onSelect;

  const _StudentChecklistCard({
    required this.indexNumber,
    required this.student,
    required this.selectedStatus,
    required this.highlightError,
    required this.enabled,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isUnassigned = selectedStatus == null;
    final Color borderColor;
    if (highlightError && isUnassigned) {
      borderColor = AppColors.statusAlpha;
    } else if (isUnassigned) {
      borderColor = AppColors.borderSecondary;
    } else {
      borderColor = AppStatusStyle.forAttendanceCode(
        selectedStatus!.statusKey,
      ).foreground.withValues(alpha: 0.4);
    }

    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      borderColor: borderColor,
      backgroundColor: highlightError && isUnassigned
          ? AppColors.statusAlphaBg.withValues(alpha: 0.35)
          : AppColors.backgroundWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.backgroundSecondary,
                child: Text(
                  student.studentName.isNotEmpty
                      ? student.studentName[0].toUpperCase()
                      : '$indexNumber',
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
                      student.studentName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'NISN ${student.nisn}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selectedStatus != null)
                AppStatusBadge(
                  label: selectedStatus!.label,
                  statusKey: selectedStatus!.statusKey,
                  compact: true,
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: highlightError
                        ? AppColors.statusAlphaBg
                        : AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Belum Dipilih',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: highlightError
                          ? AppColors.statusAlpha
                          : AppColors.textTertiary,
                    ),
                  ),
                ),
            ],
          ),
          if (student.isAutoFilledFromApprovedLeave) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.statusIzinBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 13,
                    color: AppColors.statusIzin,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Otomatis dari pengajuan (Form Izin/Sakit disetujui — tetap bisa ditimpa manual)',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.statusIzin,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: StudentAttendanceStatus.values.map((status) {
              final isSelected = selectedStatus == status;
              final style = AppStatusStyle.forAttendanceCode(status.statusKey);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: enabled ? () => onSelect(status) : null,
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? style.foreground
                            : style.background.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? style.foreground
                              : style.foreground.withValues(alpha: 0.25),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            status.shortCode,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppColors.textWhite
                                  : style.foreground,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            status.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.textWhite
                                  : style.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
