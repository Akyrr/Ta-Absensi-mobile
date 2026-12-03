import '../../../core/constants/role.dart';
import '../../../core/widgets/app_attachment_preview.dart';
import '../models/student_attendance_models.dart';
import '../utils/attendance_date_utils.dart';
import 'student_attendance_repository.dart';

class MockStudentAttendanceRepository extends StudentAttendanceRepository {
  final DateTime Function() _clock;
  final Duration simulatedLatency;

  MockStudentAttendanceRepository({
    DateTime Function()? clock,
    this.simulatedLatency = const Duration(milliseconds: 220),
  }) : _clock = clock ?? DateTime.now {
    _seedInitialData();
  }

  @override
  String get currentClassId => 'cls_XII_RPL_1';

  @override
  String get currentClassName => 'XII RPL 1';

  @override
  String get currentStudentId => 'stu_005';

  @override
  String get currentStudentName => 'Alfin Mochamad';

  @override
  String get currentHomeroomTeacherName => 'Bambang Sugeng, S.Pd';

  @override
  String get currentSubjectTeacherId => 'tch_001';

  @override
  String get currentSubjectTeacherName => 'Drs. Mochamad Arifin, S.Kom';

  @override
  String get currentAcademicYearName => '2026/2027';

  static const String _academicYearId = 'ay_2026_2027';

  final List<ClassmateOption> _classmates = const [
    ClassmateOption(
      studentId: 'stu_001',
      nisn: '0054000001',
      name: 'Achmad Rizky Pratama',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_002',
      nisn: '0054000002',
      name: 'Aditya Bagus Saputra',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_004',
      nisn: '0054000004',
      name: 'Aisyah Nur Rahmawati',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_005',
      nisn: '0054000005',
      name: 'Alfin Mochamad',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_006',
      nisn: '0054000006',
      name: 'Ananda Dwi Lestari',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_008',
      nisn: '0054000008',
      name: 'Arya Bima Sena',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_012',
      nisn: '0054000012',
      name: 'Citra Kirana Putri',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_015',
      nisn: '0054000015',
      name: 'Dimas Aditya Permana',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_026',
      nisn: '0054000026',
      name: 'Nabila Azzahra',
      className: 'XII RPL 1',
    ),
    ClassmateOption(
      studentId: 'stu_029',
      nisn: '0054000029',
      name: 'Reza Rahardian',
      className: 'XII RPL 1',
    ),
  ];

  final Map<DateTime, List<LessonAttendanceRecord>> _myLessonsByDate = {};
  final List<TeachingScheduleSession> _schedules = [];
  final List<StudentScheduleAttendanceRow> _classAttendanceRows = [];
  final List<LeaveRequestItem> _leaveRequests = [];
  final List<PermissionLetterRecord> _permissionLetters = [];
  final List<AttendanceActivityEvent> _activityEvents = [];

  // Penyimpanan status kehadiran harian per siswa untuk perhitungan F5.10
  final Map<String, Map<DateTime, List<StudentAttendanceStatus>>>
  _studentDailyStatuses = {};
  final List<AlphaWarningLog> _alphaWarningLogs = [];
  final Map<String, StudentAlphaWarningSummary> _alphaSummaries = {};

  @override
  DateTime currentServerTime() => _clock();

  @override
  List<AttendanceActivityEvent> get activityEventLogs =>
      List<AttendanceActivityEvent>.unmodifiable(_activityEvents);

  @override
  int get homeroomDraftCount => _leaveRequests
      .where(
        (item) =>
            item.classId == currentClassId &&
            item.status == LeaveRequestStatus.draft,
      )
      .length;

  @override
  Map<String, StudentAlphaWarningSummary> get alphaWarningSummariesByStudent =>
      Map<String, StudentAlphaWarningSummary>.unmodifiable(_alphaSummaries);

  @override
  StudentAlphaWarningSummary? getAlphaWarningForStudent(String studentId) =>
      _alphaSummaries[studentId];

  void _logEvent(String code, String actor, String description) {
    _activityEvents.insert(
      0,
      AttendanceActivityEvent(
        eventCode: code,
        actorName: actor,
        description: description,
        timestamp: _clock(),
      ),
    );
  }

  void _seedInitialData() {
    final now = _clock();
    final today = AttendanceDateUtils.dateOnly(now);
    final yesterday = today.subtract(const Duration(days: 1));

    // 1. Seed riwayat pelajaran pribadi Alfin Mochamad (F5.4 Siswa)
    final start = DateTime(today.year, today.month - 1, 1);
    final end = DateTime(today.year, today.month + 1, 0);

    for (
      var day = start;
      !day.isAfter(end);
      day = day.add(const Duration(days: 1))
    ) {
      if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
        continue;
      }
      if (day.isAfter(today)) {
        continue;
      }

      final records = _buildDailyScheduleFor(day);
      if (day == yesterday) {
        _myLessonsByDate[day] = records
            .map((r) => r.copyWith(status: StudentAttendanceStatus.hadir))
            .toList();
      } else if (day.day == 4 && day.month == today.month) {
        _myLessonsByDate[day] = records
            .map((r) => r.copyWith(status: StudentAttendanceStatus.sakit))
            .toList();
      } else if (day.day == 11 && day.month == today.month) {
        _myLessonsByDate[day] = records
            .map((r) => r.copyWith(status: StudentAttendanceStatus.izin))
            .toList();
      } else if (day.day == 16 && day.month == today.month) {
        _myLessonsByDate[day] = [
          records[0].copyWith(status: StudentAttendanceStatus.hadir),
          records[1].copyWith(status: StudentAttendanceStatus.dispensasi),
          records[2].copyWith(status: StudentAttendanceStatus.dispensasi),
          if (records.length > 3)
            records[3].copyWith(status: StudentAttendanceStatus.dispensasi),
        ];
      } else if (day.day == 19 && day.month == today.month) {
        _myLessonsByDate[day] = [
          records[0].copyWith(status: StudentAttendanceStatus.hadir),
          records[1].copyWith(status: StudentAttendanceStatus.hadir),
          records[2].copyWith(status: StudentAttendanceStatus.alpha),
          if (records.length > 3)
            records[3].copyWith(status: StudentAttendanceStatus.hadir),
        ];
      } else {
        _myLessonsByDate[day] = records;
      }
    }

