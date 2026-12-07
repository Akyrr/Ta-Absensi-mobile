import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/master_subject_model.dart';

/// Kartu item mata pelajaran lihat-saja untuk F3.4 — Mata Pelajaran Saya (Guru Mata Pelajaran).
/// Mengikuti persis gambar referensi `desain_mata_pelajaran_saya_guru_412...`:
/// - Kotak ikon buku lembut (`#F5EFEF`) di kiri
/// - Badge kecil Kode Mapel (`MTK-W`, `MTK-PM`, `FIS-11`, `KIM-11`, `INF-11`)
/// - Nama Mata Pelajaran tebal (`Matematika Wajib`, dst.)
/// - TANPA badge status Aktif/Nonaktif, TANPA tombol edit/hapus.
class SubjectListCard extends StatelessWidget {
  final MasterSubjectItem subject;

  const SubjectListCard({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderPrimary, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.backgroundPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              Epic3Assets.book,
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.menu_book_outlined,
                color: AppColors.brandSecondary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundPrimary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    subject.code,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subject.name,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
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
