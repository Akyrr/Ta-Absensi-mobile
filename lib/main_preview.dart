import 'package:flutter/material.dart';

import 'core/constants/session.dart';
import 'core/theme/app_theme.dart';
import 'features/absensi/pages/absensi_page.dart';
import 'features/attendance_fallback/pages/fallback_schedule_list_page.dart';
import 'features/attendance_history/pages/class_attendance_page.dart';
import 'features/attendance_history/pages/my_attendance_page.dart';
import 'features/attendance_input/pages/teacher_schedule_list_page.dart';
import 'features/attendance_report/pages/attendance_report_page.dart';
import 'features/auth/reset_kata_sandi/forgot_password_page.dart';
import 'features/class_data/pages/my_class_page.dart';
import 'features/home/home.dart';
import 'features/jadwal/pages/jadwal_page.dart';
import 'features/jurnal/pages/jurnal_page.dart';
import 'features/leave_approval/pages/leave_approval_list_page.dart';
import 'features/leave_request/pages/leave_request_page.dart';
import 'features/notifications/pages/notifications_page.dart';
import 'features/permission_letter/pages/permission_letter_page.dart';
import 'features/student_data/pages/homeroom_students_page.dart';
import 'features/subject_data/pages/my_subjects_page.dart';

// FILE SEMENTARA UNTUK PREVIEW. Jangan di-commit.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Preview',
      theme: AppTheme.lightTheme,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const DummyLogin(),
        '/forgot-password': (_) => const ForgotPasswordPage(),
        '/home': (context) {
          final role =
              ModalRoute.of(context)?.settings.arguments as String? ?? 'guru';
          return HomePage(activeRole: role);
        },
        '/absensi': (_) => const AbsensiPage(),
        '/jurnal': (_) => const JurnalPage(),
        '/jadwal': (_) => const JadwalPage(),
        '/my-attendance': (_) =>
            MyAttendancePage(activeRole: UserSession().currentRole),
        '/class-attendance': (_) =>
            ClassAttendancePage(activeRole: UserSession().currentRole),
        '/teacher-attendance-input': (_) =>
            TeacherScheduleListPage(activeRole: UserSession().currentRole),
        '/fallback-attendance-input': (_) =>
            FallbackScheduleListPage(activeRole: UserSession().currentRole),
        '/leave-request': (_) =>
            LeaveRequestPage(activeRole: UserSession().currentRole),
        '/permission-letter': (_) =>
            PermissionLetterPage(activeRole: UserSession().currentRole),
        '/leave-approval': (_) =>
            LeaveApprovalListPage(activeRole: UserSession().currentRole),
        '/attendance-report': (_) =>
            AttendanceReportPage(activeRole: UserSession().currentRole),
        '/homeroom-students': (_) =>
            HomeroomStudentsPage(role: UserSession().currentRole),
        '/my-class': (_) => MyClassPage(role: UserSession().currentRole),
        '/my-subjects': (_) => MySubjectsPage(role: UserSession().currentRole),
        '/notifications': (_) =>
            NotificationsPage(role: UserSession().currentRole),
      },
    ),
  );
}

class DummyLogin extends StatefulWidget {
  const DummyLogin({super.key});

  @override
  State<DummyLogin> createState() => _DummyLoginState();
}

class _DummyLoginState extends State<DummyLogin> {
  final _email = TextEditingController(text: 'guru@test.com');
  final _pass = TextEditingController(text: '12345678');
  String? _error;

  // Hanya 'guru' yang pasti dikenali HomePage. Peran lain tebakan.
  static const _accounts = {
    'guru@test.com': 'guru',
    'wali@test.com': 'wali_kelas',
    'siswa@test.com': 'siswa',
  };

  void _login() {
    final role = _accounts[_email.text.trim().toLowerCase()];
    if (role == null || _pass.text != '12345678') {
      setState(() => _error = 'Surel atau kata sandi salah.');
      return;
    }
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/home', (_) => false, arguments: role);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFEF),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Masuk (Dummy)',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextField(
                  controller: _email,
                  decoration: const InputDecoration(
                      labelText: 'Surel',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pass,
                  obscureText: true,
                  onSubmitted: (_) => _login(),
                  decoration: const InputDecoration(
                      labelText: 'Kata Sandi',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder()),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _login,
                    child: const Text('Masuk'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'guru@test.com / wali@test.com / siswa@test.com\nKata sandi: 12345678',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}