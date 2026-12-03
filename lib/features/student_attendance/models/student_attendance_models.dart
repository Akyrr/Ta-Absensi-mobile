import '../../../core/widgets/app_attachment_preview.dart';

enum StudentAttendanceStatus {
  hadir('Hadir', 'H', 'hadir'),
  izin('Izin', 'I', 'izin'),
  sakit('Sakit', 'S', 'sakit'),
  alpha('Alpha', 'A', 'alpha'),
  dispensasi('Dispensasi', 'D', 'dispensasi');

  final String label;
  final String shortCode;
  final String statusKey;

  const StudentAttendanceStatus(this.label, this.shortCode, this.statusKey);
}

/// Sumber pencatatan baris `student_attendances` sesuai PRD Bagian 6.
enum AttendanceRecordSource {
  ceklisGuru('ceklis_guru', 'Ceklis Guru (F5.1)'),
  fallbackWaliKelas('fallback_wali_kelas', 'Fallback Wali Kelas (F5.2)'),
  autoFromLeaveRequest('auto_from_leave_request', 'Otomatis Form Izin/Sakit (F5.7)'),
  manualEdit('manual_edit', 'Koreksi Manual (F5.3)');

  final String code;
  final String label;

  const AttendanceRecordSource(this.code, this.label);
}

/// Tipe jadwal dari Epic 4 (`pelajaran` vs `kegiatan`).
enum ScheduleType {
  pelajaran('pelajaran', 'Pelajaran'),
  kegiatan('kegiatan', 'Kegiatan Sekolah');

  final String code;
  final String label;

  const ScheduleType(this.code, this.label);
}

/// Status konfirmasi kehadiran guru dari Epic 6.
enum TeacherConfirmationStatus {
  belumTerkonfirmasi('Belum Scan QR / Belum Terkonfirmasi'),
  hadir('Hadir (Terkonfirmasi QR)'),
  guruPengganti('Guru Pengganti (Terkonfirmasi)');

  final String label;

  const TeacherConfirmationStatus(this.label);

  bool get isConfirmed =>
      this == TeacherConfirmationStatus.hadir ||
      this == TeacherConfirmationStatus.guruPengganti;
}

/// Jadwal pelajaran untuk F5.1, F5.2, F5.3, dan F5.4.
class TeachingScheduleSession {
  final String id;
  final String classId;
  final String className;
  final String subjectName;
  final String periodLabel;
  final String timeRange;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final String roomName;
  final String teacherId;
  final String teacherName;
  final ScheduleType type;
  final TeacherConfirmationStatus teacherStatus;
  final bool hasSubstituteDetected;
  final bool isAttendanceRecorded;
  final AttendanceRecordSource? recordedSource;
  final String? recordedByUserId;
  final String? recordedByName;

  const TeachingScheduleSession({
    required this.id,
    required this.classId,
    required this.className,
    required this.subjectName,
    required this.periodLabel,
    required this.timeRange,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.roomName,
    required this.teacherId,
    required this.teacherName,
    this.type = ScheduleType.pelajaran,
    this.teacherStatus = TeacherConfirmationStatus.belumTerkonfirmasi,
    this.hasSubstituteDetected = false,
    this.isAttendanceRecorded = false,
    this.recordedSource,
    this.recordedByUserId,
    this.recordedByName,
  });

  /// Syarat F5.2 Fallback:
  /// (a) jam selesai sudah terlewati
  /// (b) belum ada status kehadiran guru tercatat
  /// (c) tidak ada guru pengganti yang terdeteksi
  bool isEligibleForFallback(DateTime serverNow) {
    return type == ScheduleType.pelajaran &&
        serverNow.isAfter(endTime) &&
        !teacherStatus.isConfirmed &&
        !hasSubstituteDetected &&
        !isAttendanceRecorded;
  }

  TeachingScheduleSession copyWith({
    TeacherConfirmationStatus? teacherStatus,
    bool? hasSubstituteDetected,
    bool? isAttendanceRecorded,
    AttendanceRecordSource? recordedSource,
    String? recordedByUserId,
    String? recordedByName,
  }) {
    return TeachingScheduleSession(
      id: id,
      classId: classId,
      className: className,
      subjectName: subjectName,
      periodLabel: periodLabel,
      timeRange: timeRange,
      date: date,
      startTime: startTime,
      endTime: endTime,
      roomName: roomName,
      teacherId: teacherId,
      teacherName: teacherName,
      type: type,
      teacherStatus: teacherStatus ?? this.teacherStatus,
      hasSubstituteDetected:
          hasSubstituteDetected ?? this.hasSubstituteDetected,
      isAttendanceRecorded: isAttendanceRecorded ?? this.isAttendanceRecorded,
      recordedSource: recordedSource ?? this.recordedSource,
      recordedByUserId: recordedByUserId ?? this.recordedByUserId,
      recordedByName: recordedByName ?? this.recordedByName,
    );
  }
}

