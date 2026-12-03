import 'package:e_absensi/core/constants/role.dart';
import 'package:e_absensi/core/widgets/epic3_master_widgets.dart';
import 'package:e_absensi/features/class_data/pages/my_class_page.dart';
import 'package:e_absensi/features/class_data/pages/teacher_class_detail_page.dart';
import 'package:e_absensi/features/class_data/repositories/class_data_repository.dart';
import 'package:e_absensi/features/home/home.dart';
import 'package:e_absensi/features/student_data/pages/homeroom_students_page.dart';
import 'package:e_absensi/features/student_data/repositories/student_data_repository.dart';
import 'package:e_absensi/features/subject_data/pages/my_subjects_page.dart';
import 'package:e_absensi/features/subject_data/repositories/subject_data_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EPIC 3 — Role Access & Repository Unit Tests', () {
    test(
      'F3.1 StudentDataRepository hanya mengizinkan Wali Kelas & pencarian parsial',
      () async {
        final repo = MockStudentDataRepository();

        // Wali Kelas berhasil memuat 32 siswa XI IPA 2
        final result = await repo.getHomeroomStudents(role: UserRole.waliKelas);
        expect(result.isAssignedHomeroom, isTrue);
        expect(result.className, 'XI IPA 2');
        expect(result.totalStudentsInClass, 32);
        expect(result.students.length, 32);
        expect(result.students.first.fullName, 'Aditya Pratama');
        expect(result.students.first.nisn, '0051234501');

        // Pencarian parsial case-insensitive berdasarkan nama
        final byName = await repo.getHomeroomStudents(
          role: UserRole.waliKelas,
          searchQuery: 'alya',
        );
        expect(byName.students.length, 1);
        expect(byName.students.first.fullName, 'Alya Nuraini');

        // Pencarian parsial berdasarkan NISN
        final byNisn = await repo.getHomeroomStudents(
          role: UserRole.waliKelas,
          searchQuery: '4503',
        );
        expect(byNisn.students.length, 1);
        expect(byNisn.students.first.fullName, 'Bagas Setiawan');

        // Role selain Wali Kelas ditolak (FORBIDDEN)
        for (final forbiddenRole in [
          UserRole.guru,
          UserRole.siswaInti,
          UserRole.siswa,
        ]) {
          expect(
            () => repo.getHomeroomStudents(role: forbiddenRole),
            throwsException,
          );
        }
      },
    );

    test(
      'F3.3 ClassDataRepository mengembalikan data sesuai role & menjaga privasi Detail Kelas Guru',
      () async {
        final repo = MockClassDataRepository();

        // Siswa & Siswa Inti mendapatkan 1 kelas + 31 nama teman sekelas (tanpa NISN)
        final studentClasses = await repo.getMyClasses(role: UserRole.siswa);
        expect(studentClasses.length, 1);
        expect(studentClasses.first.name, 'XI IPA 2');
        expect(studentClasses.first.classmatesCount, 31);
        expect(studentClasses.first.classmateNames.length, 31);

        // Guru Mata Pelajaran mendapatkan 6 kelas yang diajar
        final teacherClasses = await repo.getMyClasses(role: UserRole.guru);
        expect(teacherClasses.length, 6);
        expect(teacherClasses.first.name, 'X IPA 1');

        // Detail Kelas Guru TIDAK menampilkan daftar siswa
        final detail = await repo.getClassDetailForTeacher(
          role: UserRole.guru,
          classId: 'cls-xi-ipa-2',
        );
        expect(detail.name, 'XI IPA 2');
        expect(detail.homeroomTeacherName, 'Ratna Wulandari, S.Pd.');
        expect(detail.academicYearName, '2026/2027');
        expect(detail.classmateNames, isEmpty);
        expect(detail.classmatesCount, 0);
      },
    );

    test(
      'F3.4 SubjectDataRepository hanya mengizinkan Guru Mata Pelajaran',
      () async {
        final repo = MockSubjectDataRepository();

        final subjects = await repo.getMySubjects(role: UserRole.guru);
        expect(subjects.length, 5);
        expect(subjects.first.code, 'MTK-W');
        expect(subjects.first.name, 'Matematika Wajib');

        for (final forbiddenRole in [
          UserRole.waliKelas,
          UserRole.siswaInti,
          UserRole.siswa,
        ]) {
          expect(
            () => repo.getMySubjects(role: forbiddenRole),
            throwsException,
          );
        }
      },
    );
  });

  group('EPIC 3 — Widget & State Handling Tests', () {
    testWidgets(
      'F3.1 HomeroomStudentsPage menampilkan daftar siswa, pencarian, dan empty states',
      (tester) async {
        final repo = MockStudentDataRepository();

        await tester.pumpWidget(
          MaterialApp(
            home: HomeroomStudentsPage(
              role: UserRole.waliKelas,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Siswa Kelas Saya'), findsOneWidget);
        expect(find.text('XI IPA 2 • 32 siswa'), findsOneWidget);
        expect(find.text('Aditya Pratama'), findsOneWidget);
        expect(find.text('NISN 0051234501'), findsOneWidget);

        // Uji pencarian
        await tester.enterText(
          find.byKey(const Key('f31_search_input')),
          'Citra',
        );
        await tester.pumpAndSettle();
        expect(find.text('Citra Maharani'), findsOneWidget);
        expect(find.text('Aditya Pratama'), findsNothing);

        // Uji Empty State: Kelas belum memiliki siswa
        final emptyRepo = MockStudentDataRepository(simulateEmptyClass: true);
        await tester.pumpWidget(
          MaterialApp(
            home: HomeroomStudentsPage(
              key: const ValueKey('empty_class'),
              role: UserRole.waliKelas,
              repository: emptyRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Belum ada siswa di kelas ini'), findsOneWidget);

        // Uji Empty State: Belum ditugaskan sebagai wali kelas
        final unassignedRepo = MockStudentDataRepository(
          simulateUnassignedHomeroom: true,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: HomeroomStudentsPage(
              key: const ValueKey('unassigned_homeroom'),
              role: UserRole.waliKelas,
              repository: unassignedRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Anda belum ditugaskan sebagai wali kelas'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'F3.3 MyClassPage Siswa menampilkan info kelas & Teman Sekelas tanpa NISN',
      (tester) async {
        final repo = MockClassDataRepository();

        await tester.pumpWidget(
          MaterialApp(
            home: MyClassPage(role: UserRole.siswa, repository: repo),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kelas Saya'), findsOneWidget);
        expect(find.text('Tahun ajaran 2026/2027'), findsOneWidget);
        expect(find.text('XI IPA 2'), findsOneWidget);
        expect(find.text('Kelas XI'), findsOneWidget);
        expect(find.text('Ratna Wulandari, S.Pd.'), findsOneWidget);
        expect(find.text('Teman Sekelas'), findsOneWidget);
        expect(find.text('31 siswa'), findsOneWidget);
        expect(find.text('Aditya Pratama'), findsOneWidget);
        // Pastikan NISN tidak bocor di halaman Siswa
        expect(find.textContaining('00512345'), findsNothing);
      },
    );

    testWidgets(
      'F3.3 & F3.4 Guru Mata Pelajaran menampilkan daftar kelas, Detail Kelas tanpa siswa, dan tab Mata Pelajaran',
      (tester) async {
        final classRepo = MockClassDataRepository();
        final subjectRepo = MockSubjectDataRepository();

        await tester.pumpWidget(
          MaterialApp(
            home: MyClassPage(
              role: UserRole.guru,
              repository: classRepo,
              subjectRepository: subjectRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('6 kelas yang Anda ajar'), findsOneWidget);
        expect(find.text('X IPA 1'), findsOneWidget);
        expect(find.text('XI IPA 2'), findsOneWidget);

        // Beralih ke tab Mata Pelajaran melalui segmented tab di header
        await tester.tap(find.byKey(const Key('epic3_tab_mapel')));
        await tester.pumpAndSettle();

        expect(find.text('Mata Pelajaran Saya'), findsOneWidget);
        expect(find.text('5 mata pelajaran yang Anda ampu'), findsOneWidget);
        expect(find.text('MTK-W'), findsOneWidget);
        expect(find.text('Matematika Wajib'), findsOneWidget);

        // Uji halaman Detail Kelas Guru secara langsung
        await tester.pumpWidget(
          MaterialApp(
            home: TeacherClassDetailPage(
              classId: 'cls-xi-ipa-2',
              role: UserRole.guru,
              repository: classRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Detail Kelas'), findsOneWidget);
        expect(find.text('Informasi singkat kelas'), findsOneWidget);
        expect(find.text('XI IPA 2'), findsOneWidget);
        expect(find.text('2026/2027'), findsOneWidget);
        expect(
          find.text(
            'Informasi kelas bersifat lihat-saja. Perubahan data dilakukan melalui platform web.',
          ),
          findsOneWidget,
        );
        expect(find.text('Teman Sekelas'), findsNothing);
      },
    );

    testWidgets(
      'F3.4 MySubjectsPage menampilkan empty state & error state dengan benar',
      (tester) async {
        final emptyRepo = MockSubjectDataRepository(
          simulateEmptySubjects: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: MySubjectsPage(role: UserRole.guru, repository: emptyRepo),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Belum ada mata pelajaran yang diampu'),
          findsOneWidget,
        );

        final errorRepo = MockSubjectDataRepository(simulateNetworkError: true);
        await tester.pumpWidget(
          MaterialApp(
            home: MySubjectsPage(
              key: const ValueKey('error_subjects'),
              role: UserRole.guru,
              repository: errorRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Gagal memuat data. Coba lagi.'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsOneWidget);
      },
    );

    testWidgets(
      'Epic3BottomNavBar & NotificationsPage menampilkan 5 tab sesuai mockup dan fitur tandai dibaca',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: HomePage(activeRole: 'wali_kelas')),
        );
        await tester.pumpAndSettle();

        // Pastikan 5 tab bawah tampil sesuai gambar desain Wali Kelas:
        // Beranda | Siswa Kelas | Jadwal | Notifikasi | Profil
        final navBar = find.byType(Epic3BottomNavBar);
        expect(
          find.descendant(of: navBar, matching: find.text('Beranda')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('Siswa Kelas')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('Jadwal')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('Notifikasi')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: navBar, matching: find.text('Profil')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('epic3_nav_notif_dot')), findsOneWidget);

        // Buka tab Notifikasi (index 3)
        await tester.tap(find.byKey(const Key('epic3_bottom_nav_3')));
        await tester.pumpAndSettle();

        expect(find.text('2 pemberitahuan belum dibaca'), findsOneWidget);
        expect(find.text('Tandai Dibaca'), findsOneWidget);

        // Tandai semua sudah dibaca -> dot merah pada bottom bar hilang
        await tester.tap(find.text('Tandai Dibaca'));
        await tester.pumpAndSettle();

        expect(find.text('Semua pemberitahuan sudah dibaca'), findsOneWidget);
        expect(find.byKey(const Key('epic3_nav_notif_dot')), findsNothing);
      },
    );
  });
}
