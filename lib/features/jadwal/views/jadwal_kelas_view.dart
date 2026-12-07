import 'package:flutter/material.dart';

import '../../../core/constants/role.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_list_scaffold.dart';

/// FE 2 — Variasi Wali Kelas (`F4.3 Jadwal Kelas`).
/// Menggunakan ulang komponen reusable FE 1 ([ScheduleListScaffold],
/// [ScheduleInfoMode.teacher]) tanpa mengubah `jadwal_page.dart`:
/// - Judul: "Jadwal Kelas"
/// - Menampilkan jadwal kelas yang menjadi tanggung jawab Wali Kelas
/// - Kartu menampilkan nama guru pengampu
/// - Tanpa filter kelas/guru manual dan tanpa tombol kelola.
class JadwalKelasView extends StatelessWidget {
  final ScheduleRepository? repository;
  final DateTime? initialDate;
  final DateTime? initialRangeStart;
  final DateTime? initialRangeEnd;
  final ValueChanged<ScheduleItem> onTapSchedule;
  final VoidCallback? onBack;

  const JadwalKelasView({
    super.key,
    this.repository,
    this.initialDate,
    this.initialRangeStart,
    this.initialRangeEnd,
    required this.onTapSchedule,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return ScheduleListScaffold(
      role: UserRole.waliKelas,
      roleBadgeText: 'Wali Kelas',
      pageTitle: 'Jadwal Kelas',
      infoMode: ScheduleInfoMode.teacher,
      noRelationSubtitle: 'Belum ada kelas',
      noRelationTitle: 'Anda belum ditugaskan sebagai wali kelas',
      noRelationDescription: 'Penugasan dilakukan admin sekolah.',
      noRelationIcon: Icons.people_outline_rounded,
      noRelationAssetIcon: Epic3Assets.people,
      repository: repository,
      initialDate: initialDate,
      initialRangeStart: initialRangeStart,
      initialRangeEnd: initialRangeEnd,
      onTapSchedule: onTapSchedule,
      onBack: onBack,
    );
  }
}
