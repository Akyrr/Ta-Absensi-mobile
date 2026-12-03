import 'package:flutter/foundation.dart';

import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../models/student_attendance_models.dart';

abstract class StudentAttendanceRepository extends ChangeNotifier {
  static const int maxAttachmentBytes = 5 * 1024 * 1024;
  static const int leaveCutoffHour = 9;
  static const int leaveCutoffMinute = 0;

  /// Waktu referensi server (atau mock clock saat backend belum tersedia).
  DateTime currentServerTime();

  String get currentClassId;
  String get currentClassName;
  String get currentStudentId;
  String get currentStudentName;
  String get currentHomeroomTeacherName;
  String get currentSubjectTeacherId;
  String get currentSubjectTeacherName;
  String get currentAcademicYearName;

  /// Log aktivitas Epic 5 (untuk diteruskan ke Epic 13).
  List<AttendanceActivityEvent> get activityEventLogs;

  // ============================================================
  // F5.1 & F5.2 — INPUT ABSENSI GURU & FALLBACK WALI KELAS
  // ============================================================

  /// Daftar jadwal mengajar untuk Guru Mata Pelajaran (F5.1).
  Future<List<TeachingScheduleSession>> getTeacherSchedules({
    required UserRole? role,
    DateTime? date,
  });

  /// Daftar jadwal kelas binaan untuk Wali Kelas beserta status syarat fallback (F5.2).
  Future<List<TeachingScheduleSession>> getHomeroomSchedulesForFallback({
    required UserRole? role,
    DateTime? date,
  });

  /// Membuka form ceklis F5.1 (Guru) atau F5.2 (Fallback Wali Kelas).
  /// Mengisi otomatis status awal siswa yang memiliki Izin/Sakit Disetujui hari itu.
  Future<ScheduleChecklistFormData> getScheduleChecklistForm({
    required UserRole? role,
    required String scheduleId,
    required bool isFallbackMode,
  });

  /// Menyimpan form ceklis F5.1 (source = ceklis_guru) atau F5.2 (source = fallback_wali_kelas).
  /// Wajib mencakup seluruh siswa aktif di kelas tersebut.
  Future<Map<StudentAttendanceStatus, int>> submitScheduleChecklist({
    required UserRole? role,
    required String scheduleId,
    required bool isFallbackMode,
    required Map<String, StudentAttendanceStatus?> statusesByStudentId,
  });

  /// Helper simulasi konfirmasi kehadiran guru dari Epic 6 (khusus pengujian UI/QA).
  void simulateTeacherConfirmation({
    required String scheduleId,
    required TeacherConfirmationStatus status,
    bool hasSubstituteDetected = false,
  });

  // ============================================================
  // F5.3 — EDIT ABSENSI SISWA (GURU & WALI KELAS)
  // ============================================================

  /// Mengubah satu baris absensi siswa dengan optimistic locking (`expectedUpdatedAt`).
  Future<StudentScheduleAttendanceRow> updateStudentAttendanceRow({
    required UserRole? role,
    required String attendanceRowId,
    required StudentAttendanceStatus newStatus,
    required DateTime expectedUpdatedAt,
    String? note,
  });

  // ============================================================
  // F5.4 — LIHAT & FILTER ABSENSI SISWA (SELURUH ROLE MOBILE)
  // ============================================================

  /// F5.4 (Siswa & Siswa Inti): Riwayat absensi per jam pelajaran dalam satu bulan.
  Future<Map<DateTime, DailyAttendanceSummary>> getMyMonthlyAttendance({
    required UserRole? role,
    required int year,
    required int month,
  });

  /// F5.4 (Guru & Wali Kelas): Daftar baris absensi kelas per tanggal/jadwal/status.
  Future<List<StudentScheduleAttendanceRow>> getClassAttendanceRows({
    required UserRole? role,
    required DateTime date,
    String? scheduleId,
    StudentAttendanceStatus? statusFilter,
    String? studentSearchQuery,
  });

  // ============================================================
  // F5.5 — REKAP & EXPORT ABSENSI
  // ============================================================

