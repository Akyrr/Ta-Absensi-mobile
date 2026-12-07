import 'package:flutter/material.dart';

import '../../../core/constants/role.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_list_scaffold.dart';

/// FE 2 — Variasi Guru Mata Pelajaran (`F4.3 Jadwal Mengajar Saya`).
/// Menggunakan ulang komponen reusable FE 1 ([ScheduleListScaffold],
/// [ScheduleInfoMode.className]) tanpa mengubah `jadwal_page.dart`:
/// - Judul: "Jadwal Mengajar Saya"
/// - Menampilkan seluruh jadwal mengajar milik Guru yang login (berdasarkan
///   `teacher_id` di server, dapat lintas beberapa kelas)
/// - Kartu menampilkan nama kelas yang diajar
/// - Tanpa filter guru/kelas manual dan tanpa tombol kelola.
class JadwalGuruView extends StatelessWidget {
  final ScheduleRepository? repository;
  final DateTime? initialDate;
  final DateTime? initialRangeStart;
  final DateTime? initialRangeEnd;
  final ValueChanged<ScheduleItem> onTapSchedule;
  final VoidCallback? onBack;

  const JadwalGuruView({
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
      role: UserRole.guruMataPelajaran,
      roleBadgeText: 'Guru Mata Pelajaran',
      pageTitle: 'Jadwal Mengajar Saya',
      infoMode: ScheduleInfoMode.className,
      noRelationSubtitle: 'Belum ada jadwal',
      noRelationTitle: 'Belum ada jadwal mengajar untuk Anda',
      noRelationDescription: 'Jadwal muncul setelah ditetapkan.',
      noRelationIcon: Icons.calendar_today_outlined,
      repository: repository,
      initialDate: initialDate,
      initialRangeStart: initialRangeStart,
      initialRangeEnd: initialRangeEnd,
      onTapSchedule: onTapSchedule,
      onBack: onBack,
    );
  }
}
