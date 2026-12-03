import 'package:e_absensi/features/auth/pages/login_page.dart';
import 'package:e_absensi/features/auth/reset_kata_sandi/forgot_password_page.dart';
import 'package:e_absensi/features/auth/reset_kata_sandi/new_password_page.dart';
import 'package:e_absensi/features/auth/reset_kata_sandi/otp_verification_page.dart';
import 'package:e_absensi/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Alur Lupa Kata Sandi -> OTP -> Kata Sandi Baru', () {
    testWidgets('Tombol Lupa Kata Sandi di LoginPage terhubung ke ForgotPasswordPage', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('login_forgot_password_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordPage), findsOneWidget);
      expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
    });

    testWidgets('Alur penuh ForgotPasswordPage -> OtpVerificationPage -> NewPasswordPage -> Success Dialog -> LoginPage', (tester) async {
      String? resetEmail;
      String? resetPass;

      await tester.pumpWidget(
        MaterialApp(
          home: ForgotPasswordPage(
            onSendOtp: (_) async {},
            onVerifyOtp: (_, code) async =>
                code == 'AB12CD' ? OtpResult.success : OtpResult.invalid,
            onResetPassword: (email, newPassword) async {
              resetEmail = email;
              resetPass = newPassword;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Kirim OTP dari ForgotPasswordPage
      await tester.enterText(find.byType(TextField), 'siswa@eabsensi.sch.id');
      await tester.tap(find.text('Kirim Kode OTP'));
      await tester.pumpAndSettle();

      expect(find.text('Lanjutkan Verifikasi'), findsOneWidget);
      await tester.tap(find.text('Lanjutkan Verifikasi'));
      await tester.pumpAndSettle();

      // 2. Verifikasi 6 karakter OTP
      expect(find.byType(OtpVerificationPage), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'ab12cd');
      await tester.pump();
      await tester.tap(find.text('Verifikasi'));
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();

      // 3. Halaman Kata Sandi Baru sesuai desain mockup
      expect(find.byType(NewPasswordPage), findsOneWidget);
      expect(find.text('Kata Sandi Baru'), findsWidgets);
      expect(find.text('Buat Kata Sandi Baru'), findsOneWidget);
      expect(find.text('Kekuatan Kata Sandi'), findsOneWidget);
      expect(find.text('Minimal 8 Karakter'), findsOneWidget);
      expect(find.text('Mengandung huruf besar dan kecil'), findsOneWidget);
      expect(find.text('Mengandung minimal 1 angka'), findsOneWidget);

      // Validasi kosong (Screen 1 mockup)
      await tester.tap(find.byKey(const Key('new_password_submit_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Kata sandi baru wajib diisi'), findsOneWidget);

      // Validasi konfirmasi tidak sesuai (Screen 2 mockup)
      await tester.enterText(
        find.byKey(const Key('new_password_input')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_password_input')),
        'Beda1234',
      );
      await tester.tap(find.byKey(const Key('new_password_submit_btn')));
      await tester.pumpAndSettle();
      expect(
        find.text('Konfirmasi kata sandi baru tidak sesuai'),
        findsOneWidget,
      );

      // Submit valid (Screen 3 -> Screen 4 mockup)
      await tester.enterText(
        find.byKey(const Key('confirm_password_input')),
        'Password123',
      );
      await tester.tap(find.byKey(const Key('new_password_submit_btn')));
      await tester.pumpAndSettle();

      expect(resetEmail, 'siswa@eabsensi.sch.id');
      expect(resetPass, 'Password123');
      expect(find.text('Password berhasil diganti'), findsOneWidget);
      expect(
        find.text(
          'Demi keamanan, semua sesi diakhiri. Silakan masuk kembali.',
        ),
        findsOneWidget,
      );
      expect(find.text('Masuk Kembali'), findsOneWidget);

      // Tap Masuk Kembali -> kembali ke LoginPage
      await tester.tap(
        find.byKey(const Key('new_password_back_to_login_dialog_btn')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('NewPasswordPage menangani AuthException (OTP_INVALID) tanpa crash/hang', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: NewPasswordPage(
            email: 'siswa@eabsensi.sch.id',
            onResetPassword: (_, _) async {
              throw AuthException('OTP_INVALID', 'Kode OTP salah.');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('new_password_input')),
        'Password123',
      );
      await tester.enterText(
        find.byKey(const Key('confirm_password_input')),
        'Password123',
      );
      await tester.tap(find.byKey(const Key('new_password_submit_btn')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Kode OTP tidak valid. Silakan masukkan ulang kode OTP Anda.',
        ),
        findsOneWidget,
      );
      expect(find.text('Kembali ke Verifikasi OTP'), findsOneWidget);
    });
  });
}
