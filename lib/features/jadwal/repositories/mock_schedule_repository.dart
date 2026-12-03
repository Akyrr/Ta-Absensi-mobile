import '../../../core/constants/role.dart';
import '../models/schedule_model.dart';
import '../utils/schedule_date_utils.dart';
import 'schedule_repository.dart';

/// ==========================================================================
/// [MOCK DATA — BUKAN DATA ASLI]
/// Repository tiruan F4.3 untuk pengembangan & demo sebelum `GET /schedules`
/// tersedia. Data disusun mengikuti gambar mockup Desain Epic 4.
///
/// Mock ini MENSIMULASIKAN server-side scoping: seluruh jadwal sekolah dibuat
/// per tanggal pelaksanaan, lalu disaring berdasarkan akun yang login
/// (class_id siswa/wali kelas atau teacher_id guru) — bukan filter manual.
/// ==========================================================================
class MockScheduleRepository implements ScheduleRepository {
  bool simulateNoRelation;
  bool simulateNetworkError;
  bool simulateEmpty;
  Duration latency;

  /// Jumlah permintaan yang diterima (dipakai test untuk cek request berulang).
  int requestCount = 0;

  MockScheduleRepository({
    this.simulateNoRelation = false,
    this.simulateNetworkError = false,
    this.simulateEmpty = false,
    this.latency = const Duration(milliseconds: 350),
  });

  // Identitas akun mock yang login.
  static const String studentClassId = 'cls-xi-ipa-2';
  static const String homeroomClassId = 'cls-xi-ipa-2';
  static const String loggedInTeacherId = 'tch-budi';

  static const _xiIpa2 = ('cls-xi-ipa-2', 'XI IPA 2');
  static const _xiIpa1 = ('cls-xi-ipa-1', 'XI IPA 1');
  static const _xiiIpa1 = ('cls-xii-ipa-1', 'XII IPA 1');

  static const _budi = ('tch-budi', 'Budi Hartono, S.Si.');
  static const _siti = ('tch-siti', 'Siti Rahmawati, S.Pd.');
  static const _ratna = ('tch-ratna', 'Ratna Wulandari, S.Pd.');
  static const _dewiK = ('tch-dewik', 'Dewi Kusuma, S.Pd.');
  static const _dewiA = ('tch-dewia', 'Dewi Anggraini, M.Pd.');
  static const _hendra = ('tch-hendra', 'Hendra Wijaya, M.Si.');
  static const _agus = ('tch-agus', 'Agus Salim, M.Pd.');

  static ScheduleItem _lesson(
    DateTime date,
    String slot,
    String start,
    String end,
    String subject,
    String code,
    (String, String) cls,
    (String, String) teacher,
  ) {
    return ScheduleItem(
      id: 'mock-${ScheduleDateUtils.apiDate(date)}-${cls.$1}-$slot',
      date: date,
      startTime: start,
      endTime: end,
      type: ScheduleType.lesson,
      subjectName: subject,
      subjectCode: code,
      classId: cls.$1,
      className: cls.$2,
      teacherId: teacher.$1,
      teacherName: teacher.$2,
    );
  }

  /// Kegiatan sekolah hasil konversi jadwal — guru pengampu tetap dipertahankan.
  static ScheduleItem _activity(
    DateTime date,
    String slot,
    String start,
    String end,
    String activity,
    (String, String) cls,
    (String, String) teacher,
  ) {
    return ScheduleItem(
      id: 'mock-${ScheduleDateUtils.apiDate(date)}-${cls.$1}-$slot',
      date: date,
      startTime: start,
      endTime: end,
      type: ScheduleType.activity,
      activityName: activity,
      classId: cls.$1,
      className: cls.$2,
      teacherId: teacher.$1,
      teacherName: teacher.$2,
    );
  }

