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
import 'permission_letter_history_page.dart';

class PermissionLetterPage extends StatefulWidget {
  final UserRole? activeRole;
  final StudentAttendanceRepository? repository;

  const PermissionLetterPage({
    super.key,
    this.activeRole,
    this.repository,
  });

  @override
  State<PermissionLetterPage> createState() => _PermissionLetterPageState();
}

class _PermissionLetterPageState extends State<PermissionLetterPage> {
  final _noteController = TextEditingController();
  late final StudentAttendanceRepository _repo;

  PermissionLetterType _selectedType = PermissionLetterType.pulangTatib;
  List<ClassmateOption> _classmates = [];
  List<PermissionLetterRecord> _uploadedLetters = [];
  String? _selectedStudentId;
  AttachmentFileData? _selectedAttachment;

  bool _isLoading = true;
  bool _isUploading = false;
  String? _loadError;
  String? _attachmentError;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? AttendanceRepositoryProvider.instance;
    if (RoleAccessHelper.canUploadPermissionLetter(widget.activeRole)) {
      _loadClassmates();
    } else {
      _isLoading = false;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadClassmates() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final list = await _repo.getClassmatesForPermissionLetter(
        role: widget.activeRole,
      );
      final letters = await _repo.getPermissionLetters(
        role: widget.activeRole,
      );
      if (!mounted) return;
      setState(() {
        _classmates = list;
        _uploadedLetters = letters;
        _selectedStudentId = list.isNotEmpty ? list.first.studentId : null;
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
        _loadError = 'Gagal memuat daftar siswa kelas.';
        _isLoading = false;
      });
    }
  }

  Future<void> _pickFromCamera() async {
    final res = await AttachmentPickerHelper.pickFromCamera();
    if (!mounted || res.cancelled) return;
    setState(() {
      if (res.errorMessage != null) {
        _attachmentError = res.errorMessage;
      } else {
        _selectedAttachment = res.file;
        _attachmentError = null;
      }
    });
  }

  Future<void> _pickFile() async {
    final res = await AttachmentPickerHelper.pickImageOrPdf();
    if (!mounted || res.cancelled) return;
    setState(() {
      if (res.errorMessage != null) {
        _attachmentError = res.errorMessage;
      } else {
        _selectedAttachment = res.file;
        _attachmentError = null;
      }
    });
  }

  Future<void> _upload() async {
    FocusScope.of(context).unfocus();
    if (_isUploading) return;

    if (_selectedStudentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.statusAlpha,
          content: Text('Pilih siswa terlebih dahulu.'),
        ),
      );
      return;
    }

    if (_selectedAttachment == null) {
      setState(() {
        _attachmentError = 'File surat wajib dilampirkan';
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _attachmentError = null;
    });

    try {
      final record = await _repo.uploadPermissionLetter(
        role: widget.activeRole,
        type: _selectedType,
        targetStudentId: _selectedStudentId!,
        attachment: _selectedAttachment!,
        note: _noteController.text,
      );
      if (!mounted) return;

      _noteController.clear();
      final updatedLetters = await _repo.getPermissionLetters(
        role: widget.activeRole,
      );
      if (!mounted) return;
      setState(() {
        _selectedAttachment = null;
        _uploadedLetters = updatedLetters;
        _isUploading = false;
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusHadir,
            content: Text(
              '${record.type.label} untuk ${record.targetStudentName} berhasil diunggah.',
            ),
          ),
        );
    } on AttendanceRepositoryException catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text(e.message),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.statusAlpha,
            content: Text('Gagal mengunggah dokumen surat.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!RoleAccessHelper.canUploadPermissionLetter(widget.activeRole)) {
      return const AppUnauthorizedView(requiredRoleLabel: 'Siswa Inti');
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Upload Surat Pulang / Dispensasi'),
        actions: [
          IconButton(
            tooltip: 'Riwayat Surat',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PermissionLetterHistoryPage(
                  activeRole: widget.activeRole,
                  repository: _repo,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat daftar siswa sekelas...')
            : _loadError != null
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: AppErrorView(
                      message: _loadError!,
                      onRetry: _loadClassmates,
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildInfoBanner(),
                      const SizedBox(height: 16),
                      _buildUploadCard(),
                      const SizedBox(height: 24),
                      _buildInlineHistorySection(),
                    ],
                  ),
      ),
    );
  }

  Widget _buildInlineHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'Riwayat Surat yang Pernah Diunggah',
          subtitle: 'Daftar surat kelas yang sudah tersimpan (tanpa ubah/hapus)',
        ),
        const SizedBox(height: 12),
        if (_uploadedLetters.isEmpty)
          const AppEmptyView(
            icon: Icons.description_outlined,
            title: 'Belum ada surat yang diunggah',
            subtitle:
                'Surat Pulang Tatib atau Dispensasi yang Anda unggah akan tampil di sini.',
          )
        else
          ..._uploadedLetters.map((record) {
            final isDispensasi = record.type == PermissionLetterType.dispensasi;
            return AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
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
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.targetStudentName,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '${record.attachment.fileName} • ${AttendanceDateUtils.formatShortDate(record.uploadedAt)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge(
                    label: isDispensasi ? 'Dispensasi' : 'Pulang Tatib',
                    statusKey: isDispensasi ? 'dispensasi' : 'izin',
                    compact: true,
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.statusSakitBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.statusSakit.withValues(alpha: 0.3)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: AppColors.statusSakit,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Surat yang diunggah bersifat final (tidak dapat diubah/dihapus), tanpa proses persetujuan, dan tidak otomatis mengubah status absensi siswa.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard() {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppInputLabel('Jenis Surat', requiredField: true),
          Row(
            children: [
              Expanded(
                child: _LetterTypeCard(
                  type: PermissionLetterType.pulangTatib,
                  icon: Icons.exit_to_app_rounded,
                  accentColor: AppColors.statusIzin,
                  accentBg: AppColors.statusIzinBg,
                  selected: _selectedType == PermissionLetterType.pulangTatib,
                  onTap: _isUploading
                      ? null
                      : () => setState(
                            () => _selectedType =
                                PermissionLetterType.pulangTatib,
                          ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LetterTypeCard(
                  type: PermissionLetterType.dispensasi,
                  icon: Icons.workspace_premium_outlined,
                  accentColor: AppColors.statusDispensasi,
                  accentBg: AppColors.statusDispensasiBg,
                  selected: _selectedType == PermissionLetterType.dispensasi,
                  onTap: _isUploading
                      ? null
                      : () => setState(
                            () =>
                                _selectedType = PermissionLetterType.dispensasi,
                          ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const AppInputLabel('Siswa Satu Kelas', requiredField: true),
          DropdownButtonFormField<String>(
            initialValue: _selectedStudentId,
            isExpanded: true,
            decoration: AppInputDecoration.standard(
              hint: 'Pilih nama siswa',
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.brandSecondary,
              ),
            ),
            items: _classmates.map((student) {
              return DropdownMenuItem<String>(
                value: student.studentId,
                child: Text(
                  '${student.name} (${student.nisn})',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              );
            }).toList(),
            onChanged: _isUploading
                ? null
                : (value) => setState(() => _selectedStudentId = value),
          ),
          const SizedBox(height: 18),
          const AppInputLabel('Dokumen Surat (JPG/PNG/PDF, Maks. 5 MB)',
              requiredField: true),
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
                    Icons.document_scanner_outlined,
                    size: 32,
                    color: AppColors.brandSecondary,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Foto surat langsung atau pilih file dari perangkat',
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
                          onPressed: _isUploading ? null : _pickFromCamera,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppSecondaryButton(
                          label: 'Pilih File',
                          icon: Icons.upload_file_outlined,
                          onPressed: _isUploading ? null : _pickFile,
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
              onReplace: _isUploading ? null : _pickFromCamera,
              onRemove: _isUploading
                  ? null
                  : () => setState(() => _selectedAttachment = null),
            ),
            const SizedBox(height: 10),
            AppSecondaryButton(
              label: 'Ganti Dokumen dari File',
              icon: Icons.folder_open_outlined,
              onPressed: _isUploading ? null : _pickFile,
            ),
          ],
          if (_attachmentError != null) ...[
            const SizedBox(height: 8),
            Text(
              _attachmentError!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.statusAlpha,
              ),
            ),
          ],
          const SizedBox(height: 18),
          const AppInputLabel('Catatan (Opsional)'),
          TextFormField(
            controller: _noteController,
            enabled: !_isUploading,
            maxLines: 2,
            maxLength: 180,
            decoration: AppInputDecoration.standard(
              hint: 'Contoh: Surat tugas lomba atau izin pulang jam ke-6...',
            ),
          ),
          const SizedBox(height: 18),
          AppPrimaryButton(
            label: _isUploading ? 'Mengunggah Surat...' : 'Unggah',
            icon: Icons.cloud_upload_outlined,
            isLoading: _isUploading,
            onPressed: _isUploading ? null : _upload,
          ),
        ],
      ),
    );
  }
}

class _LetterTypeCard extends StatelessWidget {
  final PermissionLetterType type;
  final IconData icon;
  final Color accentColor;
  final Color accentBg;
  final bool selected;
  final VoidCallback? onTap;

  const _LetterTypeCard({
    required this.type,
    required this.icon,
    required this.accentColor,
    required this.accentBg,
    required this.selected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? accentBg : AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accentColor : AppColors.borderPrimary,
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
                  size: 24,
                  color: selected ? accentColor : AppColors.brandTertiary,
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: selected ? accentColor : AppColors.borderSecondary,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              type.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? accentColor : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              type.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                height: 1.35,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
