import 'package:flutter/material.dart';

import '../../../core/widgets/epic3_master_widgets.dart';

/// Empty state jadwal (ilustrasi lingkaran ganda konsisten dengan Desain Epic 3/4).
class ScheduleEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? assetIconPath;

  const ScheduleEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.calendar_today_outlined,
    this.assetIconPath,
  });

  /// Tidak ada jadwal pada hari terpilih (mockup desain_empty_jadwal_hari_siswa).
  const ScheduleEmptyState.day({super.key})
      : title = 'Tidak ada jadwal pada hari ini',
        subtitle = 'Nikmati harinya.',
        icon = Icons.calendar_today_outlined,
        assetIconPath = null;

  /// Tidak ada jadwal pada rentang tanggal terpilih.
  const ScheduleEmptyState.range({super.key})
      : title = 'Belum ada jadwal pada rentang tanggal ini',
        subtitle = 'Coba pilih rentang tanggal lain.',
        icon = Icons.date_range_outlined,
        assetIconPath = null;

  @override
  Widget build(BuildContext context) {
    return Epic3EmptyStateView(
      icon: icon,
      assetIconPath: assetIconPath,
      title: title,
      subtitle: subtitle,
    );
  }
}