/// Baris siswa pada form ceklis F5.1 / F5.2.
class ChecklistStudentRow {
  final String studentId;
  final String nisn;
  final String studentName;
  final StudentAttendanceStatus? initialStatus;
  final bool isAutoFilledFromApprovedLeave;

  const ChecklistStudentRow({
    required this.studentId,
    required this.nisn,
    required this.studentName,
    this.initialStatus,
    this.isAutoFilledFromApprovedLeave = false,
  });
}

/// Data form ceklis F5.1 / F5.2 yang dikembalikan repository.
class ScheduleChecklistFormData {
  final TeachingScheduleSession schedule;
  final List<ChecklistStudentRow> students;
  final bool isFallbackMode;

  const ScheduleChecklistFormData({
    required this.schedule,
    required this.students,
    required this.isFallbackMode,
  });
}

/// Baris `student_attendances` per siswa per jadwal (untuk F5.3 & F5.4).
class StudentScheduleAttendanceRow {
  final String id;
  final String scheduleId;
  final String classId;
  final String className;
  final DateTime date;
  final String periodLabel;
  final String timeRange;
  final String subjectName;
  final String teacherId;
  final String teacherName;
  final String studentId;
  final String studentNisn;
  final String studentName;
  final StudentAttendanceStatus status;
  final AttendanceRecordSource source;
  final String recordedByUserId;
  final String recordedByName;
  final String? note;
  final DateTime updatedAt;
  final StudentAttendanceStatus? previousStatus;

  const StudentScheduleAttendanceRow({
    required this.id,
    required this.scheduleId,
    required this.classId,
    required this.className,
    required this.date,
    required this.periodLabel,
    required this.timeRange,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.studentId,
    required this.studentNisn,
    required this.studentName,
    required this.status,
    required this.source,
    required this.recordedByUserId,
    required this.recordedByName,
    this.note,
    required this.updatedAt,
    this.previousStatus,
  });

  bool get isEdited =>
      source == AttendanceRecordSource.manualEdit || previousStatus != null;

  StudentScheduleAttendanceRow copyWith({
    StudentAttendanceStatus? status,
    AttendanceRecordSource? source,
    String? recordedByUserId,
    String? recordedByName,
    String? note,
    DateTime? updatedAt,
    StudentAttendanceStatus? previousStatus,
  }) {
    return StudentScheduleAttendanceRow(
      id: id,
      scheduleId: scheduleId,
      classId: classId,
      className: className,
      date: date,
      periodLabel: periodLabel,
      timeRange: timeRange,
      subjectName: subjectName,
      teacherId: teacherId,
      teacherName: teacherName,
      studentId: studentId,
      studentNisn: studentNisn,
      studentName: studentName,
      status: status ?? this.status,
      source: source ?? this.source,
      recordedByUserId: recordedByUserId ?? this.recordedByUserId,
      recordedByName: recordedByName ?? this.recordedByName,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      previousStatus: previousStatus ?? this.previousStatus,
    );
  }
}

class LessonAttendanceRecord {
  final String id;
  final DateTime date;
  final String periodLabel;
  final String timeRange;
  final String subjectName;
  final String teacherName;
  final String roomName;
  final StudentAttendanceStatus status;
  final AttendanceRecordSource source;
  final String? note;

  const LessonAttendanceRecord({
    required this.id,
    required this.date,
    required this.periodLabel,
    required this.timeRange,
    required this.subjectName,
    required this.teacherName,
    required this.roomName,
    required this.status,
    this.source = AttendanceRecordSource.ceklisGuru,
    this.note,
  });

  LessonAttendanceRecord copyWith({
    StudentAttendanceStatus? status,
    AttendanceRecordSource? source,
    String? note,
  }) {
    return LessonAttendanceRecord(
      id: id,
      date: date,
      periodLabel: periodLabel,
      timeRange: timeRange,
      subjectName: subjectName,
      teacherName: teacherName,
      roomName: roomName,
      status: status ?? this.status,
      source: source ?? this.source,
      note: note ?? this.note,
    );
  }
}

class DailyAttendanceSummary {
  final DateTime date;
  final List<LessonAttendanceRecord> records;

  const DailyAttendanceSummary({
    required this.date,
    required this.records,
  });

  int countFor(StudentAttendanceStatus status) =>
      records.where((r) => r.status == status).length;

