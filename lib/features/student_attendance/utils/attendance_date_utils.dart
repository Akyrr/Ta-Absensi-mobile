class AttendanceDateUtils {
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

  static const List<String> shortMonthNames = [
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

  static const List<String> dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> shortDayHeaders = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String formatMonthYear(DateTime d) =>
      '${monthNames[d.month - 1]} ${d.year}';

  static String formatFullDate(DateTime d) =>
      '${dayNames[d.weekday - 1]}, ${d.day} ${monthNames[d.month - 1]} ${d.year}';

  static String formatShortDate(DateTime d) =>
      '${d.day} ${shortMonthNames[d.month - 1]} ${d.year}';

  static String formatDateTime(DateTime d) {
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${formatShortDate(d)} • $hh:$mm WIB';
  }

  static String formatCountdown(Duration remaining) {
    if (remaining.isNegative || remaining == Duration.zero) {
      return '00:00:00';
    }
    final hours = remaining.inHours.toString().padLeft(2, '0');
    final mins = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }

  static (DateTime, DateTime) currentWeekRange(DateTime now) {
    final today = dateOnly(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return (monday, sunday);
  }

  static (DateTime, DateTime) currentMonthRange(DateTime now) {
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0);
    return (start, end);
  }
}
