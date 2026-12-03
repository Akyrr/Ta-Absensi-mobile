// lib/features/auth/reset_kata_sandi/new_password_page.dart

import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../services/auth_service.dart';
import '../pages/login_page.dart';
import '../widgets/auth_widgets.dart';
import 'otp_verification_page.dart';

class NewPasswordPage extends StatefulWidget {
  final String email;
  final Future<void> Function(String email, String newPassword)?
  onResetPassword;

  const NewPasswordPage({super.key, required this.email, this.onResetPassword});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showPass = false;
  bool _showConfirm = false;
  bool _loading = false;
  String? _passError;
  String? _confirmError;
  String? _serverError;
  bool _otpNeedsReverify = false;

  String get _pass => _passCtrl.text;

  bool get _hasLength => _pass.length >= 8;
  bool get _hasCase =>
      RegExp(r'[a-z]').hasMatch(_pass) && RegExp(r'[A-Z]').hasMatch(_pass);
  bool get _hasNumber => RegExp(r'\d').hasMatch(_pass);
  int get _score => [_hasLength, _hasCase, _hasNumber].where((e) => e).length;
  bool get _allValid => _score == 3;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _goToOtp() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerificationPage(
          email: widget.email,
          onResetPassword: widget.onResetPassword,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    String? pe;
    String? ce;
    if (_pass.isEmpty) {
      pe = 'Kata sandi baru wajib diisi';
    } else if (!_allValid) {
      pe = 'Kata sandi belum memenuhi persyaratan';
    }
    if (_confirmCtrl.text.isEmpty) {
      ce = 'Konfirmasi kata sandi baru wajib diisi';
    } else if (_confirmCtrl.text != _pass) {
      ce = 'Konfirmasi kata sandi baru tidak sesuai';
    }

    setState(() {
      _passError = pe;
      _confirmError = ce;
      _serverError = null;
      _otpNeedsReverify = false;
    });
    if (pe != null || ce != null) return;

    setState(() => _loading = true);
    try {
      final resetter = widget.onResetPassword ?? AuthService.resetPassword;
      await resetter(widget.email, _pass);
      if (!mounted) return;
      setState(() => _loading = false);
      _showSuccess();
    } on AuthException catch (e) {
      if (!mounted) return;
      final otpIssue =
          e.code == 'OTP_INVALID' ||
          e.code == 'OTP_EXPIRED' ||
          e.code == 'OTP_TOO_MANY_ATTEMPTS';
      setState(() {
        _loading = false;
        _otpNeedsReverify = otpIssue;
        _serverError = _mapAuthError(e);
      });
    } on RateLimitException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _serverError = 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _serverError =
            'Gagal terhubung ke server. Periksa koneksi jaringan Anda.';
      });
    }
  }

  String _mapAuthError(AuthException e) {
    switch (e.code) {
      case 'OTP_INVALID':
        return 'Kode OTP tidak valid. Silakan masukkan ulang kode OTP Anda.';
      case 'OTP_EXPIRED':
        return 'Kode OTP telah kedaluwarsa. Silakan minta kode baru.';
      case 'OTP_TOO_MANY_ATTEMPTS':
        return 'Terlalu banyak percobaan OTP. Silakan minta kode baru.';
      case 'VALIDATION_ERROR':
        return e.errors.isNotEmpty
            ? e.errors.first
            : 'Kata sandi baru tidak valid.';
      default:
        return e.message.isNotEmpty
            ? e.message
            : 'Gagal mengubah kata sandi. Coba lagi.';
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.brandPrimary.withValues(alpha: 0.42),
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.backgroundWhite,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Lingkaran halo hijau lembut sesuai desain referensi
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.borderPrimary,
                          width: 1.1,
                        ),
                      ),
                    ),
                    Container(
                      width: 66,
                      height: 66,
                      decoration: const BoxDecoration(
                        color: AppColors.statusHadirBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 32,
                        color: AppColors.statusSuccess,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Password berhasil diganti',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Demi keamanan, semua sesi diakhiri. Silakan masuk kembali.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                key: const Key('new_password_back_to_login_dialog_btn'),
                label: 'Masuk Kembali',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _goToLogin();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      showFooter: false,
      card: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Kata Sandi Baru',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Buat Kata Sandi Baru',
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Kata Sandi Baru'),
          TextField(
            key: const Key('new_password_input'),
            controller: _passCtrl,
            obscureText: !_showPass,
            onChanged: (_) => setState(() {
              _passError = null;
              _serverError = null;
            }),
            decoration: fieldDecoration(
              hint: 'Masukkan kata sandi baru',
              error: _passError != null,
              suffix: IconButton(
                key: const Key('new_password_toggle'),
                icon: Icon(
                  _showPass
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: _passError != null
                      ? AppColors.statusError
                      : AppColors.textPrimary,
                ),
                onPressed: () => setState(() => _showPass = !_showPass),
              ),
            ),
          ),
          if (_passError != null) FieldError(_passError!),
          const SizedBox(height: 14),
          const FieldLabel('Konfirmasi kata sandi baru'),
          TextField(
            key: const Key('confirm_password_input'),
            controller: _confirmCtrl,
            obscureText: !_showConfirm,
            onChanged: (_) => setState(() {
              _confirmError = null;
              _serverError = null;
            }),
            decoration: fieldDecoration(
              hint: 'Ulangi Kata Sandi Baru',
              error: _confirmError != null,
              suffix: IconButton(
                key: const Key('confirm_password_toggle'),
                icon: Icon(
                  _showConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: _confirmError != null
                      ? AppColors.statusError
                      : AppColors.textPrimary,
                ),
                onPressed: () => setState(() => _showConfirm = !_showConfirm),
              ),
            ),
          ),
          if (_confirmError != null) FieldError(_confirmError!),
          const SizedBox(height: 16),
          _strengthMeter(),
          const SizedBox(height: 12),
          _rule('Minimal 8 Karakter', _hasLength),
          _rule('Mengandung huruf besar dan kecil', _hasCase),
          _rule('Mengandung minimal 1 angka', _hasNumber),
          if (_serverError != null) ...[
            const SizedBox(height: 14),
            InfoBanner(
              type: BannerType.error,
              text: _serverError!,
              trailing: _otpNeedsReverify && widget.email.isNotEmpty
                  ? TextButton(
                      onPressed: _goToOtp,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Kembali ke Verifikasi OTP',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statusError,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
          const SizedBox(height: 20),
          PrimaryButton(
            key: const Key('new_password_submit_btn'),
            label: _loading ? 'Menyimpan...' : 'Simpan Kata Sandi',
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              key: const Key('new_password_back_login_link'),
              onPressed: _goToLogin,
              child: const Text(
                'Kembali ke Halaman Masuk',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _strengthMeter() {
    final color = _score == 3
        ? AppColors.statusSuccess
        : (_score == 2 ? AppColors.statusWarning : AppColors.statusError);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kekuatan Kata Sandi',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(3, (i) {
            final active = _pass.isNotEmpty && i < _score;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 3.5,
                margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                decoration: BoxDecoration(
                  color: active ? color : AppColors.borderSecondary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _rule(String text, bool ok) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_outline : Icons.radio_button_unchecked,
            size: 15,
            color: ok ? AppColors.statusSuccess : AppColors.textTertiary,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              color: ok ? AppColors.textPrimary : AppColors.textTertiary,
              fontWeight: ok ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
