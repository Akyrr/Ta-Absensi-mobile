import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/epic3_master_widgets.dart';

/// Bagian "Teman Sekelas" pada halaman Kelas Saya (Siswa & Siswa Inti).
/// Mengikuti persis gambar referensi `desain_kelas_saya_siswa_412x917 1`:
/// - Header "Teman Sekelas" di kiri dan badge putih "31 siswa" di kanan.
/// - Satu kartu putih berisi daftar nama singkat teman sekelas dengan avatar inisial 2 huruf.
/// - TANPA NISN, TANPA foto, TANPA email/nomor HP.
class ClassmateListCard extends StatelessWidget {
  final List<String> classmateNames;
  final int totalCount;

  const ClassmateListCard({
    super.key,
    required this.classmateNames,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final displayCount = totalCount > 0 ? totalCount : classmateNames.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Teman Sekelas',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.backgroundWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.borderPrimary,
                ),
              ),
              child: Text(
                '$displayCount siswa',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.borderPrimary,
              width: 1,
            ),
          ),
          child: classmateNames.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Belum ada data teman sekelas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textTertiary,
                    ),
                  ),
                )
              : Column(
                  children: List.generate(classmateNames.length, (index) {
                    final name = classmateNames[index];
                    final isLast = index == classmateNames.length - 1;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Epic3InitialsAvatar(
                                name: name,
                                size: 36,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isLast)
                          const Divider(
                            height: 1,
                            thickness: 0.8,
                            indent: 16,
                            endIndent: 16,
                            color: AppColors.borderPrimary,
                          ),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }
}
