import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/master_class_model.dart';

/// Kartu item kelas pada daftar "Kelas Saya" Guru Mata Pelajaran.
/// Mengikuti persis gambar referensi `desain_kelas_saya_guru_412x917 1`:
/// - Kotak ikon gelap (`#282333`) di kiri
/// - Nama Kelas tebal (`X IPA 1`), Tingkat (`Tingkat X`), dan `Wali Kelas: ...`
/// - Ikon chevron kanan (`›`) untuk membuka halaman Detail Kelas.
class TeacherClassTile extends StatelessWidget {
  final MasterClassInfo classInfo;
  final VoidCallback onTap;

  const TeacherClassTile({
    super.key,
    required this.classInfo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.borderPrimary,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              const Epic3ClassBadgeIcon(size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      classInfo.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      classInfo.shortGradeLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Wali Kelas: ${classInfo.homeroomTeacherName}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
