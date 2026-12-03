/// Utilitas tanggal & jam untuk fitur F4.3 Lihat Jadwal (tanpa dependensi intl).
class ScheduleDateUtils {
  ScheduleDateUtils._();

  static const List<String> dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> shortDayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime startOfWeek(DateTime d) => addDays(d, -(d.weekday - 1));

  static DateTime endOfWeek(DateTime d) => addDays(startOfWeek(d), 6);

  static bool isWithin(DateTime d, DateTime start, DateTime end) {
    final day = dateOnly(d);
    return !day.isBefore(dateOnly(start)) && !day.isAfter(dateOnly(end));
  }

  /// Tanggal akhir tidak boleh lebih awal daripada tanggal mulai.
  static bool isValidRange(DateTime start, DateTime end) =>
      !dateOnly(end).isBefore(dateOnly(start));

  static int dayCount(DateTime start, DateTime end) =>
      dateOnly(end).difference(dateOnly(start)).inDays + 1;

  static String dayName(DateTime d) => dayNames[d.weekday - 1];

  static String shortDayName(DateTime d) => shortDayNames[d.weekday - 1];

  /// Contoh: "Senin, 30 November 2026"
  static String fullDate(DateTime d) =>
      '${dayName(d)}, ${d.day} ${monthNames[d.month - 1]} ${d.year}';

  /// Contoh: "30 November 2026"
  static String longDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${monthNames[d.month - 1]} ${d.year}';

  /// Contoh: "30 Nov 2026"
  static String shortDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${monthNames[d.month - 1].substring(0, 3)} ${d.year}';

  /// Contoh: "SENIN, 16 NOVEMBER 2026"
  static String sectionHeader(DateTime d) => fullDate(d).toUpperCase();

  /// Format parameter API: yyyy-MM-dd
  static String apiDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime? parseApiDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(raw.trim());
    return parsed == null ? null : dateOnly(parsed);
  }

  /// Menormalkan "07:00:00" / "7:00" menjadi "07:00".
  static String normalizeTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '00:00';
    final parts = raw.trim().split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static int minutesOf(String hhmm) {
    final parts = normalizeTime(hhmm).split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}