    // 2. Seed pengajuan izin/sakit (3 Draft hari ini, 1 Disetujui hari ini, 2 riwayat)
    _leaveRequests.addAll([
      LeaveRequestItem(
        id: 'lr_001',
        studentId: 'stu_004',
        studentName: 'Aisyah Nur Rahmawati',
        studentNisn: '0054000004',
        classId: currentClassId,
        className: currentClassName,
        date: today,
        type: LeaveRequestType.izinSakit,
        reason:
            'Demam tinggi sejak tadi malam dan sedang menjalani pemeriksaan di puskesmas.',
        attachment: const AttachmentFileData(
          fileName: 'surat_dokter_aisyah.jpg',
          extension: 'jpg',
          sizeBytes: 642310,
          isMockSample: true,
        ),
        status: LeaveRequestStatus.draft,
        submittedAt: today.add(const Duration(hours: 6, minutes: 45)),
      ),
      LeaveRequestItem(
        id: 'lr_002',
        studentId: 'stu_008',
        studentName: 'Arya Bima Sena',
        studentNisn: '0054000008',
        classId: currentClassId,
        className: currentClassName,
        date: today,
        type: LeaveRequestType.izinTidakMasuk,
        reason:
            'Mengikuti upacara adat keluarga di luar kota dan sudah seizin orang tua.',
        attachment: const AttachmentFileData(
          fileName: 'surat_izin_orangtua_arya.jpg',
          extension: 'jpg',
          sizeBytes: 518920,
          isMockSample: true,
        ),
        status: LeaveRequestStatus.draft,
        submittedAt: today.add(const Duration(hours: 7, minutes: 12)),
      ),
      LeaveRequestItem(
        id: 'lr_003',
        studentId: 'stu_015',
        studentName: 'Dimas Aditya Permana',
        studentNisn: '0054000015',
        classId: currentClassId,
        className: currentClassName,
        date: today,
        type: LeaveRequestType.izinSakit,
        reason: 'Sakit perut dan pusing, disarankan istirahat oleh dokter.',
        attachment: const AttachmentFileData(
          fileName: 'resep_klinik_dimas.pdf',
          extension: 'pdf',
          sizeBytes: 389120,
          isMockSample: true,
        ),
        status: LeaveRequestStatus.draft,
        submittedAt: today.add(const Duration(hours: 7, minutes: 50)),
      ),
      LeaveRequestItem(
        id: 'lr_004',
        studentId: 'stu_012',
        studentName: 'Citra Kirana Putri',
        studentNisn: '0054000012',
        classId: currentClassId,
        className: currentClassName,
        date: today,
        type: LeaveRequestType.izinTidakMasuk,
        reason: 'Mengurus perpanjangan KTP & administrasi kependudukan.',
        attachment: const AttachmentFileData(
          fileName: 'bukti_antrian_disdukcapil.jpg',
          extension: 'jpg',
          sizeBytes: 420410,
          isMockSample: true,
        ),
        status: LeaveRequestStatus.disetujui,
        submittedAt: today.add(const Duration(hours: 6, minutes: 20)),
        reviewedAt: today.add(const Duration(hours: 7, minutes: 30)),
        reviewedBy: currentHomeroomTeacherName,
        version: 2,
      ),
      LeaveRequestItem(
        id: 'lr_005',
        studentId: 'stu_005',
        studentName: currentStudentName,
        studentNisn: '0054000005',
        classId: currentClassId,
        className: currentClassName,
        date: today.subtract(const Duration(days: 7)),
        type: LeaveRequestType.izinTidakMasuk,
        reason: 'Keperluan keluarga mendadak di Malang.',
        attachment: const AttachmentFileData(
          fileName: 'surat_izin_alfin.jpg',
          extension: 'jpg',
          sizeBytes: 482000,
          isMockSample: true,
        ),
        status: LeaveRequestStatus.disetujui,
        submittedAt: today.subtract(const Duration(days: 7, hours: -7)),
        reviewedAt: today.subtract(const Duration(days: 7, hours: -8)),
        reviewedBy: currentHomeroomTeacherName,
        version: 2,
      ),
      LeaveRequestItem(
        id: 'lr_006',
        studentId: 'stu_005',
        studentName: currentStudentName,
        studentNisn: '0054000005',
        classId: currentClassId,
        className: currentClassName,
        date: today.subtract(const Duration(days: 15)),
        type: LeaveRequestType.izinSakit,
        reason: 'Flu berat dan radang tenggorokan.',
        attachment: const AttachmentFileData(
          fileName: 'surat_sakit_lampau.jpg',
          extension: 'jpg',
          sizeBytes: 390110,
          isMockSample: true,
        ),
        status: LeaveRequestStatus.ditolak,
        submittedAt: today.subtract(const Duration(days: 15, hours: -8)),
        reviewedAt: today.subtract(const Duration(days: 15, hours: -9)),
        reviewedBy: currentHomeroomTeacherName,
        version: 2,
      ),
    ]);

    // 3. Seed surat pulang/dispensasi (F5.8)
    _permissionLetters.addAll([
      PermissionLetterRecord(
        id: 'pl_001',
        targetStudentId: 'stu_008',
        targetStudentName: 'Arya Bima Sena',
        targetStudentNisn: '0054000008',
        className: currentClassName,
        uploadedByName: currentStudentName,
        type: PermissionLetterType.dispensasi,
        note: 'Mengikuti seleksi LKS Web Technologies tingkat provinsi.',
        attachment: const AttachmentFileData(
          fileName: 'surat_dispensasi_lks_arya.pdf',
          extension: 'pdf',
          sizeBytes: 712400,
          isMockSample: true,
        ),
        uploadedAt: today.subtract(const Duration(days: 2, hours: -10)),
      ),
      PermissionLetterRecord(
        id: 'pl_002',
        targetStudentId: 'stu_026',
        targetStudentName: 'Nabila Azzahra',
        targetStudentNisn: '0054000026',
        className: currentClassName,
        uploadedByName: currentStudentName,
        type: PermissionLetterType.pulangTatib,
        note: 'Diizinkan pulang jam ke-6 oleh guru piket tatib.',
        attachment: const AttachmentFileData(
          fileName: 'surat_pulang_tatib_nabila.jpg',
          extension: 'jpg',
          sizeBytes: 512080,
          isMockSample: true,
        ),
        uploadedAt: today.subtract(const Duration(days: 1, hours: -11)),
      ),
    ]);

    // 4. Seed jadwal pelajaran (F5.1 & F5.2)
    final sch1 = TeachingScheduleSession(
      id: 'sch_today_1',
      classId: currentClassId,
      className: currentClassName,
      subjectName: 'Pemrograman Web & Perangkat Bergerak',
      periodLabel: 'Jam ke 1 - 2',
      timeRange: '07:00 - 08:30',
      date: today,
      startTime: today.add(const Duration(hours: 7)),
      endTime: today.add(const Duration(hours: 8, minutes: 30)),
      roomName: 'Lab Komputer RPL 1',
      teacherId: currentSubjectTeacherId,
      teacherName: currentSubjectTeacherName,
      teacherStatus: TeacherConfirmationStatus.hadir,
      isAttendanceRecorded: true,
      recordedSource: AttendanceRecordSource.ceklisGuru,
      recordedByUserId: currentSubjectTeacherId,
      recordedByName: currentSubjectTeacherName,
    );

    final sch2 = TeachingScheduleSession(
      id: 'sch_today_2',
      classId: currentClassId,
      className: currentClassName,
      subjectName: 'Basis Data Terdistribusi',
      periodLabel: 'Jam ke 3 - 4',
      timeRange: '08:30 - 10:00',
      date: today,
      startTime: today.add(const Duration(hours: 8, minutes: 30)),
      endTime: today.add(const Duration(hours: 10)),
      roomName: 'Lab Komputer RPL 2',
      teacherId: currentSubjectTeacherId,
      teacherName: currentSubjectTeacherName,
      teacherStatus: TeacherConfirmationStatus.hadir,
      isAttendanceRecorded: false,
    );

    // Jadwal ke-3 memenuhi 3 syarat Fallback F5.2:
    // jam selesai sudah lewat (endTime di masa lalu terhadap clock),
    // belum ada konfirmasi kehadiran guru, dan tidak ada guru pengganti.
    final fallbackEnd = now.subtract(const Duration(minutes: 25));
    final fallbackStart = fallbackEnd.subtract(const Duration(minutes: 90));
    final sch3Fallback = TeachingScheduleSession(
      id: 'sch_today_3',
      classId: currentClassId,
      className: currentClassName,
      subjectName: 'Matematika Terapan',
      periodLabel: 'Jam ke 5 - 6',
      timeRange: '06:00 - 07:30',
      date: today,
      startTime: fallbackStart,
      endTime: fallbackEnd,
      roomName: 'Ruang Teori XII RPL 1',
      teacherId: 'tch_002',
      teacherName: 'Dra. Endang Sulastri',
      teacherStatus: TeacherConfirmationStatus.belumTerkonfirmasi,
      hasSubstituteDetected: false,
      isAttendanceRecorded: false,
    );

