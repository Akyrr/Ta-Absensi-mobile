import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/master_student_model.dart';

/// Kartu item siswa lihat-saja untuk F3.1 — Siswa Kelas Saya (Wali Kelas).
/// Mengikuti persis gambar referensi `desain_siswa_kelas_412x917_revisi 1`:
/// - Lingkaran inisial 2 huruf di kiri (`AP`, `AN`, `BS`, dst.)
/// - Nama Lengkap tebal `#282333`
/// - Subteks `NISN 0051234501` warna `#807583`
/// - TANPA badge status Aktif/Nonaktif, TANPA tombol edit/hapus.
class StudentListCard extends StatelessWidget {
  final MasterStudentItem student;

  const StudentListCard({
    super.key,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderPrimary,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Epic3InitialsAvatar(
            name: student.fullName,
            size: 40,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'NISN ${student.nisn}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