  int get hadirCount => countFor(StudentAttendanceStatus.hadir);
  int get izinCount => countFor(StudentAttendanceStatus.izin);
  int get sakitCount => countFor(StudentAttendanceStatus.sakit);
  int get alphaCount => countFor(StudentAttendanceStatus.alpha);
  int get dispensasiCount => countFor(StudentAttendanceStatus.dispensasi);

  /// F5.10: Satu hari dihitung 1 "hari Alpha" jika proporsi jam pelajaran
  /// berstatus Alpha murni > 75% dari total jam terjadwal hari itu.
  bool get isDailyAlpha {
    if (records.isEmpty) return false;
    return (alphaCount / records.length) > 0.75;
  }

  StudentAttendanceStatus? get primaryIndicatorStatus {
    if (records.isEmpty) return null;
    if (alphaCount > 0) return StudentAttendanceStatus.alpha;
    if (sakitCount > 0) return StudentAttendanceStatus.sakit;
    if (izinCount > 0) return StudentAttendanceStatus.izin;
    if (dispensasiCount > 0) return StudentAttendanceStatus.dispensasi;
    return StudentAttendanceStatus.hadir;
  }

  List<StudentAttendanceStatus> get uniqueStatuses {
    final seen = <StudentAttendanceStatus>{};
    for (final record in records) {
      seen.add(record.status);
    }
    return seen.toList();
  }
}

enum LeaveRequestType {
  izinTidakMasuk(
    'Izin Tidak Masuk',
    'Izin',
    'izin_tidak_masuk',
    StudentAttendanceStatus.izin,
  ),
  izinSakit(
    'Izin Sakit',
    'Sakit',
    'izin_sakit',
    StudentAttendanceStatus.sakit,
  );

  final String label;
  final String shortLabel;
  final String statusKey;
  final StudentAttendanceStatus targetAttendanceStatus;

  const LeaveRequestType(
    this.label,
    this.shortLabel,
    this.statusKey,
    this.targetAttendanceStatus,
  );
}

enum LeaveRequestStatus {
  draft('Draft', 'draft'),
  disetujui('Disetujui', 'disetujui'),
  ditolak('Ditolak', 'ditolak');

  final String label;
  final String statusKey;

  const LeaveRequestStatus(this.label, this.statusKey);
}

class LeaveRequestItem {
  final String id;
  final String studentId;
  final String studentName;
  final String studentNisn;
  final String classId;
  final String className;
  final DateTime date;
  final LeaveRequestType type;
  final String reason;
  final AttachmentFileData attachment;
  final LeaveRequestStatus status;
  final DateTime submittedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final int version;

  const LeaveRequestItem({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentNisn,
    required this.classId,
    required this.className,
    required this.date,
    required this.type,
    required this.reason,
    required this.attachment,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.reviewedBy,
    this.version = 1,
  });

  LeaveRequestItem copyWith({
    LeaveRequestStatus? status,
    DateTime? reviewedAt,
    String? reviewedBy,
    int? version,
  }) {
    return LeaveRequestItem(
      id: id,
      studentId: studentId,
      studentName: studentName,
      studentNisn: studentNisn,
      classId: classId,
      className: className,
      date: date,
      type: type,
      reason: reason,
      attachment: attachment,
      status: status ?? this.status,
      submittedAt: submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      version: version ?? this.version,
    );
  }
}

/// Model ringkas untuk F5.9 Widget Izin/Sakit Sekelas.
/// Secara sengaja TIDAK memuat `reason` maupun `attachment` agar privasi siswa terjaga.
class ClassLeaveSummaryItem {
  final String id;
  final String studentName;
  final String classId;
  final DateTime date;
  final LeaveRequestType type;
  final LeaveRequestStatus status;

  const ClassLeaveSummaryItem({
    required this.id,
    required this.studentName,
    required this.classId,
    required this.date,
    required this.type,
    required this.status,
  });
}

enum PermissionLetterType {
  pulangTatib(
    'Surat Pulang Tatib',
    'Surat keterangan pulang lebih awal dari tata tertib sekolah.',
  ),
  dispensasi(
    'Surat Dispensasi',
    'Surat tugas lomba, kegiatan resmi sekolah, atau organisasi.',
  );

  final String label;
  final String description;

  const PermissionLetterType(this.label, this.description);
}

class ClassmateOption {
  final String studentId;
  final String nisn;
  final String name;
  final String className;

  const ClassmateOption({
    required this.studentId,
    required this.nisn,
    required this.name,
    required this.className,
  });
}

class PermissionLetterRecord {
  final String id;
  final String targetStudentId;
  final String targetStudentName;
  final String targetStudentNisn;
  final String className;
  final String uploadedByName;
  final PermissionLetterType type;
  final String? note;
  final AttachmentFileData attachment;
  final DateTime uploadedAt;

