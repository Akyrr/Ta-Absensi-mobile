import 'package:flutter/material.dart';

import '../epic6/generate.dart';
import '../epic6/service.dart';
import '../legacy/core/theme.dart';
import 'kit.dart';

/// Epic 14 · Dashboard Siswa Inti (B1–B4).
enum IntiS {
  normal('B1 · Kartu Generate QR'),
  tanpaKartu('B2 · Tanpa kartu QR'),
  libur('B3 · Hari libur'),
  galatQr('B4 · Error kartu QR');

  const IntiS(this.label);
  final String label;
}

class IntiBeranda extends StatefulWidget {
  const IntiBeranda({super.key});

  @override
  State<IntiBeranda> createState() => _IntiState();
}

class _IntiState extends State<IntiBeranda> {
  IntiS _s = IntiS.normal;

  void _bukaQr() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const GenerateQrPage()));

  Widget _kartuQr() {
    final galat = _s == IntiS.galatQr;
    return Kartu(
      ikon: Icons.qr_code_2,
      judul: 'Generate QR Konfirmasi Kehadiran Guru',
      sub: galat ? null : 'Jam ini perlu konfirmasi kehadiran guru',
      warna: galat ? Warna.putih : Warna.slate,
      ikonBg: galat ? AppColors.blush : null,
      ikonFg: galat ? AppColors.ink : null,
      child: galat
          ? GalatBaris(() => setState(() => _s = IntiS.normal))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '08.00–09.30 · Matematika Wajib · Bu Rina',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 14),
                Tombol('Generate QR', _bukaQr, ikon: Icons.qr_code_2),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final libur = _s == IntiS.libur;
    final adaQr = _s == IntiS.normal || _s == IntiS.galatQr;
    final s6 = AttendanceService.instance;
    return DashBase(
      badge: 'Siswa Inti',
      nama: 'Halo, Bunga',
      tanggal: tanggal(libur),
      onLong: () => tampilSkenario(context, [
        Grup('Skenario Beranda Siswa Inti', [
          for (final s in IntiS.values)
            Opsi(s.label, () => _s == s, () => setState(() => _s = s)),
        ]),
        Grup('Skenario Generate QR (Epic 6)', [
          for (final d in DemoScenario.values)
            Opsi(d.label, () => s6.scenario == d, () => s6.scenario = d),
        ]),
      ]),
      isi: [
        if (libur) const BannerLibur('Hari Libur: Hari Natal'),
        if (adaQr) _kartuQr(),
        Kartu(
          ikon: Icons.calendar_today_outlined,
          judul: 'Jadwal Hari Ini',
          child: libur
              ? const Pesan('Tidak ada jadwal pada hari ini')
              : Column(
                  children: [
                    for (final j in jadwalSiswa)
                      BarisJadwal(j.$1, j.$2, j.$3, j.$4),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: LinkLengkap(),
                    ),
                  ],
                ),
        ),
        Kartu(
          ikon: Icons.description_outlined,
          judul: 'Status Izin/Sakit Sekelas',
          child: Column(
            children: [
              for (final i in izinSekelas) BarisOrang(i.$1, i.$2, i.$3),
            ],
          ),
        ),
        const GridAksi([
          Aksi(
            Icons.description_outlined,
            'Ajukan Izin/Sakit',
            sub: 'Batas pukul 09.00',
          ),
          Aksi(Icons.history, 'Riwayat Absensi Saya'),
          Aksi(Icons.groups_2_outlined, 'Kelas Saya'),
          Aksi(Icons.upload_outlined, 'Unggah Surat Pulang/ Dispensasi'),
        ]),
      ],
    );
  }
}