    final sch4Unconfirmed = TeachingScheduleSession(
      id: 'sch_today_4',
      classId: currentClassId,
      className: currentClassName,
      subjectName: 'Pemodelan Perangkat Lunak (PPL)',
      periodLabel: 'Jam ke 7 - 8',
      timeRange: '12:30 - 14:00',
      date: today,
      startTime: today.add(const Duration(hours: 12, minutes: 30)),
      endTime: today.add(const Duration(hours: 14)),
      roomName: 'Lab Komputer RPL 1',
      teacherId: currentSubjectTeacherId,
      teacherName: currentSubjectTeacherName,
      teacherStatus: TeacherConfirmationStatus.belumTerkonfirmasi,
      isAttendanceRecorded: false,
    );

    final schKegiatan = TeachingScheduleSession(
      id: 'sch_today_kegiatan',
      classId: currentClassId,
      className: currentClassName,
      subjectName: 'Pembinaan Karakter & Literasi Sekolah',
      periodLabel: 'Kegiatan Khusus',
      timeRange: '14:00 - 15:00',
      date: today,
      startTime: today.add(const Duration(hours: 14)),
      endTime: today.add(const Duration(hours: 15)),
      roomName: 'Aula Utama SMK',
      teacherId: currentSubjectTeacherId,
      teacherName: currentSubjectTeacherName,
      type: ScheduleType.kegiatan,
      teacherStatus: TeacherConfirmationStatus.hadir,
    );

    final schYesterday = TeachingScheduleSession(
      id: 'sch_yesterday_1',
      classId: currentClassId,
      className: currentClassName,
      subjectName: 'Pemrograman Web & Perangkat Bergerak',
      periodLabel: 'Jam ke 1 - 2',
      timeRange: '07:00 - 08:30',
      date: yesterday,
      startTime: yesterday.add(const Duration(hours: 7)),
      endTime: yesterday.add(const Duration(hours: 8, minutes: 30)),
      roomName: 'Lab Komputer RPL 1',
      teacherId: currentSubjectTeacherId,
      teacherName: currentSubjectTeacherName,
      teacherStatus: TeacherConfirmationStatus.hadir,
      isAttendanceRecorded: true,
      recordedSource: AttendanceRecordSource.ceklisGuru,
      recordedByUserId: currentSubjectTeacherId,
      recordedByName: currentSubjectTeacherName,
    );

    _schedules.addAll([
      sch1,
      sch2,
      sch3Fallback,
      sch4Unconfirmed,
      schKegiatan,
      schYesterday,
    ]);

    // 5. Seed baris absensi kelas untuk sch_today_1 & sch_yesterday_1 (F5.3 & F5.4)
    _seedRecordedRowsForSchedule(sch1, today.add(const Duration(hours: 8)));
    _seedRecordedRowsForSchedule(
      schYesterday,
      yesterday.add(const Duration(hours: 8)),
    );

