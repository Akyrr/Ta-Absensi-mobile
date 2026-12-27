import 'package:flutter/material.dart';

import '../legacy/core/theme.dart';
import '../epic6/riwayat.dart';
import '../epic6/scan.dart';
import '../legacy/widgets/home.dart';
import 'kit.dart';

/// Epic 14 · Dashboard Guru Mata Pelajaran (D1–D7).
enum GuruS {
  normal('D1 · Default'),
  jurnalSelesai('D3 · Semua jurnal terisi'),
  libur('D4 · Hari libur'),
  tanpaJadwal('D5 · Belum ada jadwal'),
  rangka('D6 · Skeleton loading'),
  galat('D7 · Error Jurnal');

  const GuruS(this.label);
  final String label;
}

// D3/D7: hanya 3 baris (sesuai Figma), bukan 3 baris pertama dari daftar penuh.
const _jadwalRingkas = [
  ('07.00', 'Matematika Wajib', 'XI RPL 1', 'Hadir'),
  ('08.30', 'Matematika Wajib', 'XI RPL 2', 'Belum Konfirmasi'),
  ('11.00', 'Fisika', 'XI TKJ 2', 'Guru Pengganti'),
];

const _jadwalPenuh = [
  ('07.00', 'Matematika Wajib', 'XI RPL 1', 'Hadir'),
  ('08.30', 'Matematika Wajib', 'XI RPL 2', 'Belum Konfirmasi'),
  ('10.00', 'Kimia', 'XI RPL 2', 'Guru Pengganti'),
  ('11.00', 'Fisika', 'XI TKJ 2 · menggantikan Bu Sari', 'Guru Pengganti'),
  ('13.00', 'Biologi', 'XI TKJ 1', 'Tidak Hadir'),
  ('14.30', 'Rapat OSIS', 'XI RPL 1', 'Kegiatan'),
];

class GuruBeranda extends StatefulWidget {
  const GuruBeranda({super.key});

  @override
  State<GuruBeranda> createState() => _GuruState();
}

class _GuruState extends State<GuruBeranda> {
  GuruS _s = GuruS.normal;
  bool _muat = true;

  @override
  void initState() {
    super.initState();
    _tunggu();
  }

  void _tunggu() => Future.delayed(const Duration(milliseconds: 700), () {
    if (mounted) setState(() => _muat = false);
  });

  void _ulang() {
    setState(() {
      _muat = true;
      _s = GuruS.normal;
    });
    _tunggu();
  }

  void _buka(Widget p) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => p));

  Widget _scanCepat() => Kartu(
    ikon: Icons.qr_code_scanner,
    judul: 'Scan QR Cepat',
    sub: 'Guru Pengganti: pindai QR kelas di luar jadwal Anda',
    warna: Warna.outline,
    ikonBg: slate,
    ikonFg: Colors.white,
    child: Tombol(
      'Scan QR Sekarang',
      () => _buka(const ScanPage()),
      ikon: Icons.qr_code_scanner,
    ),
  );

  Widget _jurnal() {
    if (_s == GuruS.galat) {
      return Kartu(
        ikon: Icons.menu_book_outlined,
        judul: 'Jurnal Belum Diisi',
        ikonBg: AppColors.greenSoft,
        ikonFg: AppColors.green,
        child: GalatBaris(_ulang),
      );
    }
    if (_s != GuruS.normal) {
      return const Kartu(
        ikon: Icons.menu_book_outlined,
        judul: 'Jurnal Belum Diisi',
        ikonBg: AppColors.greenSoft,
        ikonFg: AppColors.green,
        child: Pesan('Semua jurnal hari ini sudah terisi ✓'),
      );
    }
    Widget baris(String jam, String judul, {bool pengganti = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            child: Text(
              jam,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                if (pengganti) ...[
                  const SizedBox(height: 5),
                  tagStatus('Guru Pengganti'),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          TombolKecil('Isi Jurnal', () => snackBelum(context)),
        ],
      ),
    );
    return Kartu(
      ikon: Icons.menu_book_outlined,
      judul: 'Jurnal Belum Diisi (2)',
      warna: Warna.kuning,
      child: Column(
        children: [
          baris('08.00', 'Matematika Wajib · XI RPL 1'),
          baris('11.00', 'Fisika · XI TKJ 2', pengganti: true),
        ],
      ),
    );
  }

  Widget _jadwal() {
    Widget isi;
    if (_s == GuruS.libur) {
      isi = const Pesan('Tidak ada jadwal mengajar pada hari ini');
    } else if (_s == GuruS.tanpaJadwal) {
      isi = const Pesan('Belum ada jadwal mengajar untuk Anda');
    } else {
      final data = _s == GuruS.normal ? _jadwalPenuh : _jadwalRingkas;
      isi = Column(
        children: [for (final j in data) BarisJadwal(j.$1, j.$2, j.$3, j.$4)],
      );
    }
    return Kartu(
      ikon: Icons.calendar_today_outlined,
      judul: 'Jadwal Mengajar Hari Ini',
      child: isi,
    );
  }

  @override
  Widget build(BuildContext context) {
    final libur = _s == GuruS.libur;
    final rangka = _muat || _s == GuruS.rangka;
    return DashBase(
      badge: 'Guru Mata Pelajaran',
      nama: 'Halo, Pak Budi',
      tanggal: tanggal(libur),
      onLong: () => tampilSkenario(context, [
        Grup('Skenario Beranda Guru', [
          for (final s in GuruS.values)
            Opsi(
              s.label,
              () => _s == s,
              () => setState(() {
                _s = s;
                _muat = false;
              }),
            ),
        ]),
        Grup('Skenario Scan (Epic 6)', [
          for (final d in ScanSkenario.values)
            Opsi(d.label, () => skenarioScan == d, () => skenarioScan = d),
        ]),
        Grup('Skenario Riwayat (Epic 6)', [
          for (final d in RiwayatSkenario.values)
            Opsi(
              d.label,
              () => skenarioRiwayat == d,
              () => skenarioRiwayat = d,
            ),
        ]),
      ]),
      isi: rangka
          ? [_scanCepat(), const Rangka(2), const Rangka(3)]
          : [
              if (libur) const BannerLibur('Hari Libur: Hari Natal'),
              _scanCepat(),
              _jurnal(),
              _jadwal(),
              GridAksi([
                const Aksi(Icons.bar_chart_rounded, 'Rekap Saya'),
                Aksi(
                  Icons.history,
                  'Riwayat Kehadiran Saya',
                  onTap: () => _buka(const RiwayatPage()),
                ),
              ]),
            ],
    );
  }
}
