import '../utils/schedule_date_utils.dart';

/// Jenis jadwal pada F4.3: Jadwal Pelajaran atau Jadwal Kegiatan Sekolah.
enum ScheduleType { lesson, activity }

/// Satu model jadwal untuk seluruh variasi role (Siswa, Siswa Inti, Guru, Wali Kelas).
///
/// CATATAN KONTRAK API: pemetaan field di [ScheduleItem.fromJson] mengikuti istilah
/// yang dipakai PRD EPIC 4 (date, start_time, end_time, type, activity_name,
/// teacher_id, class_id) dan menerima variasi bentuk objek bersarang
/// (`subject.name`, `class.name`, `teacher.name`). Harap diselaraskan kembali
/// dengan response `GET /schedules` dari Backend saat endpoint tersedia.
class ScheduleItem {
  final String id;
  final DateTime date;
  final String startTime;
  final String endTime;
  final ScheduleType type;
  final String? subjectName;
  final String? subjectCode;
  final String? activityName;
  final String classId;
  final String className;
  final String teacherId;
  final String teacherName;

  const ScheduleItem({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.type,
    this.subjectName,
    this.subjectCode,
    this.activityName,
    required this.classId,
    required this.className,
    required this.teacherId,
    required this.teacherName,
  });

  bool get isActivity => type == ScheduleType.activity;

  /// Jadwal kegiatan memakai `activity_name`, jadwal pelajaran memakai nama mapel.
  String get displayTitle {
    if (isActivity) {
      return (activityName != null && activityName!.trim().isNotEmpty)
          ? activityName!
          : 'Kegiatan Sekolah';
    }
    return (subjectName != null && subjectName!.trim().isNotEmpty)
        ? subjectName!
        : '-';
  }

  String get timeRange => '$startTime - $endTime';

  int get startMinutes => ScheduleDateUtils.minutesOf(startTime);

  static String? _nested(Map<String, dynamic> json, String key, String field) {
    final value = json[key];
    if (value is Map<String, dynamic>) {
      final v = value[field];
      return v?.toString();
    }
    return null;
  }

  static ScheduleType _parseType(dynamic raw, Map<String, dynamic> json) {
    final value = raw?.toString().toLowerCase().trim() ?? '';
    if (value == 'activity' ||
        value == 'kegiatan' ||
        value == 'event' ||
        value == 'school_activity') {
      return ScheduleType.activity;
    }
    if (value.isEmpty && (json['activity_name']?.toString().isNotEmpty ?? false)) {
      return ScheduleType.activity;
    }
    return ScheduleType.lesson;
  }

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    final type = _parseType(json['type'] ?? json['schedule_type'], json);
    return ScheduleItem(
      id: (json['id'] ?? '').toString(),
      date: ScheduleDateUtils.parseApiDate(
            (json['date'] ?? json['schedule_date'])?.toString(),
          ) ??
          ScheduleDateUtils.dateOnly(DateTime.now()),
      startTime: ScheduleDateUtils.normalizeTime(json['start_time']?.toString()),
      endTime: ScheduleDateUtils.normalizeTime(json['end_time']?.toString()),
      type: type,
      subjectName:
          json['subject_name']?.toString() ?? _nested(json, 'subject', 'name'),
      subjectCode:
          json['subject_code']?.toString() ?? _nested(json, 'subject', 'code'),
      activityName: json['activity_name']?.toString(),
      classId: (json['class_id'] ?? _nested(json, 'class', 'id') ?? '').toString(),
      className:
          (json['class_name'] ?? _nested(json, 'class', 'name') ?? '-').toString(),
      teacherId:
          (json['teacher_id'] ?? _nested(json, 'teacher', 'id') ?? '').toString(),
      teacherName: (json['teacher_name'] ??
              _nested(json, 'teacher', 'name') ??
              '-')
          .toString(),
    );
  }

  /// Urutan: tanggal, lalu jam mulai.
  static int compare(ScheduleItem a, ScheduleItem b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    return a.startMinutes.compareTo(b.startMinutes);
  }
}

/// Hasil pemuatan jadwal untuk satu rentang tanggal.
class ScheduleQueryResult {
  /// Label cakupan dari server (mis. nama kelas "XI IPA 2"). Null untuk Guru.
  final String? scopeLabel;
  final DateTime dateFrom;
  final DateTime dateTo;
  final List<ScheduleItem> items;

  const ScheduleQueryResult({
    this.scopeLabel,
    required this.dateFrom,
    required this.dateTo,
    required this.items,
  });

  List<ScheduleItem> itemsOn(DateTime day) =>
      items.where((e) => ScheduleDateUtils.isSameDay(e.date, day)).toList();

  /// Mengelompokkan jadwal per tanggal (sudah terurut).
  Map<DateTime, List<ScheduleItem>> groupedByDate() {
    final map = <DateTime, List<ScheduleItem>>{};
    for (final item in items) {
      map.putIfAbsent(ScheduleDateUtils.dateOnly(item.date), () => []).add(item);
    }
    return map;
  }
}