    // 6. Seed riwayat Alpha harian untuk F5.10 (ambang 3, 5, dan 9 hari Alpha)
    _seedAlphaHistoryData(today);
    _recomputeAlphaWarnings();
  }

  void _seedRecordedRowsForSchedule(
    TeachingScheduleSession schedule,
    DateTime recordedTime,
  ) {
    for (final student in _classmates) {
      var st = StudentAttendanceStatus.hadir;
      if (student.studentId == 'stu_012' &&
          schedule.date == AttendanceDateUtils.dateOnly(_clock())) {
        st = StudentAttendanceStatus.izin;
      } else if (student.studentId == 'stu_029') {
        st = StudentAttendanceStatus.alpha;
      } else if (student.studentId == 'stu_002') {
        st = StudentAttendanceStatus.alpha;
      }

      _classAttendanceRows.add(
        StudentScheduleAttendanceRow(
          id: 'att_${schedule.id}_${student.studentId}',
          scheduleId: schedule.id,
          classId: schedule.classId,
          className: schedule.className,
          date: schedule.date,
          periodLabel: schedule.periodLabel,
          timeRange: schedule.timeRange,
          subjectName: schedule.subjectName,
          teacherId: schedule.teacherId,
          teacherName: schedule.teacherName,
          studentId: student.studentId,
          studentNisn: student.nisn,
          studentName: student.name,
          status: st,
          source: AttendanceRecordSource.ceklisGuru,
          recordedByUserId: schedule.teacherId,
          recordedByName: schedule.teacherName,
          updatedAt: recordedTime,
        ),
      );
    }
  }

  void _seedAlphaHistoryData(DateTime today) {
    for (final student in _classmates) {
      _studentDailyStatuses[student.studentId] = {};
    }

    // Helper menambahkan N hari Alpha (>75% jam pelajaran berstatus Alpha murni)
    void addPureAlphaDays(String studentId, int daysCount) {
      final map = _studentDailyStatuses[studentId]!;
      for (var i = 1; i <= daysCount; i++) {
        final d = today.subtract(Duration(days: i + 2));
        map[d] = const [
          StudentAttendanceStatus.alpha,
          StudentAttendanceStatus.alpha,
          StudentAttendanceStatus.alpha,
          StudentAttendanceStatus.alpha,
        ];
      }
    }

    // Reza Rahardian: 9 hari Alpha (mencapai ambang 3, 5, 9)
    addPureAlphaDays('stu_029', 9);
    // Aditya Bagus Saputra: 5 hari Alpha (mencapai ambang 3, 5)
    addPureAlphaDays('stu_002', 5);
    // Ananda Dwi Lestari: 3 hari Alpha (mencapai ambang 3)
    addPureAlphaDays('stu_006', 3);
    // Dimas Aditya Permana: 2 hari Alpha (belum mencapai ambang 3)
    addPureAlphaDays('stu_015', 2);
  }

  void _recomputeAlphaWarnings() {
    // Sinkronkan juga baris absensi kelas pada setiap tanggal ke dalam peta harian
    final groupedByStudentDate =
        <String, Map<DateTime, List<StudentAttendanceStatus>>>{};

    for (final entry in _studentDailyStatuses.entries) {
      groupedByStudentDate[entry.key] = {
        for (final dEntry in entry.value.entries)
          dEntry.key: List<StudentAttendanceStatus>.from(dEntry.value),
      };
    }

    // Kelompokkan _classAttendanceRows berdasarkan studentId + date
    final rowsByStudentDate =
        <String, Map<DateTime, List<StudentAttendanceStatus>>>{};
    for (final row in _classAttendanceRows) {
      rowsByStudentDate
          .putIfAbsent(row.studentId, () => {})
          .putIfAbsent(row.date, () => [])
          .add(row.status);
    }

    for (final sEntry in rowsByStudentDate.entries) {
      final targetMap = groupedByStudentDate.putIfAbsent(sEntry.key, () => {});
      for (final dEntry in sEntry.value.entries) {
        targetMap[dEntry.key] = dEntry.value;
      }
    }

    const thresholds = [3, 5, 9];

    for (final student in _classmates) {
      final dailyMap = groupedByStudentDate[student.studentId] ?? {};
      var alphaDaysCount = 0;

      for (final statuses in dailyMap.values) {
        if (statuses.isEmpty) continue;
        final pureAlphaHours = statuses
            .where((s) => s == StudentAttendanceStatus.alpha)
            .length;
        // F5.10 Business Rule: proporsi jam Alpha murni > 75% dari total jam hari itu
        if ((pureAlphaHours / statuses.length) > 0.75) {
          alphaDaysCount++;
        }
      }

      for (final threshold in thresholds) {
        if (alphaDaysCount >= threshold) {
          final alreadyLogged = _alphaWarningLogs.any(
            (log) =>
                log.studentId == student.studentId &&
                log.academicYearId == _academicYearId &&
                log.threshold == threshold,
          );
          if (!alreadyLogged) {
            final newLog = AlphaWarningLog(
              id: 'awl_${student.studentId}_$threshold',
              studentId: student.studentId,
              studentName: student.name,
              academicYearId: _academicYearId,
              threshold: threshold,
              triggeredAt: _clock(),
            );
            _alphaWarningLogs.add(newLog);
            _logEvent(
              'ALPHA_WARNING_TRIGGERED',
              'Sistem Otomatis (F5.10)',
              'Siswa ${student.name} mencapai ambang $threshold hari Alpha pada TA $currentAcademicYearName.',
            );
          }
        }
      }

      final studentLogs =
          _alphaWarningLogs
              .where(
                (l) =>
                    l.studentId == student.studentId &&
                    l.academicYearId == _academicYearId,
              )
              .toList()
            ..sort((a, b) => a.threshold.compareTo(b.threshold));

      _alphaSummaries[student.studentId] = StudentAlphaWarningSummary(
        studentId: student.studentId,
        studentName: student.name,
        studentNisn: student.nisn,
        academicYearName: currentAcademicYearName,
        totalAlphaDays: alphaDaysCount,
        triggeredLogs: studentLogs,
      );
    }
  }

  List<LessonAttendanceRecord> _buildDailyScheduleFor(DateTime day) {
    final weekday = day.weekday;
    if (weekday == DateTime.monday) {
      return [
        LessonAttendanceRecord(
          id: '${day.toIso8601String()}_1',
          date: day,
          periodLabel: 'Jam ke 1 - 2',
          timeRange: '07:00 - 08:30',
          subjectName: 'Pemrograman Web & Perangkat Bergerak',
          teacherName: currentSubjectTeacherName,
          roomName: 'Lab Komputer RPL 1',
          status: StudentAttendanceStatus.hadir,
        ),
        LessonAttendanceRecord(
          id: '${day.toIso8601String()}_2',
          date: day,
          periodLabel: 'Jam ke 3 - 4',
          timeRange: '08:30 - 10:00',
          subjectName: 'Basis Data Terdistribusi',
          teacherName: 'Siti Maryam, S.Kom',
          roomName: 'Lab Komputer RPL 2',
          status: StudentAttendanceStatus.hadir,
        ),
        LessonAttendanceRecord(
          id: '${day.toIso8601String()}_3',
          date: day,
          periodLabel: 'Jam ke 5 - 6',
          timeRange: '10:15 - 11:45',
          subjectName: 'Produk Kreatif & Kewirausahaan',
          teacherName: currentHomeroomTeacherName,
          roomName: 'Ruang Teori XII RPL 1',
          status: StudentAttendanceStatus.hadir,
        ),
        LessonAttendanceRecord(
          id: '${day.toIso8601String()}_4',
          date: day,
          periodLabel: 'Jam ke 7 - 8',
          timeRange: '12:30 - 14:00',
          subjectName: 'Bahasa Inggris Profesi',
          teacherName: 'Nurhayati, M.Pd',
          roomName: 'Ruang Teori XII RPL 1',
          status: StudentAttendanceStatus.hadir,
        ),
      ];
    }

    if (weekday == DateTime.friday) {
      return [
        LessonAttendanceRecord(
          id: '${day.toIso8601String()}_1',
          date: day,
          periodLabel: 'Jam ke 1 - 2',
          timeRange: '07:00 - 08:20',
          subjectName: 'Pendidikan Agama & Budi Pekerti',
          teacherName: 'Ahmad Fauzi, M.Ag',
          roomName: 'Ruang Teori XII RPL 1',
          status: StudentAttendanceStatus.hadir,
        ),
        LessonAttendanceRecord(
          id: '${day.toIso8601String()}_2',
          date: day,
          periodLabel: 'Jam ke 3 - 4',
          timeRange: '08:20 - 09:40',
          subjectName: 'Pemrograman Berorientasi Objek',
          teacherName: 'Hendro Wibowo, S.Kom',
          roomName: 'Lab Komputer RPL 1',
          status: StudentAttendanceStatus.hadir,
        ),
      ];
    }

    return [
      LessonAttendanceRecord(
        id: '${day.toIso8601String()}_1',
        date: day,
        periodLabel: 'Jam ke 1 - 2',
        timeRange: '07:00 - 08:30',
        subjectName: 'Pemodelan Perangkat Lunak',
        teacherName: 'Hendro Wibowo, S.Kom',
        roomName: 'Lab Komputer RPL 1',
        status: StudentAttendanceStatus.hadir,
      ),
      LessonAttendanceRecord(
        id: '${day.toIso8601String()}_2',
        date: day,
        periodLabel: 'Jam ke 3 - 4',
        timeRange: '08:30 - 10:00',
        subjectName: 'Pemrograman Web & Perangkat Bergerak',
        teacherName: currentSubjectTeacherName,
        roomName: 'Lab Komputer RPL 1',
        status: StudentAttendanceStatus.hadir,
      ),
      LessonAttendanceRecord(
        id: '${day.toIso8601String()}_3',
        date: day,
        periodLabel: 'Jam ke 5 - 6',
        timeRange: '10:15 - 11:45',
        subjectName: 'Matematika Terapan',
        teacherName: 'Dra. Endang Sulastri',
        roomName: 'Ruang Teori XII RPL 1',
        status: StudentAttendanceStatus.hadir,
      ),
    ];
  }

  Future<void> _delay() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
  }

  void _requireStudentRole(UserRole? role) {
    if (!RoleAccessHelper.isStudentRole(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak. Fitur ini hanya tersedia untuk Siswa atau Siswa Inti.',
      );
    }
  }

  void _requireSiswaIntiRole(UserRole? role) {
    if (!RoleAccessHelper.canUploadPermissionLetter(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak. Fitur unggah surat khusus untuk Siswa Inti.',
      );
    }
  }

  void _requireWaliKelasRole(UserRole? role) {
    if (!RoleAccessHelper.canApproveLeaveRequests(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak. Fitur ini khusus untuk Wali Kelas.',
      );
    }
  }

  // ============================================================
  // F5.1 & F5.2 IMPLEMENTATION
  // ============================================================

  @override
  Future<List<TeachingScheduleSession>> getTeacherSchedules({
    required UserRole? role,
    DateTime? date,
  }) async {
    if (!RoleAccessHelper.canInputTeacherChecklist(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Hanya Guru Mata Pelajaran yang dapat mengakses daftar jadwal mengajar ini.',
      );
    }
    await _delay();
    final targetDate = AttendanceDateUtils.dateOnly(date ?? _clock());
    return _schedules
        .where(
          (s) => s.date == targetDate && s.teacherId == currentSubjectTeacherId,
        )
        .toList();
  }

  @override
  Future<List<TeachingScheduleSession>> getHomeroomSchedulesForFallback({
    required UserRole? role,
    DateTime? date,
  }) async {
    if (!RoleAccessHelper.canInputFallbackChecklist(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Hanya Wali Kelas yang dapat mengakses jadwal fallback kelas binaannya.',
      );
    }
    await _delay();
    final targetDate = AttendanceDateUtils.dateOnly(date ?? _clock());
    return _schedules
        .where((s) => s.date == targetDate && s.classId == currentClassId)
        .toList();
  }

  @override
  void simulateTeacherConfirmation({
    required String scheduleId,
    required TeacherConfirmationStatus status,
    bool hasSubstituteDetected = false,
  }) {
    final index = _schedules.indexWhere((s) => s.id == scheduleId);
    if (index == -1) return;
    _schedules[index] = _schedules[index].copyWith(
      teacherStatus: status,
      hasSubstituteDetected: hasSubstituteDetected,
    );
    notifyListeners();
  }

  @override
  Future<ScheduleChecklistFormData> getScheduleChecklistForm({
    required UserRole? role,
    required String scheduleId,
    required bool isFallbackMode,
  }) async {
    await _delay();
    final index = _schedules.indexWhere((s) => s.id == scheduleId);
    if (index == -1) {
      throw const AttendanceRepositoryException(
        'SCHEDULE_NOT_FOUND',
        'Jadwal tidak ditemukan.',
      );
    }

    final schedule = _schedules[index];
    if (schedule.type != ScheduleType.pelajaran) {
      throw const AttendanceRepositoryException(
        'SCHEDULE_NOT_FOUND',
        'Absensi kegiatan sekolah dikelola lewat fitur lain.',
      );
    }

    if (schedule.isAttendanceRecorded) {
      throw const AttendanceRepositoryException(
        'ATTENDANCE_ALREADY_RECORDED',
        'Absensi untuk jadwal ini sudah tercatat, gunakan fitur Ubah (F5.3).',
      );
    }

    if (isFallbackMode) {
      // F5.2 Validation
      if (!RoleAccessHelper.canInputFallbackChecklist(role)) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Jalur fallback khusus kewenangan Wali Kelas.',
        );
      }
      if (schedule.classId != currentClassId) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Wali Kelas hanya dapat mengakses fallback untuk kelasnya sendiri.',
        );
      }
      if (!_clock().isAfter(schedule.endTime)) {
        throw const AttendanceRepositoryException(
          'ATTENDANCE_FORM_NOT_AVAILABLE',
          'Jam pelajaran belum berakhir. Fallback hanya terbuka setelah jam selesai terlewati.',
        );
      }
      if (schedule.teacherStatus.isConfirmed ||
          schedule.hasSubstituteDetected) {
        throw const AttendanceRepositoryException(
          'ATTENDANCE_FORM_NOT_AVAILABLE',
          'Kehadiran guru atau guru pengganti sudah terkonfirmasi, gunakan form ceklis guru.',
        );
      }
    } else {
      // F5.1 Validation
      if (!RoleAccessHelper.canInputTeacherChecklist(role)) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Form ceklis F5.1 khusus Guru Mata Pelajaran.',
        );
      }
      if (schedule.teacherId != currentSubjectTeacherId) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Anda bukan guru pengampu atau pengganti untuk jadwal ini.',
        );
      }
      if (!schedule.teacherStatus.isConfirmed) {
        throw const AttendanceRepositoryException(
          'ATTENDANCE_FORM_NOT_AVAILABLE',
          'Form absensi belum dapat diakses, konfirmasi kehadiran terlebih dahulu.',
        );
      }
    }

    // Bangun daftar siswa; isi otomatis jika siswa punya Form Izin/Sakit Disetujui hari itu
    final approvedLeavesToday = _leaveRequests.where(
      (lr) =>
          lr.classId == schedule.classId &&
          lr.date == schedule.date &&
          lr.status == LeaveRequestStatus.disetujui,
    );
    final approvedByStudentId = <String, LeaveRequestItem>{
      for (final lr in approvedLeavesToday) lr.studentId: lr,
    };

    final studentRows = _classmates.map((student) {
      final approvedLeave = approvedByStudentId[student.studentId];
      return ChecklistStudentRow(
        studentId: student.studentId,
        nisn: student.nisn,
        studentName: student.name,
        initialStatus: approvedLeave?.type.targetAttendanceStatus,
        isAutoFilledFromApprovedLeave: approvedLeave != null,
      );
    }).toList();

    return ScheduleChecklistFormData(
      schedule: schedule,
      students: studentRows,
      isFallbackMode: isFallbackMode,
    );
  }

  @override
  Future<Map<StudentAttendanceStatus, int>> submitScheduleChecklist({
    required UserRole? role,
    required String scheduleId,
    required bool isFallbackMode,
    required Map<String, StudentAttendanceStatus?> statusesByStudentId,
  }) async {
    await _delay();
    final index = _schedules.indexWhere((s) => s.id == scheduleId);
    if (index == -1) {
      throw const AttendanceRepositoryException(
        'SCHEDULE_NOT_FOUND',
        'Jadwal tidak ditemukan.',
      );
    }

    final schedule = _schedules[index];
    if (schedule.type != ScheduleType.pelajaran) {
      throw const AttendanceRepositoryException(
        'SCHEDULE_NOT_FOUND',
        'Absensi kegiatan sekolah dikelola lewat fitur lain.',
      );
    }

    if (schedule.isAttendanceRecorded) {
      throw const AttendanceRepositoryException(
        'ATTENDANCE_ALREADY_RECORDED',
        'Absensi untuk jadwal ini sudah tercatat, gunakan fitur Ubah (F5.3).',
      );
    }

    // Re-check kondisi F5.1 / F5.2 saat submit (mencegah race condition E1)
    if (isFallbackMode) {
      if (!RoleAccessHelper.canInputFallbackChecklist(role) ||
          schedule.classId != currentClassId) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Wali Kelas hanya dapat mengisi fallback untuk kelasnya sendiri.',
        );
      }
      if (!_clock().isAfter(schedule.endTime)) {
        throw const AttendanceRepositoryException(
          'ATTENDANCE_FORM_NOT_AVAILABLE',
          'Jam pelajaran belum berakhir.',
        );
      }
      if (schedule.teacherStatus.isConfirmed ||
          schedule.hasSubstituteDetected) {
        throw const AttendanceRepositoryException(
          'ATTENDANCE_FORM_NOT_AVAILABLE',
          'Kehadiran guru sudah terkonfirmasi tepat sebelum penyimpanan, gunakan form ceklis guru.',
        );
      }
    } else {
      if (!RoleAccessHelper.canInputTeacherChecklist(role) ||
          schedule.teacherId != currentSubjectTeacherId) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Hanya Guru pengampu/pengganti jadwal ini yang dapat menyimpan ceklis.',
        );
      }
      if (!schedule.teacherStatus.isConfirmed) {
        throw const AttendanceRepositoryException(
          'ATTENDANCE_FORM_NOT_AVAILABLE',
          'Form absensi belum dapat diakses, konfirmasi kehadiran terlebih dahulu.',
        );
      }
    }

    // Pastikan seluruh siswa aktif memiliki status (tidak boleh ada yang null)
    for (final student in _classmates) {
      if (statusesByStudentId[student.studentId] == null) {
        throw const AttendanceRepositoryException(
          'VALIDATION_ERROR',
          'Seluruh siswa harus memiliki status kehadiran sebelum disimpan.',
        );
      }
    }

    final source = isFallbackMode
        ? AttendanceRecordSource.fallbackWaliKelas
        : AttendanceRecordSource.ceklisGuru;
    final actorId = isFallbackMode ? 'wali_001' : currentSubjectTeacherId;
    final actorName = isFallbackMode
        ? currentHomeroomTeacherName
        : currentSubjectTeacherName;
    final now = _clock();

    final summary = <StudentAttendanceStatus, int>{
      for (final st in StudentAttendanceStatus.values) st: 0,
    };

    for (final student in _classmates) {
      final status = statusesByStudentId[student.studentId]!;
      summary[status] = (summary[status] ?? 0) + 1;

      _classAttendanceRows.removeWhere(
        (r) => r.scheduleId == schedule.id && r.studentId == student.studentId,
      );
      _classAttendanceRows.add(
        StudentScheduleAttendanceRow(
          id: 'att_${schedule.id}_${student.studentId}',
          scheduleId: schedule.id,
          classId: schedule.classId,
          className: schedule.className,
          date: schedule.date,
          periodLabel: schedule.periodLabel,
          timeRange: schedule.timeRange,
          subjectName: schedule.subjectName,
          teacherId: schedule.teacherId,
          teacherName: schedule.teacherName,
          studentId: student.studentId,
          studentNisn: student.nisn,
          studentName: student.name,
          status: status,
          source: source,
          recordedByUserId: actorId,
          recordedByName: actorName,
          updatedAt: now,
        ),
      );

      if (student.studentId == currentStudentId) {
        final dayList = List<LessonAttendanceRecord>.from(
          _myLessonsByDate[schedule.date] ??
              _buildDailyScheduleFor(schedule.date),
        );
        final lessonIdx = dayList.indexWhere(
          (l) => l.periodLabel == schedule.periodLabel,
        );
        final updatedLesson = LessonAttendanceRecord(
          id: 'att_${schedule.id}_${student.studentId}',
          date: schedule.date,
          periodLabel: schedule.periodLabel,
          timeRange: schedule.timeRange,
          subjectName: schedule.subjectName,
          teacherName: schedule.teacherName,
          roomName: schedule.roomName,
          status: status,
          source: source,
        );
        if (lessonIdx >= 0) {
          dayList[lessonIdx] = updatedLesson;
        } else {
          dayList.add(updatedLesson);
        }
        _myLessonsByDate[schedule.date] = dayList;
      }
    }

    _schedules[index] = schedule.copyWith(
      isAttendanceRecorded: true,
      recordedSource: source,
      recordedByUserId: actorId,
      recordedByName: actorName,
    );

    _logEvent(
      'ATTENDANCE_RECORDED',
      actorName,
      'Menyimpan absensi ${schedule.subjectName} (${schedule.periodLabel}) dengan source=${source.code}.',
    );

    _recomputeAlphaWarnings();
    notifyListeners();
    return summary;
  }

  // ============================================================
  // F5.3 — EDIT ABSENSI SISWA
  // ============================================================

  @override
  Future<StudentScheduleAttendanceRow> updateStudentAttendanceRow({
    required UserRole? role,
    required String attendanceRowId,
    required StudentAttendanceStatus newStatus,
    required DateTime expectedUpdatedAt,
    String? note,
  }) async {
    if (!RoleAccessHelper.canEditAttendance(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Siswa tidak dapat mengubah absensinya sendiri atau siswa lain.',
      );
    }
    await _delay();

    final index = _classAttendanceRows.indexWhere(
      (r) => r.id == attendanceRowId,
    );
    if (index == -1) {
      throw const AttendanceRepositoryException(
        'ATTENDANCE_NOT_FOUND',
        'Data absensi tidak ditemukan.',
      );
    }

    final current = _classAttendanceRows[index];
    final today = AttendanceDateUtils.dateOnly(_clock());

    if (role == UserRole.guruMataPelajaran) {
      if (current.recordedByUserId != currentSubjectTeacherId) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Guru hanya dapat mengubah ceklis absensi yang diinput sendiri.',
        );
      }
      if (current.date != today) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Hanya dapat diubah pada hari yang sama. Setelah lewat hari, hubungi Wali Kelas.',
        );
      }
    } else if (role == UserRole.waliKelas) {
      if (current.classId != currentClassId) {
        throw const AttendanceRepositoryException(
          'FORBIDDEN',
          'Wali Kelas hanya dapat mengubah absensi siswa di kelas binaannya.',
        );
      }
    }

    // Optimistic locking check (updated_at)
    if (!current.updatedAt.isAtSameMomentAs(expectedUpdatedAt)) {
      throw const AttendanceRepositoryException(
        'STALE_DATA',
        'Data telah diubah pihak lain sejak form dibuka, silakan muat ulang halaman.',
      );
    }

    final actorId = role == UserRole.waliKelas
        ? 'wali_001'
        : currentSubjectTeacherId;
    final actorName = role == UserRole.waliKelas
        ? currentHomeroomTeacherName
        : currentSubjectTeacherName;
    final cleanNote = note?.trim();
    final now = _clock().add(const Duration(milliseconds: 5));

    final updated = current.copyWith(
      previousStatus: current.status,
      status: newStatus,
      source: AttendanceRecordSource.manualEdit,
      recordedByUserId: actorId,
      recordedByName: actorName,
      note: cleanNote == null || cleanNote.isEmpty ? current.note : cleanNote,
      updatedAt: now,
    );

    _classAttendanceRows[index] = updated;

    // Sinkronkan riwayat pribadi bila siswa adalah Alfin Mochamad
    if (current.studentId == currentStudentId) {
      final list = List<LessonAttendanceRecord>.from(
        _myLessonsByDate[current.date] ?? _buildDailyScheduleFor(current.date),
      );
      for (var i = 0; i < list.length; i++) {
        if (list[i].periodLabel == current.periodLabel) {
          list[i] = list[i].copyWith(
            status: newStatus,
            source: AttendanceRecordSource.manualEdit,
            note: updated.note,
          );
        }
      }
      _myLessonsByDate[current.date] = list;
    }

    _logEvent(
      'ATTENDANCE_UPDATED',
      actorName,
      'Mengubah status ${current.studentName} (${current.periodLabel}) dari ${current.status.label} menjadi ${newStatus.label}.',
    );

    _recomputeAlphaWarnings();
    notifyListeners();
    return updated;
  }

  // ============================================================
  // F5.4 — LIHAT & FILTER ABSENSI SISWA
  // ============================================================

  @override
  Future<Map<DateTime, DailyAttendanceSummary>> getMyMonthlyAttendance({
    required UserRole? role,
    required int year,
    required int month,
  }) async {
    _requireStudentRole(role);
    await _delay();

    final result = <DateTime, DailyAttendanceSummary>{};
    for (final entry in _myLessonsByDate.entries) {
      if (entry.key.year == year && entry.key.month == month) {
        result[entry.key] = DailyAttendanceSummary(
          date: entry.key,
          records: List<LessonAttendanceRecord>.unmodifiable(entry.value),
        );
      }
    }
    return result;
  }

  @override
  Future<List<StudentScheduleAttendanceRow>> getClassAttendanceRows({
    required UserRole? role,
    required DateTime date,
    String? scheduleId,
    StudentAttendanceStatus? statusFilter,
    String? studentSearchQuery,
  }) async {
    if (!RoleAccessHelper.canViewClassAttendance(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak untuk melihat daftar absensi kelas.',
      );
    }
    await _delay();

    final targetDate = AttendanceDateUtils.dateOnly(date);
    final query = studentSearchQuery?.trim().toLowerCase() ?? '';

    return _classAttendanceRows.where((row) {
      if (row.classId != currentClassId) return false;
      if (row.date != targetDate) return false;
      if (role == UserRole.guruMataPelajaran &&
          row.teacherId != currentSubjectTeacherId) {
        return false;
      }
      if (scheduleId != null &&
          scheduleId.isNotEmpty &&
          row.scheduleId != scheduleId) {
        return false;
      }
      if (statusFilter != null && row.status != statusFilter) {
        return false;
      }
      if (query.isNotEmpty &&
          !row.studentName.toLowerCase().contains(query) &&
          !row.studentNisn.contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  // ============================================================
  // F5.6 — PENGAJUAN IZIN & SAKIT
  // ============================================================

  @override
  Future<List<LeaveRequestItem>> getMyLeaveRequests({
    required UserRole? role,
  }) async {
    _requireStudentRole(role);
    await _delay();

    final items =
        _leaveRequests
            .where((item) => item.studentId == currentStudentId)
            .toList()
          ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return items;
  }

  @override
  Future<LeaveRequestItem> submitLeaveRequest({
    required UserRole? role,
    required LeaveRequestType type,
    required String reason,
    required AttachmentFileData attachment,
  }) async {
    _requireStudentRole(role);
    await _delay();

    final now = _clock();
    final today = AttendanceDateUtils.dateOnly(now);
    final cutoff = DateTime(
      today.year,
      today.month,
      today.day,
      StudentAttendanceRepository.leaveCutoffHour,
      StudentAttendanceRepository.leaveCutoffMinute,
    );

    if (!now.isBefore(cutoff)) {
      throw const AttendanceRepositoryException(
        'LEAVE_REQUEST_DEADLINE_PASSED',
        'Pengajuan hanya dapat dilakukan sebelum pukul 09:00 WIB.',
      );
    }

    final trimmedReason = reason.trim();
    if (trimmedReason.length < 5) {
      throw const AttendanceRepositoryException(
        'VALIDATION_ERROR',
        'Keterangan wajib diisi minimal 5 karakter.',
      );
    }

    const allowedExt = {'jpg', 'jpeg', 'png', 'pdf'};
    if (!allowedExt.contains(attachment.extension.toLowerCase())) {
      throw const AttendanceRepositoryException(
        'EVIDENCE_FILE_INVALID',
        'Format file bukti harus JPG, PNG, atau PDF.',
      );
    }
    if (attachment.sizeBytes <= 0 ||
        attachment.sizeBytes > StudentAttendanceRepository.maxAttachmentBytes) {
      throw const AttendanceRepositoryException(
        'EVIDENCE_FILE_INVALID',
        'Ukuran file bukti maksimal 5 MB.',
      );
    }

    final hasActiveDraft = _leaveRequests.any(
      (item) =>
          item.studentId == currentStudentId &&
          item.date == today &&
          item.status == LeaveRequestStatus.draft,
    );
    if (hasActiveDraft) {
      throw const AttendanceRepositoryException(
        'LEAVE_REQUEST_ALREADY_ACTIVE',
        'Anda sudah memiliki pengajuan yang sedang ditinjau (Draft) untuk hari ini.',
      );
    }

    final created = LeaveRequestItem(
      id: 'lr_${DateTime.now().microsecondsSinceEpoch}',
      studentId: currentStudentId,
      studentName: currentStudentName,
      studentNisn: '0054000005',
      classId: currentClassId,
      className: currentClassName,
      date: today,
      type: type,
      reason: trimmedReason,
      attachment: attachment,
      status: LeaveRequestStatus.draft,
      submittedAt: now,
    );

    _leaveRequests.insert(0, created);
    _logEvent(
      'LEAVE_REQUEST_SUBMITTED',
      currentStudentName,
      'Mengajukan ${type.label} untuk tanggal ${AttendanceDateUtils.formatShortDate(today)}.',
    );
    notifyListeners();
    return created;
  }

  // ============================================================
  // F5.9 — WIDGET IZIN / SAKIT SEKELAS
  // ============================================================

  @override
  Future<List<ClassLeaveSummaryItem>> getTodayClassLeaveSummaries({
    required UserRole? role,
  }) async {
    if (!RoleAccessHelper.canViewClassLeaveWidget(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak untuk ringkasan izin sekelas.',
      );
    }
    await _delay();

    final today = AttendanceDateUtils.dateOnly(_clock());
    // Sengaja hanya memproyeksikan field ringkas tanpa reason & attachment
    return _leaveRequests
        .where((item) => item.classId == currentClassId && item.date == today)
        .map(
          (item) => ClassLeaveSummaryItem(
            id: item.id,
            studentName: item.studentName,
            classId: item.classId,
            date: item.date,
            type: item.type,
            status: item.status,
          ),
        )
        .toList();
  }

  // ============================================================
  // F5.8 — UPLOAD SURAT PULANG & DISPENSASI
  // ============================================================

  @override
  Future<List<ClassmateOption>> getClassmatesForPermissionLetter({
    required UserRole? role,
  }) async {
    _requireSiswaIntiRole(role);
    await _delay();
    return List<ClassmateOption>.unmodifiable(_classmates);
  }

  @override
  Future<List<PermissionLetterRecord>> getPermissionLetters({
    required UserRole? role,
  }) async {
    if (!RoleAccessHelper.canViewPermissionLetters(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak untuk melihat daftar surat.',
      );
    }
    await _delay();
    final items = List<PermissionLetterRecord>.from(_permissionLetters)
      ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
    return items;
  }

  @override
  Future<PermissionLetterRecord> uploadPermissionLetter({
    required UserRole? role,
    required PermissionLetterType type,
    required String targetStudentId,
    required AttachmentFileData attachment,
    String? note,
  }) async {
    _requireSiswaIntiRole(role);
    await _delay();

    final targetStudent = _classmates.cast<ClassmateOption?>().firstWhere(
      (s) => s?.studentId == targetStudentId,
      orElse: () => null,
    );
    if (targetStudent == null) {
      throw const AttendanceRepositoryException(
        'STUDENT_OUT_OF_SCOPE',
        'Siswa harus berada di kelas yang sama dengan Siswa Inti.',
      );
    }

    const allowedExt = {'jpg', 'jpeg', 'png', 'pdf'};
    if (!allowedExt.contains(attachment.extension.toLowerCase())) {
      throw const AttendanceRepositoryException(
        'EVIDENCE_FILE_INVALID',
        'Format dokumen surat harus JPG, PNG, atau PDF.',
      );
    }
    if (attachment.sizeBytes <= 0 ||
        attachment.sizeBytes > StudentAttendanceRepository.maxAttachmentBytes) {
      throw const AttendanceRepositoryException(
        'EVIDENCE_FILE_INVALID',
        'Ukuran dokumen surat maksimal 5 MB.',
      );
    }

    final cleanNote = note?.trim();
    final created = PermissionLetterRecord(
      id: 'pl_${DateTime.now().microsecondsSinceEpoch}',
      targetStudentId: targetStudent.studentId,
      targetStudentName: targetStudent.name,
      targetStudentNisn: targetStudent.nisn,
      className: targetStudent.className,
      uploadedByName: currentStudentName,
      type: type,
      note: cleanNote == null || cleanNote.isEmpty ? null : cleanNote,
      attachment: attachment,
      uploadedAt: _clock(),
    );

    _permissionLetters.insert(0, created);
    _logEvent(
      'PERMISSION_LETTER_UPLOADED',
      currentStudentName,
      'Mengunggah ${type.label} untuk ${targetStudent.name}.',
    );
    notifyListeners();
    return created;
  }

  // ============================================================
  // F5.7 — PERSETUJUAN IZIN & SAKIT WALI KELAS
  // ============================================================

  @override
  Future<List<LeaveRequestItem>> getHomeroomLeaveRequests({
    required UserRole? role,
  }) async {
    _requireWaliKelasRole(role);
    await _delay();

    final list =
        _leaveRequests.where((item) => item.classId == currentClassId).toList()
          ..sort((a, b) {
            if (a.status == LeaveRequestStatus.draft &&
                b.status != LeaveRequestStatus.draft) {
              return -1;
            }
            if (a.status != LeaveRequestStatus.draft &&
                b.status == LeaveRequestStatus.draft) {
              return 1;
            }
            return b.submittedAt.compareTo(a.submittedAt);
          });
    return list;
  }

  @override
  Future<LeaveRequestItem> getLeaveRequestDetail({
    required UserRole? role,
    required String requestId,
  }) async {
    _requireWaliKelasRole(role);
    await _delay();

    final index = _leaveRequests.indexWhere((e) => e.id == requestId);
    if (index == -1) {
      throw const AttendanceRepositoryException(
        'LEAVE_REQUEST_NOT_FOUND',
        'Pengajuan tidak ditemukan.',
      );
    }
    final item = _leaveRequests[index];
    if (item.classId != currentClassId) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Anda hanya dapat meninjau pengajuan dari kelas binaan Anda.',
      );
    }
    return item;
  }

  @override
  bool hasManualAttendanceOnDate({
    required String studentId,
    required DateTime date,
  }) {
    final targetDate = AttendanceDateUtils.dateOnly(date);
    return _classAttendanceRows.any(
      (r) => r.studentId == studentId && r.date == targetDate,
    );
  }

  @override
  Future<LeaveRequestItem> reviewLeaveRequest({
    required UserRole? role,
    required String requestId,
    required bool approve,
    required int expectedVersion,
  }) async {
    _requireWaliKelasRole(role);
    await _delay();

    final index = _leaveRequests.indexWhere((e) => e.id == requestId);
    if (index == -1) {
      throw const AttendanceRepositoryException(
        'LEAVE_REQUEST_NOT_FOUND',
        'Data pengajuan tidak ditemukan.',
      );
    }

    final current = _leaveRequests[index];
    if (current.classId != currentClassId) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Wali Kelas hanya boleh memproses pengajuan kelasnya sendiri.',
      );
    }

    if (current.status != LeaveRequestStatus.draft ||
        current.version != expectedVersion) {
      throw const AttendanceRepositoryException(
        'LEAVE_REQUEST_ALREADY_REVIEWED',
        'Pengajuan ini sudah direspons sebelumnya. Data terbaru telah dimuat ulang.',
      );
    }

    final newStatus = approve
        ? LeaveRequestStatus.disetujui
        : LeaveRequestStatus.ditolak;
    final now = _clock();
    final updated = current.copyWith(
      status: newStatus,
      reviewedAt: now,
      reviewedBy: currentHomeroomTeacherName,
      version: current.version + 1,
    );
    _leaveRequests[index] = updated;

    // Otomatis membuat/menimpa seluruh jadwal siswa pada tanggal tersebut
    // dengan source = auto_from_leave_request
    final targetDate = AttendanceDateUtils.dateOnly(current.date);
    final mappedStatus = approve
        ? current.type.targetAttendanceStatus
        : StudentAttendanceStatus.alpha;

    for (var i = 0; i < _classAttendanceRows.length; i++) {
      final row = _classAttendanceRows[i];
      if (row.studentId == current.studentId && row.date == targetDate) {
        _classAttendanceRows[i] = row.copyWith(
          previousStatus: row.status,
          status: mappedStatus,
          source: AttendanceRecordSource.autoFromLeaveRequest,
          recordedByUserId: 'wali_001',
          recordedByName: currentHomeroomTeacherName,
          updatedAt: now,
        );
      }
    }

    // Simpan ke peta harian F5.10 (4 sesi harian berstatus mappedStatus)
    _studentDailyStatuses.putIfAbsent(current.studentId, () => {})[targetDate] =
        [mappedStatus, mappedStatus, mappedStatus, mappedStatus];

    if (current.studentId == currentStudentId) {
      final dayRecords =
          _myLessonsByDate[targetDate] ?? _buildDailyScheduleFor(targetDate);
      _myLessonsByDate[targetDate] = dayRecords
          .map(
            (r) => r.copyWith(
              status: mappedStatus,
              source: AttendanceRecordSource.autoFromLeaveRequest,
            ),
          )
          .toList();
    }

    _logEvent(
      approve ? 'LEAVE_REQUEST_APPROVED' : 'LEAVE_REQUEST_REJECTED',
      currentHomeroomTeacherName,
      '${approve ? "Menyetujui" : "Menolak"} ${current.type.label} ${current.studentName} → seluruh jadwal menjadi ${mappedStatus.label}.',
    );

    _recomputeAlphaWarnings();
    notifyListeners();
    return updated;
  }

  // ============================================================
  // F5.5 — REKAP & EXPORT ABSENSI
  // ============================================================

  @override
  Future<ClassAttendanceReport> getHomeroomAttendanceReport({
    required UserRole? role,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (!RoleAccessHelper.canViewAttendanceReport(role)) {
      throw const AttendanceRepositoryException(
        'FORBIDDEN',
        'Akses ditolak. Hanya Wali Kelas atau Guru yang dapat melihat rekap absensi.',
      );
    }
    await _delay();

    final normStart = AttendanceDateUtils.dateOnly(startDate);
    final normEnd = AttendanceDateUtils.dateOnly(endDate);
    if (normEnd.isBefore(normStart)) {
      throw const AttendanceRepositoryException(
        'VALIDATION_ERROR',
        'Rentang tanggal tidak valid: tanggal akhir lebih awal dari tanggal mulai.',
      );
    }

    final schoolDays = _countSchoolDays(normStart, normEnd).clamp(1, 31);
    const sessionsPerDay = 4;
    final baseSessions = schoolDays * sessionsPerDay;

    final recaps = <StudentAttendanceRecap>[];
    for (var i = 0; i < _classmates.length; i++) {
      final student = _classmates[i];
      var izin = 0;
      var sakit = 0;
      var alpha = 0;
      var dispensasi = i == 5 ? (schoolDays >= 3 ? 2 : 1) : 0;

      final processedRequests = _leaveRequests.where(
        (r) =>
            r.studentId == student.studentId &&
            !r.date.isBefore(normStart) &&
            !r.date.isAfter(normEnd) &&
            r.status != LeaveRequestStatus.draft,
      );

      for (final req in processedRequests) {
        if (req.status == LeaveRequestStatus.disetujui) {
          if (req.type == LeaveRequestType.izinTidakMasuk) {
            izin += sessionsPerDay;
          } else {
            sakit += sessionsPerDay;
          }
        } else if (req.status == LeaveRequestStatus.ditolak) {
          alpha += sessionsPerDay;
        }
      }

      final alphaSummary = _alphaSummaries[student.studentId];
      final alphaDays = alphaSummary?.totalAlphaDays ?? 0;
      if (alphaDays > 0 && schoolDays >= 5) {
        alpha += (alphaDays * 2).clamp(0, baseSessions ~/ 2);
      }

      if (i == 1 && schoolDays >= 5) sakit += 2;
      if (i == 4 && schoolDays >= 5) izin += 2;

      final used = izin + sakit + alpha + dispensasi;
      final hadir = (baseSessions - used).clamp(0, baseSessions);

      recaps.add(
        StudentAttendanceRecap(
          studentId: student.studentId,
          nisn: student.nisn,
          studentName: student.name,
          hadir: hadir,
          izin: izin,
          sakit: sakit,
          alpha: alpha,
          dispensasi: dispensasi,
          accumulatedAlphaDays: alphaDays,
        ),
      );
    }

    return ClassAttendanceReport(
      classId: currentClassId,
      className: currentClassName,
      homeroomTeacher: currentHomeroomTeacherName,
      startDate: normStart,
      endDate: normEnd,
      students: recaps,
    );
  }

  @override
  void recordExportEvent({
    required UserRole? role,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    final actor = role == UserRole.guruMataPelajaran
        ? currentSubjectTeacherName
        : currentHomeroomTeacherName;
    _logEvent(
      'ATTENDANCE_EXPORTED',
      actor,
      'Mengekspor Excel (.xlsx) kelas $currentClassName periode ${AttendanceDateUtils.formatShortDate(startDate)} - ${AttendanceDateUtils.formatShortDate(endDate)}.',
    );
  }

  int _countSchoolDays(DateTime start, DateTime end) {
    var count = 0;
    for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
      if (d.weekday != DateTime.saturday && d.weekday != DateTime.sunday) {
        count++;
      }
    }
    return count;
  }
}
