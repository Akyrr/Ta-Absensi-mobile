import '../../../core/constants/role.dart';
import '../models/schedule_model.dart';
import 'mock_schedule_repository.dart';

/// Kontrak Repository F4.3 — Lihat Jadwal (READ ONLY).
///
/// Cakupan data (scope) ditentukan oleh Backend berdasarkan akun yang login
/// (server-side scoping). Mobile TIDAK mengirim `class_id` / `teacher_id`:
/// - Guru       : jadwal dengan teacher_id milik Guru yang login.
/// - Wali Kelas : jadwal kelas yang menjadi tanggung jawabnya.
/// - Siswa      : jadwal kelas siswa yang login.
/// - Siswa Inti : jadwal kelas Siswa Inti yang login.
abstract class ScheduleRepository {
  /// `GET /schedules?date_from=yyyy-MM-dd&date_to=yyyy-MM-dd`
  Future<ScheduleQueryResult> getSchedules({
    required UserRole role,
    required DateTime dateFrom,
    required DateTime dateTo,
  });
}

/// Pengguna belum memiliki relasi kelas/jadwal (berbeda dengan "tidak ada jadwal
/// pada rentang tanggal").
/// - Siswa/Siswa Inti: belum tergabung di kelas.
/// - Wali Kelas: belum ditugaskan sebagai wali kelas.
/// - Guru: belum memiliki jadwal mengajar yang diimpor.
class ScheduleNoRelationException implements Exception {
  final String message;
  const ScheduleNoRelationException([this.message = 'NO_RELATION']);
  @override
  String toString() => 'ScheduleNoRelationException: $message';
}

class ScheduleInvalidRangeException implements Exception {
  const ScheduleInvalidRangeException();
  @override
  String toString() => 'Rentang tanggal tidak valid';
}

class ScheduleAccessDeniedException implements Exception {
  const ScheduleAccessDeniedException();
  @override
  String toString() => 'FORBIDDEN: Role tidak memiliki akses Lihat Jadwal Mobile.';
}

/// Provider repository jadwal. Default memakai MOCK karena endpoint
/// `GET /schedules` belum terdaftar di ApiConfig proyek ini.
/// Ganti ke `ApiScheduleRepository()` ketika Backend siap.
class ScheduleRepositoryProvider {
  ScheduleRepositoryProvider._();

  static ScheduleRepository instance = MockScheduleRepository();
}
