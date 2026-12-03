import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/app_status_badge.dart';
import '../../student_attendance/data/attendance_repository_provider.dart';
import '../../student_attendance/data/student_attendance_repository.dart';
import '../../student_attendance/models/student_attendance_models.dart';
import '../../student_attendance/utils/attachment_picker_helper.dart';
import '../../student_attendance/utils/attendance_date_utils.dart';
import '../widgets/leave_cutoff_banner.dart';
import '../widgets/leave_history_list.dart';
import 'my_leave_status_page.dart';

class LeaveRequestPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const LeaveRequestPage({super.key, this.activeRole, this.repository});

  @override
  State<LeaveRequestPage> createState() => _LeaveRequestPageState();
}

class _LeaveRequestPageState extends State<LeaveRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  late final StudentAttendanceRepository _repo;
  Timer? _countdownTimer;

  LeaveRequestType _selectedType = LeaveRequestType.izinTidakMasuk;
  AttachmentFileData? _selectedAttachment;

  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _loadError;
  String? _attachmentError;
  String? _submitBannerError;
  List<LeaveRequestItem> _history = [];

  Duration _remainingToCutoff = Duration.zero;
  bool _isCutoffPassed = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    _recalculateCountdown();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _recalculateCountdown(),
    );

    if (RoleAccessHelper.canSubmitLeaveRequest(widget.activeRole)) {
      _loadHistory();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _reasonController.dispose();
    super.dispose();
  }

  void _recalculateCountdown() {
    final now = _repo.currentServerTime();
    final cutoff = DateTime(
      now.year,
      now.month,
      now.day,
      StudentAttendanceRepository.leaveCutoffHour,
      StudentAttendanceRepository.leaveCutoffMinute,
    );
    final diff = cutoff.difference(now);
    final expired = !now.isBefore(cutoff);

    if (mounted) {
      setState(() {
        _remainingToCutoff = expired ? Duration.zero : diff;
        _isCutoffPassed = expired;
      });
    } else {
      _remainingToCutoff = expired ? Duration.zero : diff;
      _isCutoffPassed = expired;
    }
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final list = await _repo.getMyLeaveRequests(role: widget.activeRole);
      if (!mounted) return;
      setState(() {
        _history = list;
        _isLoading = false;
      });
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Gagal memuat riwayat pengajuan izin/sakit.';
        _isLoading = false;
      });
    }
  }

  LeaveRequestItem? get _todayActiveDraft {
    final today = AttendanceDateUtils.dateOnly(_repo.currentServerTime());
    for (final item in _history) {
      if (item.date == today && item.status == LeaveRequestStatus.draft) {
        return item;
      }
    }
    return null;
  }

  void _openStatusPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            MyLeaveStatusPage(activeRole: widget.activeRole, repository: _repo),
      ),
    );
  }

  Future<void> _pickFromCamera() async {
    final res = await AttachmentPickerHelper.pickFromCamera();
    if (!mounted || res.cancelled) return;
    setState(() {
      if (res.errorMessage != null) {
        _attachmentError =
            'Format atau ukuran file tidak valid (maks 5MB, gambar/PDF)';
      } else {
        _selectedAttachment = res.file;
        _attachmentError = null;
      }
    });
  }

  Future<void> _pickDocument() async {
    final res = await AttachmentPickerHelper.pickImageOrPdf();
    if (!mounted || res.cancelled) return;
    setState(() {
      if (res.errorMessage != null) {
        _attachmentError =
            'Format atau ukuran file tidak valid (maks 5MB, gambar/PDF)';
      } else {
        _selectedAttachment = res.file;
        _attachmentError = null;
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_isSubmitting) return;

    final validForm = _formKey.currentState?.validate() ?? false;
    if (_selectedAttachment == null) {
      setState(() {
        _attachmentError = 'Lengkapi keterangan dan bukti terlebih dahulu';
      });
    }
    if (!validForm || _selectedAttachment == null) return;

    setState(() {
      _isSubmitting = true;
      _attachmentError = null;
      _submitBannerError = null;
    });

    try {
      await _repo.submitLeaveRequest(
        role: widget.activeRole,
        type: _selectedType,
        reason: _reasonController.text.trim(),
        attachment: _selectedAttachment!,
      );
      if (!mounted) return;

      _reasonController.clear();
      setState(() {
        _selectedAttachment = null;
        _isSubmitting = false;
      });

      await _loadHistory();
      if (!mounted) return;

      // Desain Epic 5 Halaman 6: Setelah berhasil mengajukan, arahkan otomatis ke Halaman Status Pengajuan Saya
      _openStatusPage();
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitBannerError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitBannerError = 'Terjadi kesalahan saat mengirim pengajuan.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canSubmitLeaveRequest(widget.activeRole)) {
      return const AppUnauthorizedView(requiredRoleLabel: 'Siswa / Siswa Inti');
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Ajukan Izin / Sakit'),
        actions: [
          IconButton(
            tooltip: 'Status Pengajuan Saya',
            icon: const Icon(Icons.assignment_turned_in_outlined),
            onPressed: _openStatusPage,
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat form pengajuan...')
            : _loadError != null
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: AppErrorView(
                  message: _loadError!,
                  onRetry: _loadHistory,
                ),
              )
            : RefreshIndicator(
                color: AppColors.brandPrimary,
                onRefresh: _loadHistory,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    LeaveCutoffBanner(
                      remainingToCutoff: _remainingToCutoff,
                      isExpired: _isCutoffPassed,
                    ),
                    const SizedBox(height: 14),
                    if (_todayActiveDraft != null)
                      _buildActiveDraftFullCard(_todayActiveDraft!)
                    else if (_isCutoffPassed)
                      _buildClosedAfterCutoffFullCard()
                    else
                      _buildFormCard(),
                    const SizedBox(height: 24),
                    LeaveHistoryList(items: _history),
                  ],
                ),
              ),
      ),
    );
  }

  /// Desain Epic 5 Halaman 6: Layar penuh pengganti konten bila dibuka setelah pukul 09.00
  /// (tombol "Ajukan" tidak digambar sama sekali).
  Widget _buildClosedAfterCutoffFullCard() {
    return AppCard(
      padding: const EdgeInsets.all(24),
      borderColor: AppColors.statusAlpha.withValues(alpha: 0.4),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.statusAlphaBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_clock_outlined,
              size: 28,
              color: AppColors.statusAlpha,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Pengajuan untuk hari ini sudah ditutup (batas pukul 09.00)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Batas Waktu Telah Berakhir. Silakan hubungi Wali Kelas secara langsung apabila terdapat keperluan darurat.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          AppSecondaryButton(
            label: 'Lihat Status Pengajuan Saya',
            icon: Icons.assignment_outlined,
            onPressed: _openStatusPage,
          ),
        ],
      ),
    );
  }

  /// Desain Epic 5 Halaman 6: Pengganti konten bila sudah ada pengajuan "Draft" aktif hari ini.
  Widget _buildActiveDraftFullCard(LeaveRequestItem draft) {
    return AppCard(
      padding: const EdgeInsets.all(22),
      borderColor: AppColors.statusIzin.withValues(alpha: 0.45),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.statusIzinBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top_rounded,
              size: 28,
              color: AppColors.statusIzin,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Anda sudah memiliki pengajuan yang sedang ditinjau untuk hari ini',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Jenis: ${draft.type.label} • Status: Draft (Menunggu ditinjau Wali Kelas).',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: 'Ke Halaman Status Pengajuan Saya',
            icon: Icons.arrow_forward_rounded,
            onPressed: _openStatusPage,
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Form Pengajuan Hari Ini',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AttendanceDateUtils.formatFullDate(_repo.currentServerTime()),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
            if (_submitBannerError != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.statusAlphaBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.statusAlpha.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  _submitBannerError!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.statusAlpha,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            const AppInputLabel('Jenis Pengajuan', requiredField: true),
            Row(
              children: [
                Expanded(
                  child: _LeaveTypeOptionCard(
                    type: LeaveRequestType.izinTidakMasuk,
                    icon: Icons.event_note_rounded,
                    selected: _selectedType == LeaveRequestType.izinTidakMasuk,
                    enabled: !_isSubmitting,
                    onTap: () => setState(
                      () => _selectedType = LeaveRequestType.izinTidakMasuk,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _LeaveTypeOptionCard(
                    type: LeaveRequestType.izinSakit,
                    icon: Icons.medical_services_outlined,
                    selected: _selectedType == LeaveRequestType.izinSakit,
                    enabled: !_isSubmitting,
                    onTap: () => setState(
                      () => _selectedType = LeaveRequestType.izinSakit,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const AppInputLabel('Keterangan', requiredField: true),
            TextFormField(
              controller: _reasonController,
              enabled: !_isSubmitting,
              maxLines: 3,
              maxLength: 250,
              decoration: AppInputDecoration.standard(
                hint:
                    'Tuliskan alasan izin atau kondisi sakit secara singkat...',
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'Lengkapi keterangan dan bukti terlebih dahulu';
                }
                if (trimmed.length < 5) {
                  return 'Keterangan minimal 5 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const AppInputLabel(
              'Bukti Pendukung (Maks. 5 MB, Gambar/PDF)',
              requiredField: true,
            ),
            if (_selectedAttachment == null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _attachmentError != null
                        ? AppColors.statusAlpha
                        : AppColors.borderPrimary,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.add_a_photo_outlined,
                      size: 32,
                      color: AppColors.brandSecondary,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ambil foto surat/bukti lewat kamera HP atau unggah berkas JPG, PNG, atau PDF',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppPrimaryButton(
                            label: 'Kamera',
                            icon: Icons.camera_alt_outlined,
                            onPressed: _isSubmitting ? null : _pickFromCamera,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppSecondaryButton(
                            label: 'Galeri / File',
                            icon: Icons.upload_file_outlined,
                            onPressed: _isSubmitting ? null : _pickDocument,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else ...[
              AppAttachmentPreview(
                attachment: _selectedAttachment!,
                onReplace: _isSubmitting ? null : _pickFromCamera,
                onRemove: _isSubmitting
                    ? null
                    : () => setState(() => _selectedAttachment = null),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Ambil Ulang Foto',
                      icon: Icons.camera_alt_outlined,
                      onPressed: _isSubmitting ? null : _pickFromCamera,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Ganti Berkas',
                      icon: Icons.folder_open_outlined,
                      onPressed: _isSubmitting ? null : _pickDocument,
                    ),
                  ),
                ],
              ),
            ],
            if (_attachmentError != null) ...[
              const SizedBox(height: 8),
              Text(
                _attachmentError!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.statusAlpha,
                ),
              ),
            ],
            const SizedBox(height: 20),
            AppPrimaryButton(
              label: _isSubmitting ? 'Mengirim Pengajuan...' : 'Ajukan',
              icon: Icons.send_rounded,
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveTypeOptionCard extends StatelessWidget {
  final LeaveRequestType type;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _LeaveTypeOptionCard({
    required this.type,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppStatusStyle.forAttendanceCode(type.statusKey);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? style.background : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? style.foreground : AppColors.borderPrimary,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: selected ? style.foreground : AppColors.brandTertiary,
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: selected
                      ? style.foreground
                      : AppColors.borderSecondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              type.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? style.foreground : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
