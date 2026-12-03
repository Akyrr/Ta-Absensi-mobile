import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/schedule_model.dart';
import '../utils/schedule_date_utils.dart';
import '../widgets/schedule_type_badge.dart';

/// FE 2 — Halaman Detail Jadwal (F4.3 Lihat Jadwal, LIHAT-SAJA / READ ONLY).
///
/// Menerima langsung [ScheduleItem] terpilih tanpa melakukan request ulang,
/// menampilkan informasi tanggal pelaksanaan, hari, jam mulai & selesai,
/// jenis jadwal (Pelajaran / Kegiatan Sekolah), nama pelajaran atau nama
/// kegiatan (`activity_name`), nama kelas, dan nama guru pengampu.
/// - Penyesuaian role: Guru menonjolkan informasi kelas yang diajar;
///   Wali Kelas/Siswa/Siswa Inti menonjolkan guru pengampu.
/// - Jadwal bertipe kegiatan tetap mempertahankan informasi guru pengampu dan
///   tidak menampilkan nama mata pelajaran sebagai judul.
/// - Bebas tombol CRUD (tidak ada tambah, ubah, hapus, atau kelola).
class DetailJadwalPage extends StatelessWidget {
  final ScheduleItem schedule;
  final UserRole role;

  const DetailJadwalPage({
    super.key,
    required this.schedule,
    this.role = UserRole.siswa,
  });

  bool get _isTeacher => role == UserRole.guruMataPelajaran;

  @override
  Widget build(BuildContext context) {
    final isActivity = schedule.isActivity;
    final dayName = ScheduleDateUtils.dayName(schedule.date);
    final formattedDate = ScheduleDateUtils.longDate(schedule.date);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Epic3Header(
              backText: 'Kembali',
              onBack: () => Navigator.of(context).maybePop(),
              title: 'Detail Jadwal',
              subtitle: '$dayName, $formattedDate',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isActivity
                          ? ScheduleTypeStyle.activityCardBg
                          : AppColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isActivity
                            ? ScheduleTypeStyle.activityCardBorder
                            : AppColors.borderPrimary,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isActivity
                                    ? AppColors.backgroundWhite
                                    : AppColors.brandPrimary,
                                borderRadius: BorderRadius.circular(12),
                                border: isActivity
                                    ? Border.all(
                                        color: ScheduleTypeStyle
                                            .activityCardBorder,
                                      )
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                ScheduleTypeStyle.icon(schedule.type),
                                size: 22,
                                color: isActivity
                                    ? ScheduleTypeStyle.activityForeground
                                    : AppColors.textWhite,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ScheduleTypeBadge(
                                    type: schedule.type,
                                    compact: false,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    schedule.displayTitle,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  if (!isActivity &&
                                      schedule.subjectCode != null &&
                                      schedule.subjectCode!
                                          .trim()
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Kode Mapel: ${schedule.subjectCode}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.borderPrimary,
                          ),
                        ),
                        _detailRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Tanggal Pelaksanaan',
                          value: '$dayName, $formattedDate',
                        ),
                        const SizedBox(height: 12),
                        _detailRow(
                          icon: Icons.schedule_rounded,
                          label: 'Waktu',
                          value: '${schedule.startTime} - ${schedule.endTime}',
                        ),
                        const SizedBox(height: 12),
                        _detailRow(
                          icon: Icons.category_outlined,
                          label: 'Jenis Jadwal',
                          value: ScheduleTypeStyle.label(schedule.type),
                        ),
                        const SizedBox(height: 12),
                        if (_isTeacher) ...[
                          _detailRow(
                            icon: Icons.groups_2_outlined,
                            label: 'Kelas yang Diajar',
                            value: schedule.className,
                          ),
                          const SizedBox(height: 12),
                          _detailRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Guru Pengampu',
                            value: schedule.teacherName,
                          ),
                        ] else ...[
                          _detailRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Guru Pengampu',
                            value: schedule.teacherName,
                          ),
                          const SizedBox(height: 12),
                          _detailRow(
                            icon: Icons.groups_2_outlined,
                            label: 'Kelas',
                            value: schedule.className,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Epic3ReadOnlyBanner(
                    text:
                        'Jadwal bersifat lihat-saja. Pengelolaan jadwal dilakukan melalui platform web.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.brandTertiary),
        const SizedBox(width: 10),
        SizedBox(
          width: 126,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
