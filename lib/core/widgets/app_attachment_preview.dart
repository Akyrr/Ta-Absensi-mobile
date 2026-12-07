import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_color.dart';

class AttachmentFileData {
  final String fileName;
  final String extension;
  final int sizeBytes;
  final String? localPath;
  final Uint8List? bytes;
  final bool isMockSample;

  const AttachmentFileData({
    required this.fileName,
    required this.extension,
    required this.sizeBytes,
    this.localPath,
    this.bytes,
    this.isMockSample = false,
  });

  bool get isPdf => extension.toLowerCase() == 'pdf';
  bool get isImage =>
      ['jpg', 'jpeg', 'png'].contains(extension.toLowerCase());

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

class AppAttachmentPreview extends StatelessWidget {
  final AttachmentFileData attachment;
  final String? caption;
  final VoidCallback? onReplace;
  final VoidCallback? onRemove;
  final double height;

  const AppAttachmentPreview({
    super.key,
    required this.attachment,
    this.caption,
    this.onReplace,
    this.onRemove,
    this.height = 190,
  });

  void _openZoomModal(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.brandPrimary,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      attachment.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textWhite,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textWhite),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
                child: Container(
                  color: AppColors.backgroundSecondary,
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 460),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: _buildVisualContent(fullscreen: true),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualContent({bool fullscreen = false}) {
    if (attachment.isPdf) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.statusAlphaBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.picture_as_pdf_rounded,
                  color: AppColors.statusAlpha,
                  size: 26,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                attachment.fileName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Dokumen PDF • ${attachment.formattedSize}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (attachment.bytes != null) {
      return Image.memory(
        attachment.bytes!,
        fit: fullscreen ? BoxFit.contain : BoxFit.cover,
        width: double.infinity,
        height: fullscreen ? null : height,
      );
    }

    if (!kIsWeb &&
        attachment.localPath != null &&
        attachment.localPath!.isNotEmpty &&
        File(attachment.localPath!).existsSync()) {
      return Image.file(
        File(attachment.localPath!),
        fit: fullscreen ? BoxFit.contain : BoxFit.cover,
        width: double.infinity,
        height: fullscreen ? null : height,
      );
    }

    // Mock sample preview card when demonstrating mock attachments without local image file
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: AppColors.backgroundSecondary,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderPrimary),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  size: 24,
                  color: AppColors.brandSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                caption ?? attachment.fileName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Lampiran Gambar (${attachment.extension.toUpperCase()}) • ${attachment.formattedSize}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderPrimary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _openZoomModal(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  child: SizedBox(
                    width: double.infinity,
                    height: height,
                    child: _buildVisualContent(),
                  ),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimary.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_in_rounded,
                          size: 14,
                          color: AppColors.textWhite,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Perbesar',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                Icon(
                  attachment.isPdf
                      ? Icons.picture_as_pdf_outlined
                      : Icons.image_outlined,
                  size: 18,
                  color: AppColors.brandSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attachment.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${attachment.extension.toUpperCase()} • ${attachment.formattedSize}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onReplace != null)
                  TextButton.icon(
                    onPressed: onReplace,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Ganti'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.brandSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                if (onRemove != null)
                  IconButton(
                    tooltip: 'Hapus lampiran',
                    onPressed: onRemove,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.statusAlpha,
                    ),
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
