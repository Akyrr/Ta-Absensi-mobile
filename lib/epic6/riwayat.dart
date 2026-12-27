import 'dart:async';

import 'package:flutter/material.dart';

import '../legacy/core/theme.dart';
import 'service.dart';
import '../legacy/widgets/app_widgets.dart';
import '../legacy/widgets/home.dart';

const _hijau = Color(0xFF3A6B55);
const _abu = Color(0xFFEFEAEA);
const _catatan = Color(0xFF4A6A94);

/// Skenario demo (tekan lama judul di Beranda Guru).
enum RiwayatSkenario {
  normal('Riwayat default'),
  catatan('Dengan catatan pengganti'),
  kosong('Belum ada data'),
  gagal('Gagal memuat');

  const RiwayatSkenario(this.label);
  final String label;
}

RiwayatSkenario skenarioRiwayat = RiwayatSkenario.normal;

class _Item {
  const _Item(
    this.tgl,
    this.hari,
    this.mapel,
    this.info,
    this.status, [
    this.catatan,
  ]);
  final String tgl, hari, mapel, info;
  final KehadiranStatus status;
  final String? catatan;
}

// Mock. Ganti dengan GET /teacher-attendance (data milik sendiri).
const _data = [
  _Item(
    '30 Nov',
    'Sen',
    'Matematika Wajib',
    'XI IPA 2 · 07:00–08:30',
    KehadiranStatus.hadir,
  ),
  _Item(
    '28 Nov',
    'Sab',
    'Fisika',
    'X IPA 1 · 09:30–11:00',
    KehadiranStatus.pengganti,
    'menggantikan Siti Rahmawati, S.Pd.',
  ),
  _Item(
    '27 Nov',
    'Jum',
    'Matematika Wajib',
    'XI IPA 2 · 07:00–08:30',
    KehadiranStatus.tidakHadir,
  ),
  _Item(
    '26 Nov',
    'Kam',
    'Matematika Peminatan',
    'XII IPA 1 · 11:15–12:45',
    KehadiranStatus.pengganti,
    'digantikan oleh Dewi Anggraini, S.Pd.',
  ),
  _Item(
    '25 Nov',
    'Rab',
    'Matematika Wajib',
    'XI IPS 1 · 13:15–14:45',
    KehadiranStatus.hadir,
  ),
];

const _bulan = [
  'Agustus 2026',
  'September 2026',
  'Oktober 2026',
  'November 2026',
  'Desember 2026',
];

enum _Fase { loading, data, kosong, gagal }

enum _Jenis { bulan, semester, rentang }

class _Pil {
  const _Pil(this.jenis, [this.dari, this.sampai]);
  final _Jenis jenis;
  final DateTime? dari;
  final DateTime? sampai;
}

String _fmt(DateTime d) {
  const b = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${d.day.toString().padLeft(2, '0')} ${b[d.month - 1]} ${d.year}';
}

