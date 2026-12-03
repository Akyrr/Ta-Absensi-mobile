import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_color.dart';
import '../../../services/auth_service.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _confirmKey = GlobalKey<FormFieldState<String>>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nisnController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  bool _isSuccess = false;
  String? _errorMessage;

  String get _password => _passwordController.text;

  bool get _hasMinLength => _password.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_password);
  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(_password);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_password);

  int get _passwordScore => [
        _hasMinLength,
        _hasUppercase && _hasLowercase,
        _hasNumber,
      ].where((condition) => condition).length;

  bool get _allRulesMet => _passwordScore == 3;

  String get _passwordStrength {
    if (_passwordScore == 3) return 'Kuat';
    if (_passwordScore == 2) return 'Sedang';
    return 'Lemah';
  }

  Color get _passwordStrengthColor {
    if (_passwordScore == 3) return AppColors.statusSuccess;
    if (_passwordScore == 2) return AppColors.statusWarning;
    return AppColors.statusError;
  }

  /// Tombol "Daftar Sekarang" hanya aktif kalau semua kolom sudah valid.
  bool get _isFormValid {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final nisn = _nisnController.text;
    return name.length >= 2 &&
        name.length <= 150 &&
        email.length <= 255 &&
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) &&
        RegExp(r'^\d{10}$').hasMatch(nisn) &&
        _allRulesMet &&
        _password.length <= 72 &&
        _confirmPasswordController.text == _password;
  }

  bool get _canSubmit => _isFormValid && !_isLoading && !_isSuccess;

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    for (final c in [
      _nameController,
      _emailController,
      _nisnController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      c.addListener(_refresh);
    }
    _passwordFocus.addListener(_refresh);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nisnController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Ubah kode error backend menjadi pesan untuk pengguna.
  String _messageFromBody(Map<String, dynamic> body) {
    final code = body['code'];
    switch (code) {
      case 'CONFLICT':
        return 'Surel atau NISN sudah terdaftar. Gunakan data lain atau masuk ke akun Anda.';
      case 'VALIDATION_ERROR':
        final errors = body['errors'];
        if (errors is List && errors.isNotEmpty) {
          return errors.map((e) => e.toString()).join('\n');
        }
        return 'Data yang dimasukkan tidak valid.';
      case 'RATE_LIMITED':
        return 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
      default:
        final message = body['message'];
        return (message is String && message.isNotEmpty)
            ? message
            : 'Terjadi kesalahan saat mendaftar.';
    }
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _isSuccess = false;
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final body = await AuthService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        nisn: _nisnController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (body['code'] == 'AUTH_REGISTER_SUCCESS') {
        setState(() {
          _isLoading = false;
          _isSuccess = true;
        });

        // Registrasi tidak mengembalikan token, jadi arahkan ke halaman masuk.
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = _messageFromBody(body);
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Gagal terhubung ke server. Periksa koneksi jaringan Anda.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            final formWidth = screenWidth >= 700
                ? 520.0
                : (screenWidth - 32).clamp(280.0, 520.0).toDouble();

            return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      (screenHeight - 40).clamp(0.0, double.infinity),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: formWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 20),
                        _buildRegistrationCard(),
                        const SizedBox(height: 18),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Material(
                  color: AppColors.backgroundWhite,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 21,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.brandPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.textWhite,
                  size: 27,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Buat Akun Baru',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Lengkapi data diri untuk memulai presensi dan jurnal sekolah.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationCard() {
    final showRules = _passwordFocus.hasFocus ||
        (_password.isNotEmpty && !_allRulesMet);
    final showStrength = _passwordFocus.hasFocus && _password.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isSuccess) ...[
              _buildSuccessBanner(),
              const SizedBox(height: 16),
            ],
            if (_errorMessage != null) ...[
              _buildErrorBanner(_errorMessage!),
              const SizedBox(height: 16),
            ],

            _buildLabel('Nama Lengkap'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: _fieldTextStyle(),
              decoration: _inputDecoration(hint: 'Masukkan nama lengkap'),
              validator: (value) {
                final v = value?.trim() ?? '';
                if (v.isEmpty) return 'Nama lengkap wajib diisi';
                if (v.length < 2) return 'Nama minimal 2 karakter';
                if (v.length > 150) return 'Nama maksimal 150 karakter';
                return null;
              },
            ),

            const SizedBox(height: 14),
            _buildLabel('Surel'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: _fieldTextStyle(),
              decoration: _inputDecoration(hint: 'Masukkan surel'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Surel wajib diisi';
                }
                if (value.trim().length > 255) {
                  return 'Surel maksimal 255 karakter';
                }
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value.trim())) {
                  return 'Format surel tidak valid';
                }
                return null;
              },
            ),

            const SizedBox(height: 14),
            _buildLabel('NISN'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nisnController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: _fieldTextStyle(),
              decoration: _inputDecoration(hint: 'Masukkan 10 digit NISN')
                  .copyWith(counterText: ''),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'NISN wajib diisi';
                }
                if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                  return 'NISN harus terdiri dari 10 digit angka';
                }
                return null;
              },
            ),

            const SizedBox(height: 14),
            _buildLabel('Kata Sandi'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              style: _fieldTextStyle(),
              onChanged: (_) {
                // Cek ulang konfirmasi saja (bukan seluruh form).
                if (_confirmPasswordController.text.isNotEmpty) {
                  _confirmKey.currentState?.validate();
                }
              },
              decoration: _inputDecoration(hint: 'Masukkan kata sandi')
                  .copyWith(
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kata sandi wajib diisi';
                }
                if (value.length < 8) return 'Kata sandi minimal 8 karakter';
                if (value.length > 72) return 'Kata sandi maksimal 72 karakter';
                return null;
              },
            ),

            if (showStrength) ...[
              const SizedBox(height: 8),
              _buildPasswordStrength(),
            ],
            if (showRules) ...[
              const SizedBox(height: 6),
              _buildPasswordRequirement('Minimal 8 karakter.', _hasMinLength),
              _buildPasswordRequirement(
                'Mengandung huruf besar dan huruf kecil.',
                _hasUppercase && _hasLowercase,
              ),
              _buildPasswordRequirement(
                'Mengandung minimal 1 angka.',
                _hasNumber,
              ),
            ],

            const SizedBox(height: 14),
            _buildLabel('Konfirmasi Kata Sandi'),
            const SizedBox(height: 8),
            TextFormField(
              key: _confirmKey,
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (_canSubmit) _register();
              },
              style: _fieldTextStyle(),
              decoration: _inputDecoration(hint: 'Ulangi kata sandi').copyWith(
                helperText: 'Ulangi kata sandi untuk memastikan kesamaan.',
                helperStyle: TextStyle(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
                suffixIcon: IconButton(
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Konfirmasi kata sandi wajib diisi';
                }
                if (value != _passwordController.text) {
                  return 'Konfirmasi kata sandi tidak cocok';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _canSubmit ? _register : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.textWhite,
                  // Nonaktif = abu-abu, tetapi saat loading tetap gelap.
                  disabledBackgroundColor: _isLoading
                      ? AppColors.brandPrimary
                      : AppColors.brandTertiary,
                  disabledForegroundColor: AppColors.textWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('Mendaftarkan...'),
                        ],
                      )
                    : Text(
                        _isSuccess ? 'Registrasi Berhasil' : 'Daftar Sekarang',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(child: Divider(color: AppColors.borderPrimary)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'atau daftar dengan',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                const Expanded(child: Divider(color: AppColors.borderPrimary)),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                onPressed: _isLoading
                    ? null
                    : () => setState(() {
                          _isSuccess = false;
                          _errorMessage = 'Google Sign-In belum dihubungkan.';
                        }),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  padding: EdgeInsets.zero,
                  side: const BorderSide(color: AppColors.borderPrimary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_google.svg',
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'Daftar dengan Google',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Sudah punya akun? ',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        InkWell(
          onTap: _isLoading
              ? null
              : () => Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (_) => false),
          child: Text(
            'Masuk',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  TextStyle _fieldTextStyle() {
    return TextStyle(fontSize: 13, color: AppColors.textPrimary);
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: color),
      );
    }

    return InputDecoration(
      isDense: false,
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: AppColors.textTertiary),
      errorStyle: TextStyle(fontSize: 11, color: AppColors.statusError),
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      filled: true,
      // Kolom berlatar abu-abu muda seperti di desain.
      fillColor: AppColors.backgroundPrimary,
      border: border(AppColors.borderPrimary),
      enabledBorder: border(AppColors.borderPrimary),
      focusedBorder: border(AppColors.borderStrong),
      errorBorder: border(AppColors.statusError),
      focusedErrorBorder: border(AppColors.statusError),
    );
  }

  Widget _buildPasswordStrength() {
    final color = _passwordStrengthColor;
    final activeCount = _passwordScore < 1 ? 1 : _passwordScore;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kekuatan kata sandi',
              style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
            ),
            Text(
              _passwordStrength,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: List.generate(3, (index) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index == 2 ? 0 : 5),
                height: 3,
                decoration: BoxDecoration(
                  color: index < activeCount ? color : AppColors.borderPrimary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    final color = isMet ? AppColors.statusSuccess : AppColors.textTertiary;

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isMet ? Icons.check_circle_outline : Icons.circle_outlined,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 11, color: color)),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.statusBackgroundSuccess,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline,
              color: AppColors.statusSuccess, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registrasi berhasil',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.statusSuccess,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Akun siswa siap digunakan. Mengarahkan ke halaman masuk...',
                  style:
                      TextStyle(fontSize: 11, color: AppColors.statusSuccess),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.statusBackgroundError,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: AppColors.statusError, size: 19),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.statusError,
              ),
            ),
          ),
        ],
      ),
    );
  }
}