  /// Seluruh jadwal sekolah (lintas kelas & guru) untuk satu tanggal pelaksanaan.
  static List<ScheduleItem> _schoolSchedulesOn(DateTime date) {
    final d = ScheduleDateUtils.dateOnly(date);
    if (d.weekday > DateTime.friday) return const [];

    if (d.weekday == DateTime.monday) {
      return [
        // XI IPA 2 — sesuai mockup desain_jadwal_kelas_siswa (Senin)
        _activity(d, 's1', '07:00', '07:45', 'Upacara Bendera', _xiIpa2, _budi),
        _lesson(d, 's2', '07:45', '09:15', 'Matematika Wajib', 'MTK-W', _xiIpa2, _budi),
        _activity(d, 's3', '09:30', '10:15', 'Literasi Pagi', _xiIpa2, _siti),
        _lesson(d, 's4', '10:30', '12:00', 'Fisika', 'FIS-11', _xiIpa2, _dewiA),
        _activity(d, 's5', '13:00', '14:30', 'Ekstrakurikuler Pramuka', _xiIpa2, _hendra),
        // Kelas lain (tidak boleh terlihat oleh siswa/wali XI IPA 2)
        _lesson(d, 's1', '07:45', '09:15', 'Biologi', 'BIO-11', _xiIpa1, _agus),
        _lesson(d, 's2', '09:30', '11:00', 'Matematika Wajib', 'MTK-W', _xiIpa1, _budi),
        _lesson(d, 's3', '11:15', '12:45', 'Matematika Peminatan', 'MTK-PM', _xiIpa1, _budi),
        _lesson(d, 's1', '07:45', '09:15', 'Kimia', 'KIM-12', _xiiIpa1, _dewiK),
        _lesson(d, 's2', '13:15', '14:45', 'Matematika Wajib', 'MTK-W', _xiiIpa1, _budi),
      ];
    }

    // Selasa–Jumat: urutan mapel XI IPA 2 berbeda tiap tanggal.
    const slots = [
      ('07:00', '08:30'),
      ('08:30', '10:00'),
      ('10:15', '11:45'),
      ('12:30', '14:00'),
      ('14:00', '15:30'),
    ];
    final subjects = [
      ('Matematika Wajib', 'MTK-W', _budi),
      ('Fisika', 'FIS-11', _siti),
      ('Bahasa Indonesia', 'BIN-11', _ratna),
      ('Kimia', 'KIM-11', _dewiK),
      ('Informatika', 'INF-11', _hendra),
    ];
    final shift = d.weekday - DateTime.tuesday;
    final result = <ScheduleItem>[];
    for (var i = 0; i < slots.length; i++) {
      final s = subjects[(i + shift) % subjects.length];
      final slot = slots[i];
      // Jumat jam pertama dikonversi menjadi kegiatan sekolah (guru tetap).
      if (d.weekday == DateTime.friday && i == 0) {
        result.add(_activity(d, 's${i + 1}', slot.$1, slot.$2, 'Jumat Bersih', _xiIpa2, s.$3));
      } else {
        result.add(_lesson(d, 's${i + 1}', slot.$1, slot.$2, s.$1, s.$2, _xiIpa2, s.$3));
      }
    }
    result.addAll([
      _lesson(d, 's1', '07:00', '08:30', 'Biologi', 'BIO-11', _xiIpa1, _agus),
      if (d.weekday == DateTime.wednesday)
        _lesson(d, 's2', '10:15', '11:45', 'Matematika Wajib', 'MTK-W', _xiIpa1, _budi),
      _lesson(d, 's1', '08:30', '10:00', 'Kimia', 'KIM-12', _xiiIpa1, _dewiK),
      if (d.weekday == DateTime.thursday)
        _lesson(d, 's2', '12:30', '14:00', 'Matematika Wajib', 'MTK-W', _xiiIpa1, _budi),
    ]);
    return result;
  }

  @override
  Future<ScheduleQueryResult> getSchedules({
    required UserRole role,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    requestCount++;
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (!ScheduleDateUtils.isValidRange(dateFrom, dateTo)) {
      throw const ScheduleInvalidRangeException();
    }
    if (role == UserRole.kurikulum) {
      throw const ScheduleAccessDeniedException();
    }
    if (simulateNetworkError) {
      throw Exception('NETWORK_ERROR');
    }
    if (simulateNoRelation) {
      throw const ScheduleNoRelationException();
    }

    final from = ScheduleDateUtils.dateOnly(dateFrom);
    final to = ScheduleDateUtils.dateOnly(dateTo);

    bool inScope(ScheduleItem item) {
      switch (role) {
        case UserRole.guruMataPelajaran:
          return item.teacherId == loggedInTeacherId;
        case UserRole.waliKelas:
          return item.classId == homeroomClassId;
        case UserRole.siswa:
        case UserRole.siswaInti:
          return item.classId == studentClassId;
        case UserRole.kurikulum:
          return false;
      }
    }

    final items = <ScheduleItem>[];
    if (!simulateEmpty) {
      for (var d = from; !d.isAfter(to); d = ScheduleDateUtils.addDays(d, 1)) {
        items.addAll(_schoolSchedulesOn(d).where(inScope));
      }
    }
    items.sort(ScheduleItem.compare);

    return ScheduleQueryResult(
      scopeLabel: role == UserRole.guruMataPelajaran ? null : _xiIpa2.$2,
      dateFrom: from,
      dateTo: to,
      items: items,
    );
  }
}
