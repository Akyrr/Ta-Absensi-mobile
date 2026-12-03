import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';

class ComplateNisnPage extends StatefulWidget {
  final String initialName;
  final String email;
  final String? authError;

  const ComplateNisnPage({
    super.key,
    this.initialName = '',
    this.email = '',
    this.authError,
  });

  @override
  State<ComplateNisnPage> createState() => _ComplateNisnPageState();
}

class _ComplateNisnPageState extends State<ComplateNisnPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _nisnController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  String? _nisnServerError;

  static final _nameLettersOnly = RegExp(r'^[\p{L}\s]+$', unicode: true);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.email);
    _errorMessage = widget.authError;
    _nameController.addListener(_refresh);
    _nisnController.addListener(_refresh);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nisnController.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  String? _validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama lengkap wajib diisi';
    if (!_nameLettersOnly.hasMatch(v)) {
      return 'Nama lengkap hanya boleh berisi huruf dan spasi';
    }
    if (v.length < 3) return 'Nama lengkap minimal 3 karakter';
    return null;
  }

  String? _validateNisn(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'NISN wajib di isi untuk melengkapi data';
    if (!RegExp(r'^\d+$').hasMatch(v)) return 'NISN hanya boleh berisi angka';
    if (v.length != 10) return 'NISN harus tepat 10 digit angka';
    return _nisnServerError;
  }

  bool get _isValid =>
      _validateName(_nameController.text) == null &&
      RegExp(r'^\d{10}$').hasMatch(_nisnController.text) &&
      _nisnServerError == null;

  bool get _canSubmit => _isValid && !_isLoading;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _nisnServerError = null;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // TODO: sambungkan ke endpoint "lengkapi NISN" setelah backend siap.
      // Kalau backend balas CONFLICT:
      //   setState(() => _nisnServerError =
      //       'NISN ini sudah terdaftar pada akun lain');
      //   _formKey.currentState!.validate();
      await Future<void>.delayed(const Duration(milliseconds: 800));

      if (!mounted) return;
      setState(() => _isLoading = false);

      // TODO: arahkan ke halaman utama siswa setelah berhasil.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data siswa berhasil dilengkapi.')),
      );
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
            final formWidth = constraints.maxWidth >= 700
                ? 520.0
                : (constraints.maxWidth - 32).clamp(280.0, 520.0).toDouble();

            return SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 36)
                      .clamp(0.0, double.infinity),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: formWidth,
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 18),
                          _buildCard(),
                          const SizedBox(height: 16),
                          _buildSubmitArea(),
                          const Spacer(),
                          const SizedBox(height: 16),
                          Text(
                            'E-Absensi · Presensi & jurnal sekolah',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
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
        const SizedBox(height: 4),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.brandPrimary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.person_outline_rounded,
            color: AppColors.textWhite,
            size: 26,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Lengkapi Data',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Satu langkah lagi! Lengkapi data diri Anda untuk mulai menggunakan E-Absensi.',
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

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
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
              decoration: _inputDecoration(
                hint: 'Masukkan nama lengkap',
                icon: Icons.person_outline_rounded,
              ),
              validator: _validateName,
            ),
            const SizedBox(height: 14),
            _buildLabel('Surel'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _emailController,
              readOnly: true,
              enableInteractiveSelection: false,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              decoration: _inputDecoration(
                hint: 'Surel akun Google',
                icon: Icons.mail_outline_rounded,
              ).copyWith(
                suffixIcon: Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _buildLabel('NISN'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nisnController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              maxLength: 10,
              style: _fieldTextStyle(),
              onChanged: (_) {
                if (_nisnServerError != null) {
                  setState(() => _nisnServerError = null);
                }
              },
              onFieldSubmitted: (_) {
                if (_canSubmit) _submit();
              },
              decoration: _inputDecoration(
                hint: 'Masukkan nomor induk siswa nasional',
                icon: Icons.badge_outlined,
              ).copyWith(counterText: ''),
              validator: _validateNisn,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitArea() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            onPressed: _canSubmit ? _submit : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: AppColors.textWhite,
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
                      Text('Menyimpan...'),
                    ],
                  )
                : const Text(
                    'Selesaikan Pendaftaran',
                    style:
                        TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _isValid
              ? 'Data lengkap. Anda siap menyelesaikan pendaftaran.'
              : 'Lengkapi NISN dengan benar untuk melanjutkan.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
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

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    OutlineInputBorder border(Color color) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(color: color),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: AppColors.textTertiary),
      errorStyle: TextStyle(fontSize: 11, color: AppColors.statusError),
      prefixIcon: Icon(icon, size: 19, color: AppColors.textTertiary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      filled: true,
      fillColor: AppColors.backgroundWhite,
      border: border(AppColors.borderPrimary),
      enabledBorder: border(AppColors.borderPrimary),
      focusedBorder: border(AppColors.borderStrong),
      errorBorder: border(AppColors.statusError),
      focusedErrorBorder: border(AppColors.statusError),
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