  /// F5.5: Rekap absensi kelas binaan (Wali Kelas) atau kelas ajaran (Guru) berdasarkan rentang tanggal.
  Future<ClassAttendanceReport> getHomeroomAttendanceReport({
    required UserRole? role,
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Mencatat event ATTENDANCE_EXPORTED saat pengguna mengekspor Excel (.xlsx).
  void recordExportEvent({
    required UserRole? role,
    required DateTime startDate,
    required DateTime endDate,
  });

  // ============================================================
  // F5.6 — PENGAJUAN IZIN & SAKIT SISWA
  // ============================================================

  /// F5.6: Daftar pengajuan izin/sakit pribadi siswa.
  Future<List<LeaveRequestItem>> getMyLeaveRequests({required UserRole? role});

  /// F5.6: Ajukan izin/sakit baru (validasi cutoff 09:00, file <= 5MB, 1 Draft/hari).
  Future<LeaveRequestItem> submitLeaveRequest({
    required UserRole? role,
    required LeaveRequestType type,
    required String reason,
    required AttachmentFileData attachment,
  });

  // ============================================================
  // F5.7 — PERSETUJUAN IZIN & SAKIT WALI KELAS
  // ============================================================

  /// F5.7: Daftar pengajuan izin/sakit siswa di kelas binaan Wali Kelas.
  Future<List<LeaveRequestItem>> getHomeroomLeaveRequests({
    required UserRole? role,
  });

  /// F5.7: Detail pengajuan izin/sakit (untuk Wali Kelas).
  Future<LeaveRequestItem> getLeaveRequestDetail({
    required UserRole? role,
    required String requestId,
  });

  /// Mengecek apakah siswa sudah memiliki absensi manual pada tanggal pengajuan (Skenario Edge E1).
  bool hasManualAttendanceOnDate({
    required String studentId,
    required DateTime date,
  });

  /// F5.7: Setujui atau tolak pengajuan Draft (dengan pengecekan versi/konflik).
  Future<LeaveRequestItem> reviewLeaveRequest({
    required UserRole? role,
    required String requestId,
    required bool approve,
    required int expectedVersion,
  });

  /// Badge jumlah pengajuan Draft aktif milik Wali Kelas.
  int get homeroomDraftCount;

  // ============================================================
  // F5.8 — UPLOAD SURAT PULANG & DISPENSASI
  // ============================================================

  /// F5.8: Daftar siswa satu kelas untuk dropdown upload surat oleh Siswa Inti.
  Future<List<ClassmateOption>> getClassmatesForPermissionLetter({
    required UserRole? role,
  });

  /// F5.8: Riwayat surat pulang tatib / dispensasi (dapat dilihat Siswa Inti, Wali Kelas, Guru).
  Future<List<PermissionLetterRecord>> getPermissionLetters({
    required UserRole? role,
  });

  /// F5.8: Unggah surat pulang tatib atau dispensasi (khusus Siswa Inti).
  Future<PermissionLetterRecord> uploadPermissionLetter({
    required UserRole? role,
    required PermissionLetterType type,
    required String targetStudentId,
    required AttachmentFileData attachment,
    String? note,
  });

  // ============================================================
  // F5.9 — WIDGET IZIN / SAKIT SEKELAS
  // ============================================================

  /// F5.9: Ringkasan pengajuan izin/sakit sekelas hari ini (tanpa keterangan & bukti).
  Future<List<ClassLeaveSummaryItem>> getTodayClassLeaveSummaries({
    required UserRole? role,
  });

  // ============================================================
  // F5.10 — PERINGATAN AKUMULASI ALPHA
  // ============================================================

  /// F5.10: Ringkasan akumulasi hari Alpha per siswa pada tahun ajaran aktif.
  Map<String, StudentAlphaWarningSummary> get alphaWarningSummariesByStudent;

  /// F5.10: Mengambil ringkasan peringatan Alpha untuk seorang siswa.
  StudentAlphaWarningSummary? getAlphaWarningForStudent(String studentId);
}
