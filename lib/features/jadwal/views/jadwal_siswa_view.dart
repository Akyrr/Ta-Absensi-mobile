import 'package:flutter/material.dart';

import '../../../core/constants/role.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_list_scaffold.dart';

/// FE 1 — Variasi Siswa (`F4.3 Lihat Jadwal Kelas`).
/// Menampilkan jadwal kelas siswa yang login dalam mode lihat-saja beserta
/// nama guru pengampu dan badge pembeda Pelajaran/Kegiatan.
class JadwalSiswaView extends StatelessWidget {
  final ScheduleRepository? repository;
  final DateTime? initialDate;
  final DateTime? initialRangeStart;
  final DateTime? initialRangeEnd;
  final ValueChanged<ScheduleItem> onTapSchedule;
  final VoidCallback? onBack;

  const JadwalSiswaView({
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
      role: UserRole.siswa,
      roleBadgeText: 'Siswa',
      pageTitle: 'Jadwal Kelas',
      infoMode: ScheduleInfoMode.teacher,
      noRelationSubtitle: 'Belum ada kelas',
      noRelationTitle: 'Anda belum tergabung di kelas manapun',
      noRelationDescription: 'Hubungi pihak sekolah.',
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
