import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../attendance_history/pages/class_attendance_page.dart';
import '../../kehadiran_guru/pages/scan_qr_page.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../widgets/shared_attendance_checklist_form.dart';

class AttendanceChecklistPage extends StatefulWidget {
  final String scheduleId;
  final UserRole? activeRole;
  final bool isFallbackMode;
  final StudentAttendanceRepository? repository;

  const AttendanceChecklistPage({
    super.key,
    required this.scheduleId,
    required this.activeRole,
    this.isFallbackMode = false,
    this.repository,
  });

  @override
  State<AttendanceChecklistPage> createState() =>
      _AttendanceChecklistPageState();
}

class _AttendanceChecklistPageState extends State<AttendanceChecklistPage> {
  late final StudentAttendanceRepository _repo;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _highlightUnassignedErrors = false;
  String? _errorCode;
  String? _errorMessage;
  ScheduleChecklistFormData? _formData;
  final Map<String, StudentAttendanceStatus?> _selectedStatuses = {};

  bool get _hasAccess => widget.isFallbackMode
      ? RoleAccessHelper.canInputFallbackChecklist(widget.activeRole)
      : RoleAccessHelper.canInputTeacherChecklist(widget.activeRole);

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    if (_hasAccess) {
      _loadForm();
    } else {
      _isLoading = false;
    }
  }

  Future<void> _loadForm() async {
    setState(() {
      _isLoading = true;
      _errorCode = null;
      _errorMessage = null;
      _highlightUnassignedErrors = false;
    });

    try {
      final data = await _repo.getScheduleChecklistForm(
        role: widget.activeRole,
        scheduleId: widget.scheduleId,
        isFallbackMode: widget.isFallbackMode,
      );
      if (!mounted) return;
      _selectedStatuses.clear();
      for (final student in data.students) {
        _selectedStatuses[student.studentId] = student.initialStatus;
      }
      setState(() {
        _formData = data;
        _isLoading = false;
      });
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCode = e.code;
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorCode = 'UNKNOWN';
        _errorMessage = 'Gagal memuat form ceklis absensi.';
        _isLoading = false;
      });
    }
  }

  void _selectAllPresent() {
    final data = _formData;
    if (data == null || _isSubmitting) return;
    setState(() {
      _highlightUnassignedErrors = false;
      for (final student in data.students) {
        _selectedStatuses[student.studentId] = StudentAttendanceStatus.hadir;
      }
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.statusHadir,
          duration: const Duration(seconds: 2),
          content: Text(
            'Seluruh ${data.students.length} siswa ditandai Hadir. Anda masih dapat mengubah siswa tertentu.',
          ),
        ),
      );
  }

  Future<void> _submitForm() async {
    final data = _formData;
    if (data == null || _isSubmitting) return;

    final missingCount = data.students
        .where((s) => _selectedStatuses[s.studentId] == null)
        .length;
    if (missingCount > 0) {
      setState(() {
        _highlightUnassignedErrors = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text('Seluruh siswa harus memiliki status kehadiran'),
          ),
        );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final summary = await _repo.submitScheduleChecklist(
        role: widget.activeRole,
        scheduleId: widget.scheduleId,
        isFallbackMode: widget.isFallbackMode,
        statusesByStudentId: Map<String, StudentAttendanceStatus?>.from(
          _selectedStatuses,
        ),
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      final sourceCode = widget.isFallbackMode
          ? AttendanceRecordSource.fallbackWaliKelas.code
          : AttendanceRecordSource.ceklisGuru.code;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.backgroundWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.statusHadir),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Absensi Berhasil Disimpan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${data.schedule.subjectName} (${data.schedule.className})',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hadir: ${summary[StudentAttendanceStatus.hadir] ?? 0} • '
                'Izin: ${summary[StudentAttendanceStatus.izin] ?? 0} • '
                'Sakit: ${summary[StudentAttendanceStatus.sakit] ?? 0} • '
                'Alpha: ${summary[StudentAttendanceStatus.alpha] ?? 0} • '
                'Dispensasi: ${summary[StudentAttendanceStatus.dispensasi] ?? 0}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sumber pencatatan: $sourceCode',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Selesai'),
            ),
          ],
        ),
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text(e.message),
          ),
        );

      // Desain Epic 5 Halaman 1 & 2: bila jadwal ternyata sudah tercatat atau
      // guru pengganti baru scan QR (race condition), arahkan ke Halaman Absensi Kelas
      if (e.code == 'ATTENDANCE_ALREADY_RECORDED' ||
          (widget.isFallbackMode &&
              e.code == 'ATTENDANCE_FORM_NOT_AVAILABLE')) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ClassAttendancePage(
              activeRole: widget.activeRole,
              initialScheduleId: widget.scheduleId,
              repository: _repo,
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text('Terjadi kesalahan saat menyimpan absensi.'),
          ),
        );
    }
  }

  String _buildAppBarTitle() {
    final sch = _formData?.schedule;
    if (sch == null) {
      return widget.isFallbackMode
          ? 'Absen Sekarang (Mode Fallback)'
          : 'Form Ceklis Absensi';
    }
    final prefix = widget.isFallbackMode ? 'Absen Sekarang' : 'Absensi';
    return '$prefix — ${sch.className}, ${sch.subjectName}, ${sch.periodLabel}';
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasAccess || _errorCode == 'FORBIDDEN') {
      return AppUnauthorizedView(
        requiredRoleLabel: widget.isFallbackMode
            ? 'Wali Kelas'
            : 'Guru Mata Pelajaran',
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: Text(
          _buildAppBarTitle(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat daftar siswa kelas...')
            : _errorMessage != null || _formData == null
            ? _buildFormNotAvailableState()
            : SharedAttendanceChecklistForm(
                schedule: _formData!.schedule,
                students: _formData!.students,
                selectedStatuses: _selectedStatuses,
                isFallbackMode: widget.isFallbackMode,
                isSubmitting: _isSubmitting,
                highlightUnassignedErrors: _highlightUnassignedErrors,
                onSelectAllPresent: _selectAllPresent,
                onStatusChanged: (studentId, status) {
                  setState(() {
                    _selectedStatuses[studentId] = status;
                  });
                },
                onSubmit: _submitForm,
              ),
      ),
    );
  }

  /// Prinsip 5 Desain Epic 5: State Khusus "Form Belum Dapat Diakses" (Layar Penuh).
  Widget _buildFormNotAvailableState() {
    final isAlreadyRecorded = _errorCode == 'ATTENDANCE_ALREADY_RECORDED';
    final isUnconfirmedTeacher =
        !widget.isFallbackMode && _errorCode == 'ATTENDANCE_FORM_NOT_AVAILABLE';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: isAlreadyRecorded
                      ? AppColors.statusHadirBg
                      : AppColors.statusIzinBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isAlreadyRecorded
                      ? Icons.task_alt_rounded
                      : Icons.qr_code_scanner_rounded,
                  size: 30,
                  color: isAlreadyRecorded
                      ? AppColors.statusHadir
                      : AppColors.statusIzin,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isAlreadyRecorded
                    ? 'Absensi Jadwal Ini Sudah Tercatat'
                    : 'Form Absensi Belum Dapat Diakses',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isUnconfirmedTeacher
                    ? 'Form absensi belum dapat diakses. Konfirmasi kehadiran Anda terlebih dahulu lewat scan QR.'
                    : (_errorMessage ?? 'Form belum dapat diakses saat ini.'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              if (isAlreadyRecorded)
                AppPrimaryButton(
                  label: 'Buka Halaman Absensi Kelas (Fitur Ubah)',
                  icon: Icons.edit_note_rounded,
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ClassAttendancePage(
                          activeRole: widget.activeRole,
                          initialScheduleId: widget.scheduleId,
                          repository: _repo,
                        ),
                      ),
                    );
                  },
                )
              else if (isUnconfirmedTeacher) ...[
                AppPrimaryButton(
                  label: 'Ke Halaman Scan QR (Epic 6)',
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ScanQrPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                AppSecondaryButton(
                  label: 'Simulasi Konfirmasi QR Hadir & Buka Form',
                  icon: Icons.verified_outlined,
                  onPressed: () {
                    _repo.simulateTeacherConfirmation(
                      scheduleId: widget.scheduleId,
                      status: TeacherConfirmationStatus.hadir,
                    );
                    _loadForm();
                  },
                ),
              ] else
                AppPrimaryButton(
                  label: 'Kembali',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
