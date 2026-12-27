import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../legacy/core/theme.dart';
import 'service.dart';
import '../legacy/widgets/app_widgets.dart';

const _badge = 'Guru Mata Pelajaran';
const _hijau = Color(0xFF3A6B55);
const _merahMuda = Color(0xFFE5A7A5);
const _bannerBg = Color(0xFFF8EBEA);
const _abu = Color(0xFFEFEAEA);

/// Skenario demo (tekan lama judul di Beranda Guru).
enum ScanSkenario {
  hadir('Scan berhasil → Hadir'),
  pengganti('Scan berhasil → Guru pengganti'),
  kedaluwarsa('QR/kode kedaluwarsa'),
  tidakValid('QR tidak dikenali'),
  sudahTercatat('Sudah tercatat guru lain'),
  rateLimit('Terlalu banyak percobaan'),
  izinKamera('Izin kamera (dialog → ditolak)'),
  ditutup('Waktu scan sudah berakhir');

  const ScanSkenario(this.label);
  final String label;
}

ScanSkenario skenarioScan = ScanSkenario.hadir;

class _Galat implements Exception {
  const _Galat(this.pesan, this.ikon, {this.limit = false});
  final String pesan;
  final IconData ikon;
  final bool limit;
}

/// Mock. Ganti dengan POST /teacher-attendance/confirm.
/// [kode] null = hasil pindai kamera. Kode cadangan yang valid: K7M2X9QA.
Future<KehadiranStatus> _konfirmasi({String? kode}) async {
  await Future.delayed(const Duration(milliseconds: 900));
  switch (skenarioScan) {
    case ScanSkenario.kedaluwarsa:
      throw const _Galat(
        'QR/kode sudah tidak berlaku. Minta digenerate ulang.',
        Icons.access_time,
      );
    case ScanSkenario.tidakValid:
      throw const _Galat(
        'Kode tidak dikenali. Periksa kembali.',
        Icons.warning_amber_rounded,
      );
    case ScanSkenario.sudahTercatat:
      throw const _Galat(
        'Kehadiran untuk jadwal ini sudah tercatat atas nama Siti Rahmawati, S.Pd.',
        Icons.warning_amber_rounded,
      );
    case ScanSkenario.rateLimit:
      throw const _Galat(
        'Terlalu banyak percobaan, coba lagi sebentar lagi',
        Icons.warning_amber_rounded,
        limit: true,
      );
    default:
      break;
  }
  if (kode != null && kode != 'K7M2X9QA') {
    throw const _Galat(
      'Kode tidak dikenali. Periksa kembali.',
      Icons.warning_amber_rounded,
    );
  }
  return skenarioScan == ScanSkenario.pengganti
      ? KehadiranStatus.pengganti
      : KehadiranStatus.hadir;
}

