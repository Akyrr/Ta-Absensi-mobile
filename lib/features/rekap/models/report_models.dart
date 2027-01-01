enum ReportRole {
  guruMapel, // A1–A19 · Rekap Saya
  waliKelas, // B1–B10 · Rekap Kelas Saya
}

extension ReportRoleLabel on ReportRole {
  String get badgeLabel {
    switch (this) {
      case ReportRole.guruMapel:
        return 'Guru Mata Pelajaran';
      case ReportRole.waliKelas:
        return 'Wali Kelas';
    }
  }

  String get pageTitle {
    switch (this) {
      case ReportRole.guruMapel:
        return 'Rekap Saya';
      case ReportRole.waliKelas:
        return 'Rekap Kelas Saya';
    }
  }
}

enum ReportPeriodPreset {
  mingguIni,
  bulanIni,
  semesterIni,
  kustom,
}

extension ReportPeriodPresetLabel on ReportPeriodPreset {
  String get label {
    switch (this) {
      case ReportPeriodPreset.mingguIni:
        return 'Minggu ini';
      case ReportPeriodPreset.bulanIni:
        return 'Bulan ini';
      case ReportPeriodPreset.semesterIni:
        return 'Semester ini';
      case ReportPeriodPreset.kustom:
        return 'Kustom';
    }
  }
}

enum ReportScreenState {
  normal,
  loading, // A8 / B7
  error, // A9 / B8
  periodEmpty, // A6
  expiredLink410, // A13
  unassignedHomeroom, // B9
}

enum ReportInlineBanner {
  none,
  exportFailed, // A14
  exportProcessing, // A15
}

enum JournalRowStatus {
  terisi,
  tidakMengisi,
  belumDiisi,
  guruPenggantiTerisi,
  guruPenggantiReadOnly,
}

enum ExportJobStatus {
  siapDiunduh,
  sedangDiproses,
  menungguAntrean,
  kedaluwarsa,
  gagal,
}

class AttendanceSummary {
  final int attendancePercent;
  final String subtitle; // e.g. "Hadir · 3 kelas" or "Hadir · 30 siswa"
  final int hadir;
  final int izin;
  final int sakit;
  final int alpha;
  final int dispensasi;

  const AttendanceSummary({
    required this.attendancePercent,
    required this.subtitle,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpha,
    required this.dispensasi,
  });

  double get progress => (attendancePercent / 100).clamp(0.0, 1.0);
}

class TaughtClassRow {
  final String className;
  final int attendancePercent;
  final int alphaCount;
  final int meetingsCount;

  const TaughtClassRow({
    required this.className,
    required this.attendancePercent,
    required this.alphaCount,
    required this.meetingsCount,
  });
}

class JournalRecapRow {
  final String title; // e.g. "30 Nov · Matematika · XI RPL 1"
  final JournalRowStatus status;
  final String? footnote; // e.g. "Diisi oleh Guru Pengganti: Pak Budi (hanya lihat)"

  const JournalRecapRow({
    required this.title,
    required this.status,
    this.footnote,
  });
}

class JournalRecapSummary {
  final int filledDays;
  final int totalDays;
  final int terisiCount;
  final int belumDiisiCount;
  final int tidakMengisiCount;
  final List<JournalRecapRow> rows;

  const JournalRecapSummary({
    required this.filledDays,
    required this.totalDays,
    required this.terisiCount,
    required this.belumDiisiCount,
    required this.tidakMengisiCount,
    required this.rows,
  });

  double get progress =>
      totalDays == 0 ? 0.0 : (filledDays / totalDays).clamp(0.0, 1.0);
}

class StudentAttendanceRow {
  final String name;
  final int? alphaWarningDays; // e.g. 3 -> amber pill "⚠ 3"
  final int hadir;
  final int izin;
  final int sakit;
  final int alpha;

  const StudentAttendanceRow({
    required this.name,
    this.alphaWarningDays,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpha,
  });
}

class ActivityRecapRow {
  final String title; // e.g. "Upacara Bendera · 2 Nov"
  final int hadir;
  final int alpha;

  const ActivityRecapRow({
    required this.title,
    required this.hadir,
    required this.alpha,
  });
}

class ActivityRecapSummary {
  final int attendancePercent;
  final int activityCount;
  final List<ActivityRecapRow> rows;

  const ActivityRecapSummary({
    required this.attendancePercent,
    required this.activityCount,
    required this.rows,
  });

  double get progress => (attendancePercent / 100).clamp(0.0, 1.0);
}

class ExportHistoryItem {
  final String id;
  final String title;
  final String periodAndTimestamp;
  final String footerNote;
  final ExportJobStatus status;
  final bool isWebOnly; // A18 · Rekap Lintas Sekolah (Khusus Web/Desktop)
  final bool isForbidden403; // A19 · Unduh ditolak (403)

  const ExportHistoryItem({
    required this.id,
    required this.title,
    required this.periodAndTimestamp,
    required this.footerNote,
    required this.status,
    this.isWebOnly = false,
    this.isForbidden403 = false,
  });
}

class ReportDateFormatter {
  ReportDateFormatter._();

  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String dayMonthYear(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';
  }

  static String rangeLabel(DateTime start, DateTime end) {
    if (start.year == end.year) {
      return '${start.day} ${_shortMonths[start.month - 1]} – ${end.day} ${_shortMonths[end.month - 1]} ${end.year}';
    }
    return '${dayMonthYear(start)} – ${dayMonthYear(end)}';
  }
}