/// Toast hijau di atas layar (C6).
void _toastHijau(BuildContext context, String pesan) {
  final e = OverlayEntry(
    builder: (ctx) => Positioned(
      top: topInset(ctx) - 30,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: _hijau,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.check, size: 16, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pesan,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(e);
  Timer(const Duration(seconds: 3), e.remove);
}

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  _Fase _fase = _Fase.loading;
  int _b = 3; // November 2026

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _fase = _Fase.loading);
    await Future.delayed(const Duration(milliseconds: 800)); // TODO: API
    if (!mounted) return;
    setState(() {
      if (skenarioRiwayat == RiwayatSkenario.gagal) {
        _fase = _Fase.gagal;
      } else if (skenarioRiwayat == RiwayatSkenario.kosong || _b != 3) {
        _fase = _Fase.kosong;
      } else {
        _fase = _Fase.data;
      }
    });
  }

  void _geser(int d) {
    final n = _b + d;
    if (n < 0 || n >= _bulan.length) return;
    _b = n;
    _muat();
  }

  void _nav(int i) {
    if (i == 0) {
      Navigator.of(context).maybePop();
    } else {
      snackBelum(context);
    }
  }

  Future<void> _unduh() async {
    final p = await showModalBottomSheet<_Pil>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _UnduhSheet(),
    );
    if (p == null || !mounted) return;
    await Future.delayed(const Duration(milliseconds: 700)); // TODO: API export
    if (!mounted) return;
    final kosong =
        skenarioRiwayat == RiwayatSkenario.kosong ||
        (p.jenis == _Jenis.rentang &&
            (p.sampai!.isBefore(DateTime(2026, 11, 1)) ||
                p.dari!.isAfter(DateTime(2026, 11, 30))));
    if (kosong) {
      showDialog<void>(context: context, builder: (_) => const _KosongDialog());
    } else if (p.jenis == _Jenis.semester) {
      _toastHijau(
        context,
        'Sedang memproses export, Anda akan menerima notifikasi begitu selesai',
      );
    } else {
      _toastHijau(context, 'Rekap berhasil diunduh');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      badge: 'Guru Mata Pelajaran',
      title: 'Riwayat Kehadiran Saya',
      subtitle: 'Lihat-saja · hanya data milikmu',
      headerTop: 25,
      contentHeight: 173,
      overlap: 31,
      body: Column(
        children: [
          WhiteCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    _Panah(Icons.chevron_left, () => _geser(-1)),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            _bulan[_b],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _fase == _Fase.data ? '18 jadwal' : '0 jadwal',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Panah(Icons.chevron_right, () => _geser(1)),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _unduh,
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text(
                      'Unduh Rekap',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.ink, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _isi(),
        ],
      ),
      bottom: AppNav(index: 0, kelas: 'Kelas Saya', onChanged: _nav),
    );
  }

  Widget _isi() {
    switch (_fase) {
      case _Fase.loading: // C9
        return Column(
          children: List.generate(
            5,
            (_) => Container(
              height: 84,
              margin: const EdgeInsets.only(bottom: 16, left: 76),
              decoration: BoxDecoration(
                color: _abu,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        );
      case _Fase.gagal: // C8
        return Padding(
          padding: const EdgeInsets.only(top: 40),
          child: StateMessage(
            orb: const StatusOrb(icon: Icons.wifi_off, tone: OrbTone.danger),
            title: 'Gagal memuat riwayat',
            message: 'Gagal memuat riwayat. Coba lagi.',
            action: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _muat,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        );
      case _Fase.kosong: // C7
        return const Padding(
          padding: EdgeInsets.only(top: 40),
          child: StateMessage(
            orb: StatusOrb(icon: Icons.calendar_today_outlined),
            title: 'Belum ada data kehadiran',
            message: 'Belum ada data kehadiran pada periode ini',
          ),
        );
      case _Fase.data: // C1 / C2
        final catatan = skenarioRiwayat == RiwayatSkenario.catatan;
        return Column(
          children: [for (final i in _data) _Baris(i, catatan: catatan)],
        );
    }
  }
}

class _Panah extends StatelessWidget {
  const _Panah(this.ikon, this.onTap);
  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(
          color: Color(0xFFF1ECEB),
          shape: BoxShape.circle,
        ),
        child: Icon(ikon, size: 20, color: AppColors.ink),
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.item, {required this.catatan});
  final _Item item;
  final bool catatan;

  @override
  Widget build(BuildContext context) {
    final Pill pill;
    switch (item.status) {
      case KehadiranStatus.hadir:
        pill = const Pill(
          label: 'Hadir',
          icon: Icons.check,
          bg: AppColors.greenSoft,
          fg: AppColors.green,
        );
      case KehadiranStatus.pengganti:
        pill = const Pill(
          label: 'Guru Pengganti',
          icon: Icons.swap_horiz,
          bg: Color(0xFFE6EDF6),
          fg: _catatan,
        );
      case KehadiranStatus.tidakHadir:
        pill = const Pill(
          label: 'Tidak Hadir',
          icon: Icons.close,
          bg: AppColors.redSoft,
          fg: AppColors.red,
        );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 76,
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.tgl,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.hari,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 14, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.mapel,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      pill,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.home_outlined,
                        size: 15,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.info,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (catatan && item.catatan != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.catatan!,
                      style: const TextStyle(fontSize: 13, color: _catatan),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ Unduh rekap

class _UnduhSheet extends StatefulWidget {
  const _UnduhSheet();

  @override
  State<_UnduhSheet> createState() => _UnduhSheetState();
}

class _UnduhSheetState extends State<_UnduhSheet> {
  _Jenis _pilih = _Jenis.bulan;
  bool _rentang = false;
  DateTime _dari = DateTime(2026, 11, 1);
  DateTime _sampai = DateTime(2026, 11, 30);

  bool get _valid => !_dari.isAfter(_sampai);

  Future<void> _tanggal(bool dari) async {
    final d = await showDatePicker(
      context: context,
      initialDate: dari ? _dari : _sampai,
      firstDate: DateTime(2025),
      lastDate: DateTime(2027),
    );
    if (d != null) setState(() => dari ? _dari = d : _sampai = d);
  }

  Widget _grab() => Center(
    child: Container(
      width: 36,
      height: 4,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );

  Widget _opsi(String label, _Jenis j) {
    final on = _pilih == j;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _pilih = j),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: on ? AppColors.ink : AppColors.line,
              width: on ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                on ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 17,
                color: on ? AppColors.ink : AppColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kotak(String label, DateTime d, bool dari) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _tanggal(dari),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _valid ? AppColors.line : AppColors.red,
            width: _valid ? 1 : 1.3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 3),
            Text(
              _fmt(d),
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _tombol(bool aktif, VoidCallback onTap) => aktif
      ? PrimaryButton(
          label: 'Unduh',
          icon: Icons.download_rounded,
          onPressed: onTap,
        )
      : Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _abu,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.download_rounded, size: 17, color: AppColors.muted),
              SizedBox(width: 8),
              Text(
                'Unduh',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _grab(),
              if (!_rentang) ...[
                const Text(
                  'Unduh Rekap',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _opsi('Bulan ini', _Jenis.bulan),
                _opsi('Semester ini', _Jenis.semester),
                _opsi('Pilih rentang', _Jenis.rentang),
                const SizedBox(height: 4),
                _tombol(true, () {
                  if (_pilih == _Jenis.rentang) {
                    setState(() => _rentang = true);
                  } else {
                    Navigator.of(context).pop(_Pil(_pilih));
                  }
                }),
              ] else ...[
                const Text(
                  'Pilih Rentang',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _kotak('Dari', _dari, true),
                    const SizedBox(width: 10),
                    _kotak('Sampai', _sampai, false),
                  ],
                ),
                if (!_valid)
                  const Padding(
                    padding: EdgeInsets.only(top: 8, left: 2),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 13,
                          color: AppColors.red,
                        ),
                        SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'Rentang tanggal tidak valid',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                _tombol(
                  _valid,
                  () =>
                      Navigator.of(context)
                          .pop(_Pil(_Jenis.rentang, _dari, _sampai)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// C5 - Tidak ada data diekspor.
class _KosongDialog extends StatelessWidget {
  const _KosongDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: AppColors.sand,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.description_outlined,
                  size: 26,
                  color: AppColors.sandIcon,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Tidak ada data',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tidak ada data pada rentang ini untuk diekspor',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Mengerti',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
