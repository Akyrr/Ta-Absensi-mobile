import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_absensi/core/constants/role.dart';
import 'package:e_absensi/core/widgets/app_attachment_preview.dart';
import 'package:e_absensi/features/attendance_history/pages/class_attendance_page.dart';
import 'package:e_absensi/features/attendance_history/pages/my_attendance_page.dart';
import 'package:e_absensi/features/attendance_input/pages/attendance_checklist_page.dart';
import 'package:e_absensi/features/attendance_report/pages/attendance_report_page.dart';
import 'package:e_absensi/features/home/home.dart';
import 'package:e_absensi/features/leave_approval/pages/leave_approval_list_page.dart';
import 'package:e_absensi/features/leave_request/pages/leave_request_page.dart';
import 'package:e_absensi/features/permission_letter/pages/permission_letter_page.dart';
import 'package:e_absensi/features/student_attendance/data/mock_student_attendance_repository.dart';
import 'package:e_absensi/features/student_attendance/models/student_attendance_models.dart';
import 'package:e_absensi/features/student_attendance/utils/xlsx_exporter.dart';

void main() {
  group('EPIC 5 (F5.1 - F5.10) Repository & Business Rules', () {
    test(
      'F5.1: Guru membuka form ceklis setelah QR terkonfirmasi, pre-fill izin disetujui, dan cegah submit ulang',
      () async {
        final repo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 9, 0),
          simulatedLatency: Duration.zero,
        );

        // Jadwal belum konfirmasi QR (sch_today_4) ditolak
        expect(
          () => repo.getScheduleChecklistForm(
            role: UserRole.guruMataPelajaran,
            scheduleId: 'sch_today_4',
            isFallbackMode: false,
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'ATTENDANCE_FORM_NOT_AVAILABLE',
            ),
          ),
        );

        // Jadwal bertipe kegiatan ditolak
        expect(
          () => repo.getScheduleChecklistForm(
            role: UserRole.guruMataPelajaran,
            scheduleId: 'sch_today_kegiatan',
            isFallbackMode: false,
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'SCHEDULE_NOT_FOUND',
            ),
          ),
        );

        // Jadwal sch_today_2 sudah konfirmasi QR Hadir
        final form = await repo.getScheduleChecklistForm(
          role: UserRole.guruMataPelajaran,
          scheduleId: 'sch_today_2',
          isFallbackMode: false,
        );

        // Citra Kirana Putri (stu_012) punya Form Izin Disetujui hari ini -> otomatis terisi Izin
        final citra = form.students.firstWhere((s) => s.studentId == 'stu_012');
        expect(citra.isAutoFilledFromApprovedLeave, isTrue);
        expect(citra.initialStatus, StudentAttendanceStatus.izin);

        // Submit dengan status belum lengkap ditolak
        expect(
          () => repo.submitScheduleChecklist(
            role: UserRole.guruMataPelajaran,
            scheduleId: 'sch_today_2',
            isFallbackMode: false,
            statusesByStudentId: {'stu_012': StudentAttendanceStatus.izin},
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'VALIDATION_ERROR',
            ),
          ),
        );

        // Isi semua siswa lalu submit
        final allStatuses = <String, StudentAttendanceStatus?>{
          for (final s in form.students)
            s.studentId: s.initialStatus ?? StudentAttendanceStatus.hadir,
        };
        final summary = await repo.submitScheduleChecklist(
          role: UserRole.guruMataPelajaran,
          scheduleId: 'sch_today_2',
          isFallbackMode: false,
          statusesByStudentId: allStatuses,
        );
        expect(summary[StudentAttendanceStatus.izin], 1);
        expect(
          repo.activityEventLogs.any(
            (e) => e.eventCode == 'ATTENDANCE_RECORDED',
          ),
          isTrue,
        );

        // Submit ulang jadwal yang sama ditolak (ATTENDANCE_ALREADY_RECORDED)
        expect(
          () => repo.submitScheduleChecklist(
            role: UserRole.guruMataPelajaran,
            scheduleId: 'sch_today_2',
            isFallbackMode: false,
            statusesByStudentId: allStatuses,
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'ATTENDANCE_ALREADY_RECORDED',
            ),
          ),
        );
      },
    );

    test(
      'F5.2: Wali Kelas mengisi fallback saat 3 syarat terpenuhi dan ditolak bila guru tiba-tiba scan QR (race condition)',
      () async {
        final repo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 9, 0),
          simulatedLatency: Duration.zero,
        );

        final form = await repo.getScheduleChecklistForm(
          role: UserRole.waliKelas,
          scheduleId: 'sch_today_3',
          isFallbackMode: true,
        );
        expect(form.isFallbackMode, isTrue);

        final allHadir = <String, StudentAttendanceStatus?>{
          for (final s in form.students)
            s.studentId: StudentAttendanceStatus.hadir,
        };

        // Simulasi race condition E1: guru pengganti scan QR tepat sebelum Wali Kelas menekan Simpan
        repo.simulateTeacherConfirmation(
          scheduleId: 'sch_today_3',
          status: TeacherConfirmationStatus.guruPengganti,
          hasSubstituteDetected: true,
        );

        await expectLater(
          repo.submitScheduleChecklist(
            role: UserRole.waliKelas,
            scheduleId: 'sch_today_3',
            isFallbackMode: true,
            statusesByStudentId: allHadir,
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'ATTENDANCE_FORM_NOT_AVAILABLE',
            ),
          ),
        );

        // Kembalikan kondisi belum konfirmasi lalu simpan fallback
        repo.simulateTeacherConfirmation(
          scheduleId: 'sch_today_3',
          status: TeacherConfirmationStatus.belumTerkonfirmasi,
          hasSubstituteDetected: false,
        );

        final summary = await repo.submitScheduleChecklist(
          role: UserRole.waliKelas,
          scheduleId: 'sch_today_3',
          isFallbackMode: true,
          statusesByStudentId: allHadir,
        );
        expect(summary[StudentAttendanceStatus.hadir], form.students.length);

        final rows = await repo.getClassAttendanceRows(
          role: UserRole.waliKelas,
          date: DateTime(2026, 11, 25),
          scheduleId: 'sch_today_3',
        );
        expect(rows.first.source, AttendanceRecordSource.fallbackWaliKelas);
      },
    );

    test(
      'F5.3: Edit Absensi memeriksa batas hari yang sama untuk Guru, tanpa batas untuk Wali Kelas, serta optimistic locking (STALE_DATA)',
      () async {
        final today = DateTime(2026, 11, 25, 10, 0);
        final yesterday = DateTime(2026, 11, 24);
        final repo = MockStudentAttendanceRepository(
          clock: () => today,
          simulatedLatency: Duration.zero,
        );

        final todayRows = await repo.getClassAttendanceRows(
          role: UserRole.guruMataPelajaran,
          date: today,
          scheduleId: 'sch_today_1',
        );
        final targetRow = todayRows.first;

        // Guru mengedit absensi hari yang sama -> berhasil
        final updated = await repo.updateStudentAttendanceRow(
          role: UserRole.guruMataPelajaran,
          attendanceRowId: targetRow.id,
          newStatus: StudentAttendanceStatus.sakit,
          expectedUpdatedAt: targetRow.updatedAt,
          note: 'Menyusul surat dokter',
        );
        expect(updated.status, StudentAttendanceStatus.sakit);
        expect(updated.previousStatus, targetRow.status);
        expect(updated.source, AttendanceRecordSource.manualEdit);

        // Optimistic locking: memakai updatedAt lama ditolak STALE_DATA
        expect(
          () => repo.updateStudentAttendanceRow(
            role: UserRole.waliKelas,
            attendanceRowId: targetRow.id,
            newStatus: StudentAttendanceStatus.izin,
            expectedUpdatedAt: targetRow.updatedAt,
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'STALE_DATA',
            ),
          ),
        );

        // Guru mengedit data kemarin -> ditolak FORBIDDEN
        final yesterdayRows = await repo.getClassAttendanceRows(
          role: UserRole.waliKelas,
          date: yesterday,
          scheduleId: 'sch_yesterday_1',
        );
        final yRow = yesterdayRows.first;

        expect(
          () => repo.updateStudentAttendanceRow(
            role: UserRole.guruMataPelajaran,
            attendanceRowId: yRow.id,
            newStatus: StudentAttendanceStatus.izin,
            expectedUpdatedAt: yRow.updatedAt,
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'FORBIDDEN',
            ),
          ),
        );

        // Wali Kelas mengedit data kemarin -> berhasil tanpa batas waktu
        final waliUpdated = await repo.updateStudentAttendanceRow(
          role: UserRole.waliKelas,
          attendanceRowId: yRow.id,
          newStatus: StudentAttendanceStatus.izin,
          expectedUpdatedAt: yRow.updatedAt,
          note: 'Konfirmasi telepon orang tua',
        );
        expect(waliUpdated.status, StudentAttendanceStatus.izin);
      },
    );

    test(
      'F5.6, F5.7, F5.8, F5.9 & F5.10: Aturan pengajuan, approval, surat, privasi widget, dan akumulasi Alpha >75%',
      () async {
        final beforeCutoffRepo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 8, 15),
          simulatedLatency: Duration.zero,
        );

        // F5.10: Periksa ambang peringatan 3, 5, dan 9 hari Alpha
        final rezaWarning = beforeCutoffRepo.getAlphaWarningForStudent(
          'stu_029',
        );
        final adityaWarning = beforeCutoffRepo.getAlphaWarningForStudent(
          'stu_002',
        );
        final anandaWarning = beforeCutoffRepo.getAlphaWarningForStudent(
          'stu_006',
        );
        expect(rezaWarning?.totalAlphaDays, greaterThanOrEqualTo(9));
        expect(rezaWarning?.highestThresholdReached, 9);
        expect(adityaWarning?.highestThresholdReached, 5);
        expect(anandaWarning?.highestThresholdReached, 3);

        // F5.6: Pengajuan sebelum 09:00 berhasil
        final created = await beforeCutoffRepo.submitLeaveRequest(
          role: UserRole.siswa,
          type: LeaveRequestType.izinSakit,
          reason: 'Demam sejak pagi hari.',
          attachment: const AttachmentFileData(
            fileName: 'surat_dokter.jpg',
            extension: 'jpg',
            sizeBytes: 250000,
          ),
        );
        expect(created.status, LeaveRequestStatus.draft);
        expect(beforeCutoffRepo.homeroomDraftCount, 4);

        // Duplikat Draft pada tanggal sama ditolak LEAVE_REQUEST_ALREADY_ACTIVE
        expect(
          () => beforeCutoffRepo.submitLeaveRequest(
            role: UserRole.siswa,
            type: LeaveRequestType.izinTidakMasuk,
            reason: 'Alasan kedua di hari yang sama.',
            attachment: const AttachmentFileData(
              fileName: 'bukti2.jpg',
              extension: 'jpg',
              sizeBytes: 120000,
            ),
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'LEAVE_REQUEST_ALREADY_ACTIVE',
            ),
          ),
        );

        // F5.7: Wali Kelas menyetujui pengajuan -> status berubah & Draft berkurang
        final approved = await beforeCutoffRepo.reviewLeaveRequest(
          role: UserRole.waliKelas,
          requestId: 'lr_001',
          approve: true,
          expectedVersion: 1,
        );
        expect(approved.status, LeaveRequestStatus.disetujui);
        expect(beforeCutoffRepo.homeroomDraftCount, 3);

        // F5.8: Hanya Siswa Inti yang boleh unggah surat
        expect(
          () => beforeCutoffRepo.uploadPermissionLetter(
            role: UserRole.siswa,
            type: PermissionLetterType.dispensasi,
            targetStudentId: 'stu_005',
            attachment: const AttachmentFileData(
              fileName: 'surat.pdf',
              extension: 'pdf',
              sizeBytes: 100000,
            ),
          ),
          throwsA(
            isA<AttendanceRepositoryException>().having(
              (e) => e.code,
              'code',
              'FORBIDDEN',
            ),
          ),
        );

        // F5.5: Export Excel (.xlsx) menghasilkan archive OOXML yang valid
        final report = await beforeCutoffRepo.getHomeroomAttendanceReport(
          role: UserRole.waliKelas,
          startDate: DateTime(2026, 11, 23),
          endDate: DateTime(2026, 11, 27),
        );
        final bytes = AttendanceXlsxExporter.buildXlsxBytes(report);
        final decoded = ZipDecoder().decodeBytes(bytes);
        expect(
          decoded.files.map((f) => f.name),
          containsAll([
            '[Content_Types].xml',
            'xl/workbook.xml',
            'xl/worksheets/sheet1.xml',
          ]),
        );
      },
    );
  });

  group('EPIC 5 Widget & Role Access Tests', () {
    testWidgets(
      'HomePage Guru, Wali Kelas, Siswa Inti, dan Siswa merender menu sesuai role',
      (tester) async {
        final repo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 8, 0),
          simulatedLatency: Duration.zero,
        );

        // 1. Siswa
        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(activeRole: 'Siswa', attendanceRepository: repo),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Izin / Sakit Sekelas Hari Ini'), findsOneWidget);
        expect(find.text('Riwayat Absensi Saya'), findsOneWidget);
        expect(find.text('Upload Surat Pulang / Dispensasi'), findsNothing);

        // 2. Siswa Inti
        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(
              activeRole: 'Siswa Inti',
              attendanceRepository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Upload Surat Pulang / Dispensasi'), findsOneWidget);

        // 3. Wali Kelas (dengan badge Draft & Peringatan Alpha F5.10)
        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(
              activeRole: 'Wali Kelas',
              attendanceRepository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('draft_count_badge')), findsOneWidget);
        expect(find.text('Peringatan Akumulasi Alpha (F5.10)'), findsOneWidget);

        // 4. Guru Mata Pelajaran
        await tester.pumpWidget(
          MaterialApp(
            home: HomePage(
              activeRole: 'Guru Mata Pelajaran',
              attendanceRepository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Input Absensi Siswa (F5.1)'), findsOneWidget);
      },
    );

    testWidgets(
      'F5.1 & F5.2 SharedAttendanceChecklistForm berjalan untuk Guru dan Fallback Wali Kelas',
      (tester) async {
        final repo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 9, 0),
          simulatedLatency: Duration.zero,
        );

        // F5.2 Fallback Mode menampilkan banner Mode Fallback & tombol Pilih Semua Hadir
        await tester.pumpWidget(
          MaterialApp(
            home: AttendanceChecklistPage(
              scheduleId: 'sch_today_3',
              activeRole: UserRole.waliKelas,
              isFallbackMode: true,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('fallback_mode_banner')), findsOneWidget);
        expect(
          find.byKey(const Key('select_all_hadir_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('select_all_hadir_button')));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Status Ditentukan: 10 dari 10 Siswa'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'F5.4, F5.3 & F5.10 ClassAttendancePage menampilkan badge Alpha dan tombol Edit',
      (tester) async {
        final repo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 9, 0),
          simulatedLatency: Duration.zero,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: ClassAttendancePage(
              activeRole: UserRole.waliKelas,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Absensi Kelas XII RPL 1'), findsOneWidget);
        expect(
          find.byKey(const Key('alpha_warning_badge_stu_002')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Guard role memblokir Siswa membuka PermissionLetterPage & halaman lainnya berfungsi',
      (tester) async {
        final repo = MockStudentAttendanceRepository(
          clock: () => DateTime(2026, 11, 25, 10, 30),
          simulatedLatency: Duration.zero,
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: PermissionLetterPage(activeRole: UserRole.siswa),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Anda Tidak Memiliki Akses'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: MyAttendancePage(
              activeRole: UserRole.siswa,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Detail Kehadiran Harian'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: LeaveRequestPage(
              activeRole: UserRole.siswa,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Batas Waktu Pengajuan Berakhir'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: LeaveApprovalListPage(
              activeRole: UserRole.waliKelas,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Persetujuan Izin / Sakit'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: AttendanceReportPage(
              activeRole: UserRole.waliKelas,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Export Excel (.xlsx)'), findsOneWidget);
      },
    );
  });
}