/// Toast merah di atas layar (juga di atas modal).
void _toastMerah(BuildContext context, String pesan) {
  final e = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.of(ctx).padding.top + 10,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: ErrorToast(message: pesan),
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(e);
  Timer(const Duration(seconds: 4), e.remove);
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _ditolak = false;
  bool _busy = false;
  bool _kunci = false;
  bool _modal = false;
  _Galat? _galat;
  String? _toast;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (skenarioScan == ScanSkenario.izinKamera) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final ok = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const _IzinDialog(),
        );
        if (mounted && ok == false) setState(() => _ditolak = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _kunciSementara(int detik) {
    _kunci = true;
    _timer?.cancel();
    _timer = Timer(Duration(seconds: detik), () {
      if (mounted) {
        setState(() {
          _kunci = false;
          _toast = null;
        });
      }
    });
  }

  /// Demo: ketuk area kamera = pindai QR.
  Future<void> _pindai() async {
    if (_busy || _kunci) return;
    setState(() {
      _busy = true;
      _galat = null;
    });
    try {
      final s = await _konfirmasi();
      if (mounted) _sukses(s);
    } on _Galat catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (e.limit) {
          _toast = e.pesan;
          _kunciSementara(6);
        } else {
          _galat = e;
          if (e.pesan.contains('sudah tercatat')) _kunciSementara(5);
        }
      });
    }
  }

  Future<void> _bukaKode() async {
    setState(() => _modal = true);
    final s = await showModalBottomSheet<KehadiranStatus>(
      context: context,
      barrierColor: Colors.black.withAlpha(90),
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _KodeSheet(),
    );
    if (!mounted) return;
    setState(() => _modal = false);
    if (s != null) _sukses(s);
  }

  void _sukses(KehadiranStatus s) {
    HapticFeedback.mediumImpact();
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => Tercatat(status: s)));
  }

  @override
  Widget build(BuildContext context) {
    // "Scan - jendela scan di tutup"
    if (skenarioScan == ScanSkenario.ditutup) {
      return PageFrame(
        badge: _badge,
        title: 'Scan QR',
        subtitle: 'Matematika Wajib · 07:00 – 08:30',
        headerTop: 20,
        contentHeight: 150,
        onBack: () => Navigator.of(context).maybePop(),
        centerBody: true,
        body: StateMessage(
          orb: const StatusOrb(icon: Icons.access_time, tone: OrbTone.danger),
          title: 'Waktu scan sudah berakhir',
          message:
              'Jam pelajaran ini sudah selesai sehingga kehadiran '
              'tidak dapat dikonfirmasi lagi. Hubungi Waka Kurikulum '
              'untuk pencatatan manual.',
          action: OutlineButton(
            label: 'Kembali',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
      );
    }
    return PageFrame(
      badge: _badge,
      title: 'Scan Kehadiran',
      subtitle: '',
      headerTop: 24,
      contentHeight: 127,
      overlap: 0,
      onBack: () => Navigator.of(context).maybePop(),
      toast: _toast,
      body: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: _ditolak ? _izinDitolak() : _kamera(),
      ),
    );
  }

  // B7
  Widget _izinDitolak() {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 232 / 290,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1B1822),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(45),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera_outlined,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Izin kamera diperlukan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Aktifkan izin kamera untuk scan QR, atau gunakan kode cadangan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withAlpha(200),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () {
                    // TODO: buka pengaturan aplikasi (permission_handler).
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 1.2),
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Buka Pengaturan',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 17),
        PrimaryButton(
          label: 'Input Kode Cadangan',
          icon: Icons.keyboard_outlined,
          onPressed: _bukaKode,
        ),
      ],
    );
  }

  // B1, B4, B5, B6
  Widget _kamera() {
    final err = _galat != null;
    return Column(
      children: [
        if (err) ...[
          _Banner(_galat!.pesan, _galat!.ikon),
          const SizedBox(height: 18),
        ],
        Opacity(
          opacity: 1,
          child: GestureDetector(
            onTap: _pindai,
            child: AspectRatio(
              aspectRatio: 232 / 290,
              child: _KameraKartu(error: err, busy: _busy, jeda: _modal),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Arahkan kamera ke QR dari HP siswa',
          style: TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        const SizedBox(height: 17),
        Material(
          color: _kunci ? _abu : Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _kunci ? null : _bukaKode,
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.keyboard_outlined, size: 18, color: AppColors.ink),
                  SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Input Kode Cadangan?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KameraKartu extends StatelessWidget {
  const _KameraKartu({
    required this.error,
    required this.busy,
    this.jeda = false,
  });
  final bool error;
  final bool busy;
  final bool jeda;

  @override
  Widget build(BuildContext context) {
    final warna = error ? _merahMuda : Colors.white;
    final garis = error ? _merahMuda : const Color(0xFF4FC38A);
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B1822),
        borderRadius: BorderRadius.circular(22),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final s = c.maxWidth * 0.6;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (!jeda)
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(50),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bolt,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                ),
              Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(10),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              if (jeda)
                Container(
                  width: s,
                  height: s,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withAlpha(38)),
                  ),
                )
              else
                SizedBox(
                  width: s,
                  height: s,
                  child: CustomPaint(painter: _Bidik(warna)),
                ),
              if (!jeda) Container(width: s * 0.8, height: 1.5, color: garis),
              if (busy)
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Bidik extends CustomPainter {
  const _Bidik(this.warna);
  final Color warna;

  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    const l = 38.0, r = 16.0;
    final w = s.width, h = s.height;
    c.drawPath(
      Path()
        ..moveTo(0, l)
        ..lineTo(0, r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..lineTo(l, 0),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(w - l, 0)
        ..lineTo(w - r, 0)
        ..quadraticBezierTo(w, 0, w, r)
        ..lineTo(w, l),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(0, h - l)
        ..lineTo(0, h - r)
        ..quadraticBezierTo(0, h, r, h)
        ..lineTo(l, h),
      p,
    );
    c.drawPath(
      Path()
        ..moveTo(w - l, h)
        ..lineTo(w - r, h)
        ..quadraticBezierTo(w, h, w, h - r)
        ..lineTo(w, h - l),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _Bidik old) => old.warna != warna;
}

class _Banner extends StatelessWidget {
  const _Banner(this.pesan, this.ikon);
  final String pesan;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _bannerBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(ikon, size: 17, color: AppColors.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              pesan,
              style: const TextStyle(
                color: AppColors.red,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Input kode

class _Format extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue a, TextEditingValue b) {
    final raw = b.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final cut = raw.length > 8 ? raw.substring(0, 8) : raw;
    final t = cut.length > 4
        ? '${cut.substring(0, 4)} ${cut.substring(4)}'
        : cut;
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}

class _KodeSheet extends StatefulWidget {
  const _KodeSheet();

  @override
  State<_KodeSheet> createState() => _KodeSheetState();
}

class _KodeSheetState extends State<_KodeSheet> {
  final _c = TextEditingController();
  bool _busy = false;
  bool _lock = false;
  _Galat? _galat;
  Timer? _timer;

  @override
  void dispose() {
    _c.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String get _kode => _c.text.replaceAll(' ', '');
  bool get _siap => _kode.length == 8 && !_busy && !_lock;

  Future<void> _kirim() async {
    if (!_siap) return;
    setState(() {
      _busy = true;
      _galat = null;
    });
    try {
      final s = await _konfirmasi(kode: _kode);
      if (mounted) Navigator.of(context).pop(s);
    } on _Galat catch (e) {
      if (!mounted) return;
      if (e.limit) _toastMerah(context, e.pesan);
      setState(() {
        _busy = false;
        if (e.limit) {
          _lock = true;
          _timer = Timer(const Duration(seconds: 6), () {
            if (mounted) setState(() => _lock = false);
          });
        } else {
          _galat = e;
        }
      });
    }
  }

  Future<void> _batal() async {
    if (_kode.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final tutup = await showDialog<bool>(
      context: context,
      builder: (_) => const _TutupDialog(),
    );
    if (mounted && tutup == true) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final err = _galat != null;
    final mati = _busy || _lock;
    final warna = err
        ? AppColors.red
        : (_kode.isNotEmpty && !_lock ? AppColors.ink : AppColors.line);
    OutlineInputBorder garis() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(
        color: warna,
        width: err || _kode.isNotEmpty ? 1.5 : 1,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Input Kode Cadangan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Masukkan kode yang tertera di bawah QR pada HP siswa.',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 18),
                if (err) ...[
                  _Banner(_galat!.pesan, _galat!.ikon),
                  const SizedBox(height: 18),
                ],
                TextField(
                  controller: _c,
                  autofocus: true,
                  enabled: !mati,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [_Format()],
                  onChanged: (_) => setState(() => _galat = null),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'XXXX XXXX',
                    hintStyle: const TextStyle(
                      color: Color(0xFFB9B1AF),
                      fontWeight: FontWeight.w500,
                    ),
                    filled: true,
                    fillColor: mati ? const Color(0xFFF1ECEB) : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    border: garis(),
                    enabledBorder: garis(),
                    disabledBorder: garis(),
                    focusedBorder: garis(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlineButton(
                        label: 'Batal',
                        onPressed: _busy ? null : _batal,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: (_siap || _busy)
                          ? PrimaryButton(
                              label: _busy ? 'Memproses...' : 'Konfirmasi',
                              loading: _busy,
                              onPressed: _siap ? _kirim : null,
                            )
                          : Container(
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _abu,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Text(
                                'Konfirmasi',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// D2 - Tutup input kode tanpa kirim.
class _TutupDialog extends StatelessWidget {
  const _TutupDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: AppColors.sand,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 26,
                  color: AppColors.sandIcon,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Tutup tanpa mengirim kode?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Kode yang sudah Anda ketik belum dikirim dan kehadiran belum tercatat.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Lanjut Mengisi',
                onPressed: () => Navigator.of(context).pop(false),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// D1 - Dialog izin kamera (meniru dialog sistem).
class _IzinDialog extends StatelessWidget {
  const _IzinDialog();

  Widget _aksi(BuildContext context, String t, bool ok, {bool bold = false}) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(ok),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Text(
          t,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.ink,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.bg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_camera_outlined,
                      size: 24,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '“E-Absensi” ingin\nmengakses kamera',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kamera dipakai untuk memindai QR kehadiran guru di kelas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, height: 1.35),
                  ),
                ],
              ),
            ),
            _aksi(context, 'Saat Aplikasi Digunakan', true, bold: true),
            _aksi(context, 'Hanya Kali Ini', true),
            _aksi(context, 'Jangan Izinkan', false),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ Hasil

/// B2 / B3 - layar hijau, lalu otomatis ke form absensi siswa (Epic 5).
class Tercatat extends StatefulWidget {
  const Tercatat({super.key, required this.status});
  final KehadiranStatus status;

  @override
  State<Tercatat> createState() => _TercatatState();
}

class _TercatatState extends State<Tercatat> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const _FormAbsensi()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final peng = widget.status == KehadiranStatus.pengganti;
    return Scaffold(
      backgroundColor: _hijau,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 86,
                            height: 86,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 34,
                              color: _hijau,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Kehadiran tercatat',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (peng)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 26),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(35),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'Anda tercatat sebagai guru pengganti di kelas ini',
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        )
                      else
                        Text(
                          'Matematika Wajib · XI IPA 2',
                          style: TextStyle(
                            color: Colors.white.withAlpha(220),
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 72),
              child: Column(
                children: [
                  Text(
                    'Membuka form absensi siswa...',
                    style: TextStyle(
                      color: Colors.white.withAlpha(220),
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1800),
                    builder: (context, v, _) => ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: v,
                        minHeight: 4,
                        color: Colors.white,
                        backgroundColor: Colors.white.withAlpha(60),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder: form ceklis absensi siswa dikerjakan di Epic 5.
class _FormAbsensi extends StatelessWidget {
  const _FormAbsensi();

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      badge: _badge,
      title: 'Absensi Siswa',
      subtitle: 'XI IPA 2 · Matematika Wajib',
      centerBody: true,
      body: StateMessage(
        orb: const StatusOrb(icon: Icons.checklist_rounded),
        title: 'Form ceklis absensi siswa',
        message: 'Halaman Epic 5 (F5.1).',
        action: OutlineButton(
          label: 'Kembali ke Beranda',
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
      ),
    );
  }
}
