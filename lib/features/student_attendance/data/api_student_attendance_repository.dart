import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../models/student_attendance_models.dart';
import 'student_attendance_repository.dart';

/// Kerangka adapter API untuk integrasi Backend EPIC 5 (Student Attendance)
/// sesuai Kontrak API Bagian 5 PRD EPIC 5:
/// - GET    /schedules/{id}/attendance-form
/// - POST   /schedules/{id}/attendances
/// - PATCH  /attendances/{id}
/// - GET    /attendances
/// - GET    /attendances/recap
/// - GET    /attendances/export
/// - POST   /leave-requests
/// - GET    /leave-requests
/// - PATCH  /leave-requests/{id}/approve
/// - PATCH  /leave-requests/{id}/reject
/// - POST   /permission-letters
/// - GET    /permission-letters
class ApiStudentAttendanceRepository extends StudentAttendanceRepository {
  final http.Client client;
  final FlutterSecureStorage storage;

  ApiStudentAttendanceRepository({
    http.Client? client,
    FlutterSecureStorage? storage,
  }) : client = client ?? http.Client(),
       storage = storage ?? const FlutterSecureStorage();

  @override
  String get currentClassId => '';

  @override
  String get currentClassName => '';

  @override
  String get currentHomeroomTeacherName => '';

  @override
  String get currentStudentId => '';

  @override
  String get currentStudentName => '';

  @override
  String get currentSubjectTeacherId => '';

  @override
  String get currentSubjectTeacherName => '';

  @override
  String get currentAcademicYearName => '2026/2027';

  @override
  List<AttendanceActivityEvent> get activityEventLogs => const [];

  @override
  DateTime currentServerTime() => DateTime.now();

  @override
  int get homeroomDraftCount => 0;

  @override
  Map<String, StudentAlphaWarningSummary> get alphaWarningSummariesByStudent =>
      const {};

  @override
  StudentAlphaWarningSummary? getAlphaWarningForStudent(String studentId) =>
      null;

  @override
  Future<List<TeachingScheduleSession>> getTeacherSchedules({
    required UserRole? role,
    DateTime? date,
  }) {
    throw UnimplementedError(
      'Menunggu endpoint jadwal guru & status kehadiran Epic 6 tersedia di Backend.',
    );
  }

  @override
  Future<List<TeachingScheduleSession>> getHomeroomSchedulesForFallback({
    required UserRole? role,
    DateTime? date,
  }) {
    throw UnimplementedError(
      'Menunggu endpoint jadwal fallback Wali Kelas (F5.2) tersedia di Backend.',
    );
  }

  @override
  Future<ScheduleChecklistFormData> getScheduleChecklistForm({
    required UserRole? role,
    required String scheduleId,
    required bool isFallbackMode,
  }) {
    throw UnimplementedError(
      'GET /schedules/$scheduleId/attendance-form belum tersedia di Backend.',
    );
  }

  @override
  Future<Map<StudentAttendanceStatus, int>> submitScheduleChecklist({
    required UserRole? role,
    required String scheduleId,
    required bool isFallbackMode,
    required Map<String, StudentAttendanceStatus?> statusesByStudentId,
  }) {
    throw UnimplementedError(
      'POST /schedules/$scheduleId/attendances belum tersedia di Backend.',
    );
  }

  @override
  void simulateTeacherConfirmation({
    required String scheduleId,
    required TeacherConfirmationStatus status,
    bool hasSubstituteDetected = false,
  }) {}

  @override
  Future<StudentScheduleAttendanceRow> updateStudentAttendanceRow({
    required UserRole? role,
    required String attendanceRowId,
    required StudentAttendanceStatus newStatus,
    required DateTime expectedUpdatedAt,
    String? note,
  }) {
    throw UnimplementedError(
      'PATCH /attendances/$attendanceRowId belum tersedia di Backend.',
    );
  }

  @override
  Future<Map<DateTime, DailyAttendanceSummary>> getMyMonthlyAttendance({
    required UserRole? role,
    required int year,
    required int month,
  }) {
    throw UnimplementedError(
      'GET /attendances (F5.4 Siswa) belum tersedia di Backend.',
    );
  }

  @override
  Future<List<StudentScheduleAttendanceRow>> getClassAttendanceRows({
    required UserRole? role,
    required DateTime date,
    String? scheduleId,
    StudentAttendanceStatus? statusFilter,
    String? studentSearchQuery,
  }) {
    throw UnimplementedError(
      'GET /attendances (F5.4 Kelas) belum tersedia di Backend.',
    );
  }

  @override
  Future<List<LeaveRequestItem>> getMyLeaveRequests({required UserRole? role}) {
    throw UnimplementedError('GET /leave-requests belum tersedia di Backend.');
  }

  @override
  Future<LeaveRequestItem> submitLeaveRequest({
    required UserRole? role,
    required LeaveRequestType type,
    required String reason,
    required AttachmentFileData attachment,
  }) {
    throw UnimplementedError('POST /leave-requests belum tersedia di Backend.');
  }

  @override
  Future<List<ClassLeaveSummaryItem>> getTodayClassLeaveSummaries({
    required UserRole? role,
  }) {
    throw UnimplementedError(
      'GET /leave-requests (widget F5.9) belum tersedia di Backend.',
    );
  }

  @override
  Future<List<ClassmateOption>> getClassmatesForPermissionLetter({
    required UserRole? role,
  }) {
    throw UnimplementedError(
      'Endpoint daftar siswa sekelas (F5.8) belum tersedia di Backend.',
    );
  }

  @override
  Future<List<PermissionLetterRecord>> getPermissionLetters({
    required UserRole? role,
  }) {
    throw UnimplementedError(
      'GET /permission-letters belum tersedia di Backend.',
    );
  }

  @override
  Future<PermissionLetterRecord> uploadPermissionLetter({
    required UserRole? role,
    required PermissionLetterType type,
    required String targetStudentId,
    required AttachmentFileData attachment,
    String? note,
  }) {
    throw UnimplementedError(
      'POST /permission-letters belum tersedia di Backend.',
    );
  }

  @override
  Future<List<LeaveRequestItem>> getHomeroomLeaveRequests({
    required UserRole? role,
  }) {
    throw UnimplementedError(
      'GET /leave-requests (Wali Kelas F5.7) belum tersedia di Backend.',
    );
  }

  @override
  Future<LeaveRequestItem> getLeaveRequestDetail({
    required UserRole? role,
    required String requestId,
  }) {
    throw UnimplementedError(
      'GET /leave-requests/$requestId belum tersedia di Backend.',
    );
  }

  @override
  bool hasManualAttendanceOnDate({
    required String studentId,
    required DateTime date,
  }) => false;

  @override
  Future<LeaveRequestItem> reviewLeaveRequest({
    required UserRole? role,
    required String requestId,
    required bool approve,
    required int expectedVersion,
  }) {
    throw UnimplementedError(
      'PATCH /leave-requests/$requestId/${approve ? "approve" : "reject"} belum tersedia di Backend.',
    );
  }

  @override
  Future<ClassAttendanceReport> getHomeroomAttendanceReport({
    required UserRole? role,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    throw UnimplementedError(
      'GET /attendances/recap belum tersedia di Backend.',
    );
  }

  @override
  void recordExportEvent({
    required UserRole? role,
    required DateTime startDate,
    required DateTime endDate,
  }) {}
}
