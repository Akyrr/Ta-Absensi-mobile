import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/constants/session.dart';
import '../../../core/widgets/app_state_views.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../views/jadwal_guru_view.dart';
import '../views/jadwal_kelas_view.dart';
import '../views/jadwal_siswa_inti_view.dart';
import '../views/jadwal_siswa_view.dart';
import 'detail_jadwal_page.dart';

/// FE 1 — Halaman utama F4.3 Lihat Jadwal (LIHAT-SAJA / READ ONLY).
///
/// Mengintegrasikan variasi role dari FE 1 ([JadwalSiswaView],
/// [JadwalSiswaIntiView]) dan FE 2 ([JadwalGuruView], [JadwalKelasView]),
/// serta membuka [DetailJadwalPage] (FE 2) ketika kartu jadwal diketuk.
class JadwalPage extends StatelessWidget {
  final UserRole? role;
  final ScheduleRepository? repository;
  final bool isEmbedded;
  final DateTime? initialDate;
  final DateTime? initialRangeStart;
  final DateTime? initialRangeEnd;

  const JadwalPage({
    super.key,
    this.role,
    this.repository,
    this.isEmbedded = false,
    this.initialDate,
    this.initialRangeStart,
    this.initialRangeEnd,
  });

  void _openDetail(
    BuildContext context,
    UserRole activeRole,
    ScheduleItem item,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailJadwalPage(
          schedule: item,
          role: activeRole,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeRole = role ?? UserSession().currentRole;
    final canPop = !isEmbedded && Navigator.of(context).canPop();
    final onBack = canPop ? () => Navigator.of(context).maybePop() : null;

    Widget body;
    switch (activeRole) {
      case UserRole.siswa:
        body = JadwalSiswaView(
          repository: repository,
          initialDate: initialDate,
          initialRangeStart: initialRangeStart,
          initialRangeEnd: initialRangeEnd,
          onTapSchedule: (item) => _openDetail(context, activeRole, item),
          onBack: onBack,
        );
      case UserRole.siswaInti:
        body = JadwalSiswaIntiView(
          repository: repository,
          initialDate: initialDate,
          initialRangeStart: initialRangeStart,
          initialRangeEnd: initialRangeEnd,
          onTapSchedule: (item) => _openDetail(context, activeRole, item),
          onBack: onBack,
        );
      case UserRole.waliKelas:
        body = JadwalKelasView(
          repository: repository,
          initialDate: initialDate,
          initialRangeStart: initialRangeStart,
          initialRangeEnd: initialRangeEnd,
          onTapSchedule: (item) => _openDetail(context, activeRole, item),
          onBack: onBack,
        );
      case UserRole.guruMataPelajaran:
        body = JadwalGuruView(
          repository: repository,
          initialDate: initialDate,
          initialRangeStart: initialRangeStart,
          initialRangeEnd: initialRangeEnd,
          onTapSchedule: (item) => _openDetail(context, activeRole, item),
          onBack: onBack,
        );
      case UserRole.kurikulum:
        body = const AppErrorView(
          title: 'Halaman Khusus Mobile',
          message:
              'Pengelolaan jadwal lengkap tersedia di platform Web/Desktop.',
        );
    }

    if (isEmbedded) {
      return body;
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(child: body),
    );
  }
}