  const PermissionLetterRecord({
    required this.id,
    required this.targetStudentId,
    required this.targetStudentName,
    required this.targetStudentNisn,
    required this.className,
    required this.uploadedByName,
    required this.type,
    this.note,
    required this.attachment,
    required this.uploadedAt,
  });
}

enum ReportPeriodPreset {
  mingguIni('Minggu Ini'),
  bulanIni('Bulan Ini'),
  kustom('Rentang Tanggal');

  final String label;

  const ReportPeriodPreset(this.label);
}

class StudentAttendanceRecap {
  final String studentId;
  final String nisn;
  final String studentName;
  final int hadir;
  final int izin;
  final int sakit;
  final int alpha;
  final int dispensasi;
  final int accumulatedAlphaDays;

  const StudentAttendanceRecap({
    required this.studentId,
    required this.nisn,
    required this.studentName,
    required this.hadir,
    required this.izin,
    required this.sakit,
    required this.alpha,
    required this.dispensasi,
    this.accumulatedAlphaDays = 0,
  });

  int get totalSessions => hadir + izin + sakit + alpha + dispensasi;

  StudentAttendanceRecap copyWith({
    int? hadir,
    int? izin,
    int? sakit,
    int? alpha,
    int? dispensasi,
    int? accumulatedAlphaDays,
  }) {
    return StudentAttendanceRecap(
      studentId: studentId,
      nisn: nisn,
      studentName: studentName,
      hadir: hadir ?? this.hadir,
      izin: izin ?? this.izin,
      sakit: sakit ?? this.sakit,
      alpha: alpha ?? this.alpha,
      dispensasi: dispensasi ?? this.dispensasi,
      accumulatedAlphaDays: accumulatedAlphaDays ?? this.accumulatedAlphaDays,
    );
  }
}

class ClassAttendanceReport {
  final String classId;
  final String className;
  final String homeroomTeacher;
  final DateTime startDate;
  final DateTime endDate;
  final List<StudentAttendanceRecap> students;

  const ClassAttendanceReport({
    required this.classId,
    required this.className,
    required this.homeroomTeacher,
    required this.startDate,
    required this.endDate,
    required this.students,
  });

  int get totalHadir => students.fold(0, (sum, s) => sum + s.hadir);
  int get totalIzin => students.fold(0, (sum, s) => sum + s.izin);
  int get totalSakit => students.fold(0, (sum, s) => sum + s.sakit);
  int get totalAlpha => students.fold(0, (sum, s) => sum + s.alpha);
  int get totalDispensasi => students.fold(0, (sum, s) => sum + s.dispensasi);
  int get totalAll =>
      totalHadir + totalIzin + totalSakit + totalAlpha + totalDispensasi;

  double get attendanceRatePercent {
    if (totalAll == 0) return 0;
    return ((totalHadir + totalDispensasi) / totalAll) * 100;
  }
}

/// F5.10 — Tabel `alpha_warning_logs` (`UNIQUE(student_id, academic_year_id, threshold)`).
class AlphaWarningLog {
  final String id;
  final String studentId;
  final String studentName;
  final String academicYearId;
  final int threshold; // 3, 5, atau 9
  final DateTime triggeredAt;

  const AlphaWarningLog({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.academicYearId,
    required this.threshold,
    required this.triggeredAt,
  });
}

/// F5.10 — Ringkasan akumulasi hari Alpha per siswa pada tahun ajaran aktif.
class StudentAlphaWarningSummary {
  final String studentId;
  final String studentName;
  final String studentNisn;
  final String academicYearName;
  final int totalAlphaDays;
  final List<AlphaWarningLog> triggeredLogs;

  const StudentAlphaWarningSummary({
    required this.studentId,
    required this.studentName,
    required this.studentNisn,
    required this.academicYearName,
    required this.totalAlphaDays,
    required this.triggeredLogs,
  });

  int? get highestThresholdReached {
    if (totalAlphaDays >= 9) return 9;
    if (totalAlphaDays >= 5) return 5;
    if (totalAlphaDays >= 3) return 3;
    return null;
  }

  bool get hasWarning => totalAlphaDays >= 3;
}

/// Event Log yang dihasilkan Epic 5 untuk diserahkan ke Epic 13 (Log Aktivitas).
class AttendanceActivityEvent {
  final String eventCode;
  final String actorName;
  final String description;
  final DateTime timestamp;

  const AttendanceActivityEvent({
    required this.eventCode,
    required this.actorName,
    required this.description,
    required this.timestamp,
  });
}

class AttendanceRepositoryException implements Exception {
  final String code;
  final String message;

  const AttendanceRepositoryException(this.code, this.message);

  @override
  String toString() => 'AttendanceRepositoryException($code): $message';
}
