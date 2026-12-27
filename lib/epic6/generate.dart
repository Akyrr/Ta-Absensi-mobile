import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../legacy/core/theme.dart';
import 'service.dart';
import '../legacy/widgets/app_widgets.dart';

enum _Fase {
  awal, // A1 (+ A10 rate limit sebagai toast)
  loading, // A2
  aktif, // A3
  kedaluwarsa, // A6
  tercatat, // A8 (hadir / pengganti / tidak hadir)
  tidakAdaJam, // A9
  hariLibur, // A13
  kegiatan, // A14
  gagalJaringan, // A11
  dilarang, // A12
}

class GenerateQrPage extends StatefulWidget {
  const GenerateQrPage({super.key, this.wali = false});

  /// true = dibuka dari dashboard Wali Kelas.
  final bool wali;

  @override
  State<GenerateQrPage> createState() => _GenerateQrPageState();
}

class _GenerateQrPageState extends State<GenerateQrPage> {
  String get _badge => widget.wali ? 'Wali Kelas' : 'Siswa Inti';
  static const _judul = 'Konfirmasi Kehadiran Guru';
  static const _tanggal = 'XI IPA 2 · Senin, 30 November 2026';

  final _service = AttendanceService.instance;
  final _jadwal = Jadwal.contoh;

  _Fase _fase = _Fase.awal;
  KehadiranStatus _status = KehadiranStatus.hadir;
  QrSession? _qr;
  String? _info;
  String? _toast;
  int _sisaMs = 0; // sisa waktu QR dalam milidetik
  int _token = 0; // membatalkan proses lama saat QR dibuat ulang
  String? _pesanAwal; // pesan di kartu awal (mis. QR kedaluwarsa)
  bool _dialogTerbuka = false;

  // Stopwatch dipakai agar hitung mundur akurat: waktu dihitung dari jam
  // sungguhan, bukan dari jumlah "tick" timer yang bisa tertunda.
  final Stopwatch _jam = Stopwatch();
  Timer? _timer;
  Timer? _toastTimer;

  @override
  void dispose() {
    _timer?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }

  // ------------------------------------------------------------------ aksi

  Future<void> _generate() async {
    _timer?.cancel();
    final token = ++_token;
    setState(() {
      _fase = _Fase.loading;
      _toast = null;
      _pesanAwal = null;
    });

    try {
      final sesi = await _service.generateQr();
      if (!mounted || token != _token) return;
      _mulaiAktif(sesi, token);
    } on AttendanceException catch (e) {
      if (!mounted || token != _token) return;
      switch (e.error) {
        case AttendanceError.hariLibur:
          setState(() {
            _info = e.info;
            _fase = _Fase.hariLibur;
          });
        case AttendanceError.kegiatanSekolah:
          setState(() {
            _info = e.info;
            _fase = _Fase.kegiatan;
          });
        case AttendanceError.tidakAdaJam:
          setState(() => _fase = _Fase.tidakAdaJam);
        case AttendanceError.jaringan:
          setState(() => _fase = _Fase.gagalJaringan);
        case AttendanceError.dilarang:
          setState(() => _fase = _Fase.dilarang);
        case AttendanceError.rateLimit:
          setState(() => _fase = _Fase.awal);
          _tampilkanToast('Terlalu banyak percobaan, coba lagi sebentar lagi');
      }
    }
  }

  void _mulaiAktif(QrSession sesi, int token) {
    final totalMs = sesi.detik * 1000;
    _jam
      ..reset()
      ..start();

    setState(() {
      _qr = sesi;
      _sisaMs = totalMs;
      _fase = _Fase.aktif;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 200), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final sisa = totalMs - _jam.elapsedMilliseconds;
      if (sisa <= 0) {
        t.cancel();
        _kedaluwarsa();
      } else {
        setState(() => _sisaMs = sisa);
      }
    });

