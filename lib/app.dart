import 'package:flutter/material.dart';

import 'core/constants/session.dart';
import 'core/theme/app_theme.dart';
import 'features/absensi/pages/absensi_page.dart';
import 'features/attendance_fallback/pages/fallback_schedule_list_page.dart';
import 'features/attendance_history/pages/class_attendance_page.dart';
import 'features/attendance_history/pages/my_attendance_page.dart';
import 'features/attendance_input/pages/teacher_schedule_list_page.dart';
import 'features/attendance_report/pages/attendance_report_page.dart';
import 'features/auth/pages/login_page.dart';
import 'features/auth/pages/splash_screen.dart';
import 'features/auth/reset_kata_sandi/forgot_password_page.dart';
import 'features/auth/reset_kata_sandi/new_password_page.dart';
import 'features/home/home.dart';
import 'features/jadwal/pages/jadwal_page.dart';
import 'features/jurnal/pages/jurnal_page.dart';
import 'features/leave_approval/pages/leave_approval_list_page.dart';
import 'features/leave_request/pages/leave_request_page.dart';
import 'features/permission_letter/pages/permission_letter_page.dart';
import 'features/class_data/pages/my_class_page.dart';
import 'features/notifications/pages/notifications_page.dart';
import 'features/student_data/pages/homeroom_students_page.dart';
import 'features/subject_data/pages/my_subjects_page.dart';

class AbsensiJurnalApp extends StatelessWidget {
  const AbsensiJurnalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Disposisi',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/home': (context) {
          final role =
              ModalRoute.of(context)?.settings.arguments as String? ?? 'guru';
          return HomePage(activeRole: role);
        },
        // Halaman OTP dan Kata Sandi Baru tidak didaftarkan di sini karena
        // butuh parameter email; keduanya dibuka lewat Navigator.push.
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/new-password': (context) {
          final email =
              ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return NewPasswordPage(email: email);
        },
        '/absensi': (context) => const AbsensiPage(),
        '/jurnal': (context) => const JurnalPage(),
        '/jadwal': (context) => const JadwalPage(),
        '/my-attendance': (context) =>
            MyAttendancePage(activeRole: UserSession().currentRole),
        '/class-attendance': (context) =>
            ClassAttendancePage(activeRole: UserSession().currentRole),
        '/teacher-attendance-input': (context) =>
            TeacherScheduleListPage(activeRole: UserSession().currentRole),
        '/fallback-attendance-input': (context) =>
            FallbackScheduleListPage(activeRole: UserSession().currentRole),
        '/leave-request': (context) =>
            LeaveRequestPage(activeRole: UserSession().currentRole),
        '/permission-letter': (context) =>
            PermissionLetterPage(activeRole: UserSession().currentRole),
        '/leave-approval': (context) =>
            LeaveApprovalListPage(activeRole: UserSession().currentRole),
        '/attendance-report': (context) =>
            AttendanceReportPage(activeRole: UserSession().currentRole),
        '/homeroom-students': (context) =>
            HomeroomStudentsPage(role: UserSession().currentRole),
        '/my-class': (context) =>
            MyClassPage(role: UserSession().currentRole),
        '/my-subjects': (context) =>
            MySubjectsPage(role: UserSession().currentRole),
        '/notifications': (context) =>
            NotificationsPage(role: UserSession().currentRole),
      },
    );
  }
}