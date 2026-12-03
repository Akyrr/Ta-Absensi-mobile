import 'package:flutter/material.dart';

import '../../../core/constants/role.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_list_scaffold.dart';

/// FE 1 — Variasi Siswa Inti (`F4.3 Lihat Jadwal Kelas`).
/// Cakupan identik dengan Siswa (jadwal kelas sendiri), hanya badge role
/// menampilkan "Siswa Inti".
class JadwalSiswaIntiView extends StatelessWidget {
  final ScheduleRepository? repository;
  final DateTime? initialDate;
  final DateTime? initialRangeStart;
  final DateTime? initialRangeEnd;
  final ValueChanged<ScheduleItem> onTapSchedule;
  final VoidCallback? onBack;

  const JadwalSiswaIntiView({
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
      role: UserRole.siswaInti,
      roleBadgeText: 'Siswa Inti',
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
