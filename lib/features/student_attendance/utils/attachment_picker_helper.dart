import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/widgets/app_attachment_preview.dart';
import '../data/student_attendance_repository.dart';

class AttachmentPickResult {
  final AttachmentFileData? file;
  final String? errorMessage;
  final bool cancelled;

  const AttachmentPickResult({
    this.file,
    this.errorMessage,
    this.cancelled = false,
  });
}

class AttachmentPickerHelper {
  static final ImagePicker _imagePicker = ImagePicker();
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png', 'pdf'};

  static Future<AttachmentPickResult> pickFromCamera() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (photo == null) {
        return const AttachmentPickResult(cancelled: true);
      }

      final bytes = await photo.readAsBytes();
      final ext = _extractExtension(photo.name, fallback: 'jpg');
      return _validateFile(
        fileName: photo.name.isEmpty ? 'foto_bukti.$ext' : photo.name,
        extension: ext,
        sizeBytes: bytes.length,
        localPath: kIsWeb ? null : photo.path,
        bytes: bytes,
      );
    } catch (e) {
      return AttachmentPickResult(
        errorMessage: 'Tidak dapat membuka kamera: $e',
      );
    }
  }

  static Future<AttachmentPickResult> pickImageOrPdf() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (picked == null) {
        return const AttachmentPickResult(cancelled: true);
      }

      final ext = _extractExtension(
        picked.name,
        fallback: picked.extension ?? '',
      );
      final length = await picked.length();
      Uint8List? bytes;
      int size = length ?? 0;

      if (ext != 'pdf' &&
          size <= StudentAttendanceRepository.maxAttachmentBytes) {
        bytes = await picked.readAsBytes();
        if (size == 0) {
          size = bytes.length;
        }
      } else if (size == 0) {
        final raw = await picked.readAsBytes();
        size = raw.length;
      }

      return _validateFile(
        fileName: picked.name,
        extension: ext,
        sizeBytes: size,
        localPath: kIsWeb ? null : picked.path,
        bytes: bytes,
      );
    } catch (e) {
      return AttachmentPickResult(
        errorMessage: 'Gagal memilih dokumen: $e',
      );
    }
  }

  static AttachmentPickResult _validateFile({
    required String fileName,
    required String extension,
    required int sizeBytes,
    String? localPath,
    Uint8List? bytes,
  }) {
    final normalizedExt = extension.toLowerCase();
    if (!_allowedExtensions.contains(normalizedExt)) {
      return const AttachmentPickResult(
        errorMessage: 'Format file harus berupa JPG, PNG, atau PDF.',
      );
    }

    if (sizeBytes <= 0) {
      return const AttachmentPickResult(
        errorMessage: 'Berkas kosong atau tidak dapat dibaca.',
      );
    }

    if (sizeBytes > StudentAttendanceRepository.maxAttachmentBytes) {
      return const AttachmentPickResult(
        errorMessage: 'Ukuran file melebihi batas maksimal 5 MB.',
      );
    }

    return AttachmentPickResult(
      file: AttachmentFileData(
        fileName: fileName,
        extension: normalizedExt,
        sizeBytes: sizeBytes,
        localPath: localPath,
        bytes: bytes,
      ),
    );
  }

  static String _extractExtension(String name, {required String fallback}) {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < name.length - 1) {
      return name.substring(dotIndex + 1).toLowerCase();
    }
    return fallback.toLowerCase();
  }
}
