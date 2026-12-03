import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/pages/login_page.dart';
import 'features/auth/pages/role_selection_page.dart';
import 'features/auth/reset_kata_sandi/forgot_password_page.dart';
import 'features/auth/reset_kata_sandi/new_password_page.dart';
import 'features/jadwal/pages/jadwal_page.dart';
import 'features/jurnal/pages/jurnal_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Absensi Preview (EPIC 5)',
      theme: AppTheme.lightTheme,
      home: const RoleSelectionPage(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/new-password': (context) {
          final email =
              ModalRoute.of(context)?.settings.arguments as String? ?? '';
          return NewPasswordPage(email: email);
        },
        '/jadwal': (context) => const JadwalPage(),
        '/jurnal': (context) => const JurnalPage(),
      },
    ),
  );
}