    _service.menungguKonfirmasi(sesi).then((status) {
      if (!mounted || token != _token || _fase != _Fase.aktif) return;
      if (status == null) return;
      _timer?.cancel();
      _jam.stop();
      _tutupDialog();
      HapticFeedback.mediumImpact();
      setState(() {
        _status = status;
        _fase = _Fase.tercatat;
      });
    });
  }

  void _kedaluwarsa() {
    _jam.stop();
    _tutupDialog();
    HapticFeedback.lightImpact();
    setState(() => _fase = _Fase.kedaluwarsa);
  }

  void _tampilkanToast(String pesan) {
    _toastTimer?.cancel();
    setState(() => _toast = pesan);
    _toastTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  Future<void> _konfirmasiBuatBaru() async {
    _dialogTerbuka = true;
    final ya = await showDialog<bool>(
      context: context,
      builder: (_) => const _BuatQrBaruDialog(),
    );
    _dialogTerbuka = false;
    // Hanya buat ulang jika QR masih aktif (bukan sudah tercatat/kedaluwarsa).
    if (mounted && ya == true && _fase == _Fase.aktif) _generate();
  }

  /// Menutup dialog "Buat QR baru?" bila keadaan berubah saat dialog terbuka
  /// (guru sudah scan, atau QR kedaluwarsa).
  void _tutupDialog() {
    if (!_dialogTerbuka) return;
    _dialogTerbuka = false;
    Navigator.of(context).pop(false);
  }

  Future<void> _salinKode(String kode) async {
    await Clipboard.setData(ClipboardData(text: kode));
    if (!mounted) return;
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(
      const SnackBar(
        content: Text('Kode cadangan disalin'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, 80),
      ),
    );
  }

  void _kembali() => Navigator.of(context).maybePop();
  void _keBeranda() => Navigator.of(context).popUntil((r) => r.isFirst);

  // -------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    switch (_fase) {
      // A13 - Hari libur
      case _Fase.hariLibur:
        return PageFrame(
          sidePadding: 16,
          headerTop: 20,
          contentHeight: 150,
          badge: _badge,
          title: 'Generate QR',
          subtitle: _info ?? '',
          onBack: _kembali,
          centerBody: true,
          body: StateMessage(
            orb: const StatusOrb(
              icon: Icons.calendar_today_outlined,
              tone: OrbTone.sand,
            ),
            title: 'Hari ini libur',
            message: 'QR kehadiran guru tidak dapat dibuat pada hari libur.',
            action: OutlineButton(label: 'Kembali', onPressed: _kembali),
          ),
        );

      // A14 - Kegiatan sekolah
      case _Fase.kegiatan:
        return PageFrame(
          sidePadding: 16,
          headerTop: 20,
          contentHeight: 150,
          badge: _badge,
          title: 'Generate QR',
          subtitle: _info ?? '',
          onBack: _kembali,
          centerBody: true,
          body: StateMessage(
            orb: const StatusOrb(icon: Icons.outlined_flag, tone: OrbTone.sand),
            title: 'Sedang ada kegiatan sekolah',
            message:
                'QR kehadiran guru hanya berlaku untuk jam pelajaran, '
                'bukan untuk kegiatan seperti Classmeeting.',
            action: OutlineButton(label: 'Kembali', onPressed: _kembali),
          ),
        );

      // A12 - Kelas bukan perwalian (403)
      case _Fase.dilarang:
        return PageFrame(
          sidePadding: 16,
          headerTop: 20,
          contentHeight: 117,
          badge: _badge,
          title: _judul,
          subtitle: '',
          centerBody: true,
          body: StateMessage(
            orb: const StatusOrb(
              icon: Icons.lock_outline,
              tone: OrbTone.danger,
            ),
            title: 'Bukan Kelas Perwalian Anda',
            message: 'Anda hanya dapat membuat QR untuk kelas perwalian Anda',
            action: PrimaryButton(
              label: 'Kembali ke Beranda',
              onPressed: _keBeranda,
            ),
          ),
        );

      // A9 - Tidak ada jam pelajaran
      case _Fase.tidakAdaJam:
        return PageFrame(
          sidePadding: 16,
          headerTop: 20,
          contentHeight: 150,
          badge: _badge,
          title: _judul,
          subtitle: _tanggal,
          onBack: _kembali,
          centerBody: true,
          body: const StateMessage(
            orb: StatusOrb(icon: Icons.access_time),
            title: 'Tidak ada jam pelajaran',
            message: 'Tidak ada jam pelajaran yang sedang berlangsung',
          ),
          bottom: BottomButtonBar(
            side: 16,
            child: OutlineButton(
              label: 'Kembali ke Beranda',
              onPressed: _keBeranda,
            ),
          ),
        );

      // A11 - Gagal jaringan
      case _Fase.gagalJaringan:
        return PageFrame(
          sidePadding: 16,
          headerTop: 20,
          contentHeight: 150,
          badge: _badge,
          title: _judul,
          subtitle: _tanggal,
          onBack: _kembali,
          centerBody: true,
          body: const StateMessage(
            orb: StatusOrb(icon: Icons.wifi, tone: OrbTone.danger),
            title: 'Gagal membuat QR',
            message: 'Periksa koneksi lalu coba lagi.',
          ),
          bottom: BottomButtonBar(
            side: 16,
            child: PrimaryButton(label: 'Coba Lagi', onPressed: _generate),
          ),
        );

      // A1, A2, A3, A8
      case _Fase.awal:
      case _Fase.loading:
      case _Fase.aktif:
      case _Fase.kedaluwarsa:
      case _Fase.tercatat:
        return PageFrame(
          sidePadding: 16,
          headerTop: 20,
          contentHeight: 172,
          badge: _badge,
          title: _judul,
          subtitle: _tanggal,
          onBack: _kembali,
          toast: _toast,
          body: _bodyUtama(),
          bottom: _bottomUtama(),
        );
    }
  }

  Widget _bodyUtama() {
    switch (_fase) {
      case _Fase.aktif:
        return _qrAktif();
      case _Fase.tercatat:
        return _tercatat();
      case _Fase.kedaluwarsa:
        return _kedaluwarsaKartu();
      case _Fase.loading:
        return _kartuAwal(caption: 'Membuat QR...');
      default:
        return _kartuAwal(
          caption:
              _pesanAwal ??
              (_toast == null
                  ? 'Tekan tombol untuk membuat QR yang berlaku 30 detik'
                  : null),
          peringatan: _pesanAwal != null,
        );
    }
  }

  Widget? _bottomUtama() {
    switch (_fase) {
      case _Fase.awal:
        return BottomButtonBar(
          side: 16,
          child: PrimaryButton(
            label: 'Generate QR',
            icon: Icons.qr_code_2,
            onPressed: _generate,
          ),
        );
      case _Fase.loading:
        return const BottomButtonBar(
          side: 16,
          child: PrimaryButton(
            label: 'Memproses...',
            onPressed: null,
            loading: true,
          ),
        );
      case _Fase.aktif:
        // Asumsi: pintu masuk dialog D3 "Buat QR baru?"
        return BottomButtonBar(
          side: 16,
          child: OutlineButton(
            label: 'Buat QR Baru',
            onPressed: _konfirmasiBuatBaru,
          ),
        );
      case _Fase.kedaluwarsa:
        return BottomButtonBar(
          side: 16,
          child: PrimaryButton(
            label: 'Generate Ulang',
            icon: Icons.qr_code_2,
            onPressed: _generate,
          ),
        );
      case _Fase.tercatat:
        // Tambahan UX: jalan keluar yang jelas setelah kehadiran tercatat.
        return BottomButtonBar(
          side: 16,
          child: OutlineButton(
            label: 'Kembali ke Beranda',
            onPressed: _keBeranda,
          ),
        );
      default:
        return null;
    }
  }

  /// Label "Alternatif Wali Kelas" di dalam kartu (khusus Wali Kelas).
  List<Widget> tag() => widget.wali
      ? const [
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(
              label: 'Alternatif Wali Kelas',
              bg: Color(0xFFE6EAEE),
              fg: Color(0xFF3F4A56),
            ),
          ),
          SizedBox(height: 10),
        ]
      : const [];

  // A1 / A2 / A10
  Widget _kartuAwal({String? caption, bool peringatan = false}) {
    return WhiteCard(
      child: Column(
        children: [
          ...tag(),
          SchedulePanel(jadwal: _jadwal),
          const SizedBox(height: 40),
          const StatusOrb(icon: Icons.qr_code_2, size: 143),
          if (caption != null) ...[
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: peringatan ? AppColors.red : AppColors.muted,
                  fontWeight: peringatan ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // A3
  Widget _qrAktif() {
    final sesi = _qr!;
    return Column(
      children: [
        WhiteCard(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            children: [
              ...tag(),
              QrImageView(
                data: sesi.data,
                size: 224,
                padding: EdgeInsets.zero,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.ink,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1, color: AppColors.line),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Hitung(sisaMs: _sisaMs, totalDetik: sesi.detik),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blush.withAlpha(150),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kode Cadangan',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _salinKode(sesi.kode),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      sesi.kode,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Minta guru scan QR ini atau dikte kode cadangan',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        WhiteCard(child: SchedulePanel(jadwal: _jadwal, bordered: false)),
      ],
    );
  }

  // A6
  Widget _kedaluwarsaKartu() {
    return Column(
      children: [
        WhiteCard(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
          child: Column(
            children: [
              ...tag(),
              Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: 0.25,
                    child: QrImageView(
                      data: _qr?.data ?? 'kedaluwarsa',
                      size: 224,
                      padding: EdgeInsets.zero,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.ink,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: AppColors.sand,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.access_time,
                      size: 22,
                      color: AppColors.sandIcon,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'QR sudah tidak berlaku',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Buat QR baru untuk melanjutkan',
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        WhiteCard(child: SchedulePanel(jadwal: _jadwal, bordered: false)),
      ],
    );
  }

  // A8
  Widget _tercatat() {
    final berhasil = _status != KehadiranStatus.tidakHadir;

    final Pill chip;
    switch (_status) {
      case KehadiranStatus.hadir:
        chip = const Pill(
          label: 'Hadir',
          icon: Icons.check,
          bg: AppColors.greenSoft,
          fg: AppColors.green,
        );
      case KehadiranStatus.pengganti:
        chip = const Pill(
          label: 'Guru Pengganti',
          icon: Icons.swap_horiz,
          bg: Color(0xFFF1ECEB),
          fg: AppColors.ink,
        );
      case KehadiranStatus.tidakHadir:
        chip = const Pill(
          label: 'Tidak Hadir',
          icon: Icons.close,
          bg: AppColors.redSoft,
          fg: AppColors.red,
        );
    }

    return Column(
      children: [
        WhiteCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: Column(
            children: [
              ...tag(),
              StatusOrb(
                icon: berhasil ? Icons.check_rounded : Icons.close_rounded,
                tone: !berhasil
                    ? OrbTone.danger
                    : _status == KehadiranStatus.pengganti
                    ? OrbTone.neutral
                    : OrbTone.success,
              ),
              const SizedBox(height: 14),
              const Text(
                'Kehadiran guru untuk\njadwal ini sudah tercatat',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              chip,
              if (_status == KehadiranStatus.pengganti) ...[
                const SizedBox(height: 8),
                Text(
                  'menggantikan ${_jadwal.guru}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        WhiteCard(child: SchedulePanel(jadwal: _jadwal, bordered: false)),
      ],
    );
  }
}

// ---------------------------------------------------------------- komponen

class _Hitung extends StatelessWidget {
  const _Hitung({required this.sisaMs, required this.totalDetik});
  final int sisaMs;
  final int totalDetik;

  // Dibulatkan ke atas: tampil 30 di awal dan 1 sampai detik terakhir.
  int get _detik => (sisaMs / 1000).ceil();

  // A3 hijau, A4 kuning (<=15 dtk), A5 merah (<=5 dtk).
  Color get _warna => _detik <= 5
      ? AppColors.red
      : _detik <= 15
      ? AppColors.amber
      : AppColors.green;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: CircularProgressIndicator(
              value: sisaMs / (totalDetik * 1000),
              strokeWidth: 4,
              backgroundColor: AppColors.line,
              color: _warna,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_detik',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1,
                    color: _detik <= 5 ? AppColors.red : AppColors.ink,
                  ),
                ),
                const Text(
                  'detik',
                  style: TextStyle(fontSize: 9, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// D3 - Dialog "Buat QR baru?"
class _BuatQrBaruDialog extends StatelessWidget {
  const _BuatQrBaruDialog();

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
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFEAEA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.qr_code_2,
                  size: 24,
                  color: AppColors.inkSoft,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Buat QR baru?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'QR yang sedang tampil tidak akan berlaku lagi. Siswa yang '
                'belum memindai perlu memindai QR yang baru.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Buat QR Baru',
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 10),
              OutlineButton(
                label: 'Batal',
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
