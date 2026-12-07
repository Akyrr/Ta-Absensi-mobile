import 'package:e_absensi/core/constants/role.dart';
import 'package:e_absensi/features/jadwal/models/schedule_model.dart';
import 'package:e_absensi/features/jadwal/pages/detail_jadwal_page.dart';
import 'package:e_absensi/features/jadwal/pages/jadwal_page.dart';
import 'package:e_absensi/features/jadwal/repositories/mock_schedule_repository.dart';
import 'package:e_absensi/features/jadwal/repositories/schedule_repository.dart';
import 'package:e_absensi/features/jadwal/views/jadwal_guru_view.dart';
import 'package:e_absensi/features/jadwal/views/jadwal_kelas_view.dart';
import 'package:e_absensi/features/jadwal/views/jadwal_siswa_inti_view.dart';
import 'package:e_absensi/features/jadwal/views/jadwal_siswa_view.dart';
import 'package:e_absensi/features/jadwal/widgets/schedule_card.dart';
import 'package:e_absensi/features/jadwal/widgets/schedule_date_range_filter.dart';
import 'package:e_absensi/features/jadwal/widgets/schedule_empty_state.dart';
import 'package:e_absensi/features/jadwal/widgets/schedule_error_state.dart';
import 'package:e_absensi/features/jadwal/widgets/schedule_loading_state.dart';
import 'package:e_absensi/features/jadwal/widgets/schedule_type_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Senin, 30 November 2026 (sesuai referensi mockup Desain Epic 4)
  final mondayNov30 = DateTime(2026, 11, 30);

  group('EPIC 4 (F4.3) — Model, Scoping & Repository Unit Tests', () {
    test('ScheduleItem mengurutkan berdasarkan tanggal dan jam mulai serta menjaga nama guru pada kegiatan', () {
      final activity = ScheduleItem.fromJson({
        'id': 'sch-act',
        'date': '2026-11-30',
        'start_time': '07:00',
        'end_time': '07:45',
        'type': 'kegiatan',
        'subject_name': 'Matematika Wajib',
        'activity_name': 'Upacara Bendera',
        'class_id': 'cls-xi-ipa-2',
        'class_name': 'XI IPA 2',
        'teacher_id': 'tch-budi',
        'teacher_name': 'Budi Hartono, S.Si.',
      });

      final lesson = ScheduleItem.fromJson({
        'id': 'sch-les',
        'date': '2026-11-30',
        'start_time': '07:45',
        'end_time': '09:15',
        'type': 'pelajaran',
        'subject_name': 'Matematika Wajib',
        'subject_code': 'MTK-W',
        'class_id': 'cls-xi-ipa-2',
        'class_name': 'XI IPA 2',
        'teacher_id': 'tch-budi',
        'teacher_name': 'Budi Hartono, S.Si.',
      });

      expect(activity.isActivity, isTrue);
      // Tipe kegiatan menampilkan activity_name, bukan nama mata pelajaran
      expect(activity.displayTitle, 'Upacara Bendera');
      // Guru pengampu tetap dipertahankan
      expect(activity.teacherName, 'Budi Hartono, S.Si.');

      expect(lesson.isActivity, isFalse);
      expect(lesson.displayTitle, 'Matematika Wajib');

      final list = [lesson, activity]..sort(ScheduleItem.compare);
      expect(list.first.id, 'sch-act');
      expect(list.last.id, 'sch-les');
    });

    test('MockScheduleRepository menerapkan scoping role & menolak rentang tidak valid', () async {
      final repo = MockScheduleRepository(latency: Duration.zero);

      // Siswa hanya melihat jadwal kelasnya (XI IPA 2)
      final studentRes = await repo.getSchedules(
        role: UserRole.siswa,
        dateFrom: mondayNov30,
        dateTo: DateTime(2026, 12, 4),
      );
      expect(studentRes.items, isNotEmpty);
      expect(
        studentRes.items.every((s) => s.classId == MockScheduleRepository.studentClassId),
        isTrue,
      );

      // Siswa Inti hanya melihat jadwal kelasnya sendiri
      final coreStudentRes = await repo.getSchedules(
        role: UserRole.siswaInti,
        dateFrom: mondayNov30,
        dateTo: DateTime(2026, 12, 4),
      );
      expect(
        coreStudentRes.items.every((s) => s.classId == MockScheduleRepository.studentClassId),
        isTrue,
      );

      // Guru hanya melihat jadwal dengan teacher_id miliknya lintas beberapa kelas
      final teacherRes = await repo.getSchedules(
        role: UserRole.guruMataPelajaran,
        dateFrom: mondayNov30,
        dateTo: DateTime(2026, 12, 4),
      );
      expect(
        teacherRes.items.every((s) => s.teacherId == MockScheduleRepository.loggedInTeacherId),
        isTrue,
      );
      expect(
        teacherRes.items.map((s) => s.className).toSet().length,
        greaterThan(1),
      );

      // Wali Kelas hanya melihat jadwal kelas tanggung jawabnya
      final homeroomRes = await repo.getSchedules(
        role: UserRole.waliKelas,
        dateFrom: mondayNov30,
        dateTo: DateTime(2026, 12, 4),
      );
      expect(
        homeroomRes.items.every((s) => s.classId == MockScheduleRepository.homeroomClassId),
        isTrue,
      );

      // Rentang tanggal tidak valid (dateTo < dateFrom) ditolak
      expect(
        () => repo.getSchedules(
          role: UserRole.siswa,
          dateFrom: DateTime(2026, 11, 30),
          dateTo: DateTime(2026, 11, 20),
        ),
        throwsA(isA<ScheduleInvalidRangeException>()),
      );
    });
  });

  group('EPIC 4 (F4.3) — Widget, Variasi Role & Detail Jadwal Tests', () {
    testWidgets('Komponen reusable FE 1 (Badge, Card, Filter, Empty, Loading, Error) tampil konsisten', (tester) async {
      final repo = MockScheduleRepository(latency: Duration.zero);
      final data = await repo.getSchedules(
        role: UserRole.siswa,
        dateFrom: mondayNov30,
        dateTo: mondayNov30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ScheduleCard(
                  schedule: data.items.first,
                  infoMode: ScheduleInfoMode.teacher,
                ),
                const ScheduleTypeBadge(type: ScheduleType.lesson),
                const ScheduleTypeBadge(type: ScheduleType.activity),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Upacara Bendera'), findsOneWidget);
      expect(find.text('Kegiatan'), findsWidgets);
      expect(find.text('Pelajaran'), findsOneWidget);
    });

    testWidgets('Variasi Siswa & Siswa Inti menampilkan Jadwal Kelas + guru pengampu + badge kegiatan & membuka Detail Read-Only', (tester) async {
      final repo = MockScheduleRepository(latency: Duration.zero);

      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            role: UserRole.siswa,
            repository: repo,
            initialDate: mondayNov30,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(JadwalSiswaView), findsOneWidget);
      expect(find.text('Jadwal Kelas'), findsOneWidget);
      expect(find.text('Siswa'), findsOneWidget);
      expect(find.text('Upacara Bendera'), findsOneWidget);
      expect(find.text('Matematika Wajib'), findsOneWidget);
      expect(find.text('Budi Hartono, S.Si.'), findsWidgets);
      // Kelas lain (XI IPA 1) tidak muncul pada daftar siswa XI IPA 2
      expect(find.text('XI IPA 1'), findsNothing);

      // Ketuk kartu Kegiatan -> DetailJadwalPage read-only (guru tetap tampil, tanpa tombol CRUD)
      await tester.tap(find.text('Upacara Bendera'));
      await tester.pumpAndSettle();

      expect(find.byType(DetailJadwalPage), findsOneWidget);
      expect(find.text('Detail Jadwal'), findsOneWidget);
      expect(find.text('Kegiatan Sekolah'), findsWidgets);
      expect(find.text('Upacara Bendera'), findsOneWidget);
      expect(find.text('Budi Hartono, S.Si.'), findsOneWidget);
      expect(find.text('Ubah'), findsNothing);
      expect(find.text('Hapus'), findsNothing);
      expect(find.text('Tambah'), findsNothing);

      // Variasi Siswa Inti
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('siswa_inti_app'),
          home: JadwalPage(
            key: const ValueKey('siswa_inti_jadwal'),
            role: UserRole.siswaInti,
            repository: repo,
            initialDate: mondayNov30,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(JadwalSiswaIntiView), findsOneWidget);
      expect(find.text('Siswa Inti'), findsOneWidget);
      expect(find.text('Jadwal Kelas'), findsOneWidget);
    });

    testWidgets('Variasi Guru (JadwalGuruView) menampilkan Jadwal Mengajar Saya & nama kelas lintas kelas', (tester) async {
      final repo = MockScheduleRepository(latency: Duration.zero);

      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            role: UserRole.guruMataPelajaran,
            repository: repo,
            initialDate: mondayNov30,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(JadwalGuruView), findsOneWidget);
      expect(find.text('Jadwal Mengajar Saya'), findsOneWidget);
      expect(find.text('Guru Mata Pelajaran'), findsOneWidget);
      expect(find.text('XI IPA 2'), findsWidgets);
      expect(find.text('XI IPA 1'), findsWidgets);
      expect(find.text('XII IPA 1'), findsOneWidget);
    });

    testWidgets('Variasi Wali Kelas (JadwalKelasView) menampilkan Jadwal Kelas & guru pengampu', (tester) async {
      final repo = MockScheduleRepository(latency: Duration.zero);

      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            role: UserRole.waliKelas,
            repository: repo,
            initialDate: mondayNov30,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(JadwalKelasView), findsOneWidget);
      expect(find.text('Jadwal Kelas'), findsOneWidget);
      expect(find.text('Wali Kelas'), findsOneWidget);
      expect(find.text('Budi Hartono, S.Si.'), findsWidgets);
    });

    testWidgets('Mode rentang tanggal mengelompokkan per hari & menolak rentang tidak valid', (tester) async {
      final repo = MockScheduleRepository(latency: Duration.zero);

      // Mode rentang valid (Senin 30 Nov - Selasa 1 Des 2026)
      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            role: UserRole.siswa,
            repository: repo,
            initialDate: mondayNov30,
            initialRangeStart: DateTime(2026, 11, 30),
            initialRangeEnd: DateTime(2026, 12, 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SENIN, 30 NOVEMBER 2026'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('SELASA, 1 DESEMBER 2026'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('SELASA, 1 DESEMBER 2026'), findsOneWidget);

      // Rentang tanggal tidak valid (tanggal akhir < tanggal mulai)
      final countBeforeInvalid = repo.requestCount;
      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            key: const ValueKey('invalid_range'),
            role: UserRole.siswa,
            repository: repo,
            initialDate: mondayNov30,
            initialRangeStart: DateTime(2026, 11, 30),
            initialRangeEnd: DateTime(2026, 11, 20),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('schedule_invalid_range_banner')),
        findsOneWidget,
      );
      expect(
        find.text(ScheduleDateRangeFilter.invalidRangeMessage),
        findsWidgets,
      );
      // Tidak memanggil repository jika rentang sudah tidak valid di FE
      expect(repo.requestCount, countBeforeInvalid);
    });

    testWidgets('State Loading, Empty, Error + Retry, dan Special Role State tampil sesuai PRD', (tester) async {
      // Loading state saat request berjalan
      final slowRepo = MockScheduleRepository(
        latency: const Duration(milliseconds: 200),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            role: UserRole.siswa,
            repository: slowRepo,
            initialDate: mondayNov30,
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(ScheduleLoadingState), findsOneWidget);
      await tester.pumpAndSettle();

      // Empty state pada rentang tanggal kosong
      final emptyRepo = MockScheduleRepository(
        latency: Duration.zero,
        simulateEmpty: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            key: const ValueKey('empty_range'),
            role: UserRole.siswa,
            repository: emptyRepo,
            initialDate: mondayNov30,
            initialRangeStart: DateTime(2026, 11, 30),
            initialRangeEnd: DateTime(2026, 12, 4),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ScheduleEmptyState), findsOneWidget);
      expect(
        find.text('Belum ada jadwal pada rentang tanggal ini'),
        findsOneWidget,
      );

      // Error state + Retry tetap mempertahankan rentang & memuat ulang
      final errRepo = MockScheduleRepository(
        latency: Duration.zero,
        simulateNetworkError: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            key: const ValueKey('error_state'),
            role: UserRole.siswa,
            repository: errRepo,
            initialDate: mondayNov30,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ScheduleErrorState), findsOneWidget);
      expect(find.text('Gagal memuat data. Coba lagi.'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);

      errRepo.simulateNetworkError = false;
      await tester.tap(find.byKey(const Key('schedule_retry_button')));
      await tester.pumpAndSettle();
      expect(find.text('Upacara Bendera'), findsOneWidget);

      // Special Role State (Siswa tanpa kelas, Guru tanpa jadwal, Wali Kelas belum ditugaskan)
      final noRelRepo = MockScheduleRepository(
        latency: Duration.zero,
        simulateNoRelation: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            key: const ValueKey('no_rel_siswa'),
            role: UserRole.siswa,
            repository: noRelRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Anda belum tergabung di kelas manapun'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            key: const ValueKey('no_rel_guru'),
            role: UserRole.guruMataPelajaran,
            repository: noRelRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Belum ada jadwal mengajar untuk Anda'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: JadwalPage(
            key: const ValueKey('no_rel_wali'),
            role: UserRole.waliKelas,
            repository: noRelRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Anda belum ditugaskan sebagai wali kelas'),
        findsOneWidget,
      );
    });
  });
}
