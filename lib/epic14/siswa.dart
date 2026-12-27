import 'package:flutter/material.dart';

import 'kit.dart';

/// Epic 14 · Dashboard Siswa (A1–A6).
enum SiswaS {
  normal('A1 · Default'),
  libur('A2 · Hari libur'),
  tanpaKelas('A3 · Belum bergabung kelas'),
  izinKosong('A4 · Status izin kosong'),
  rangka('A5 · Skeleton loading'),
  galat('A6 · Error jadwal');

  const SiswaS(this.label);
  final String label;
}

class SiswaBeranda extends StatefulWidget {
  const SiswaBeranda({super.key});

  @override
  State<SiswaBeranda> createState() => _SiswaState();
}

class _SiswaState extends State<SiswaBeranda> {
  SiswaS _s = SiswaS.normal;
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
      _s = SiswaS.normal;
    });
    _tunggu();
  }

  Widget _jadwal() {
    switch (_s) {
      case SiswaS.galat:
        return GalatBaris(_ulang);
      case SiswaS.tanpaKelas:
        return const Pesan('Anda belum tergabung di kelas manapun');
      case SiswaS.libur:
        return const Pesan('Tidak ada jadwal pada hari ini');
      default:
        return Column(
          children: [
            for (final j in jadwalSiswa) BarisJadwal(j.$1, j.$2, j.$3, j.$4),
            const Align(alignment: Alignment.centerLeft, child: LinkLengkap()),
          ],
        );
    }
  }

  Widget _izin() {
    switch (_s) {
      case SiswaS.tanpaKelas:
        return const Pesan('Anda belum tergabung di kelas manapun');
      case SiswaS.izinKosong:
        return const Pesan('Belum ada pengajuan izin/sakit hari ini');
      default:
        return Column(
          children: [for (final i in izinSekelas) BarisOrang(i.$1, i.$2, i.$3)],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final libur = _s == SiswaS.libur;
    final rangka = _muat || _s == SiswaS.rangka;
    return DashBase(
      badge: 'Siswa',
      nama: 'Halo, Ahmad',
      tanggal: tanggal(libur),
      onLong: () => tampilSkenario(context, [
        Grup('Skenario Beranda Siswa', [
          for (final s in SiswaS.values)
            Opsi(
              s.label,
              () => _s == s,
              () => setState(() {
                _s = s;
                _muat = false;
              }),
            ),
        ]),
      ]),
      isi: rangka
          ? const [Rangka(4), Rangka(2), RangkaGrid()]
          : [
              if (libur) const BannerLibur('Hari Libur: Hari Natal'),
              Kartu(
                ikon: Icons.calendar_today_outlined,
                judul: 'Jadwal Hari Ini',
                child: _jadwal(),
              ),
              Kartu(
                ikon: Icons.description_outlined,
                judul: 'Status Izin/Sakit Sekelas',
                child: _izin(),
              ),
              const GridAksi([
                Aksi(
                  Icons.description_outlined,
                  'Ajukan Izin/Sakit',
                  sub: 'Batas pukul 09.00',
                ),
                Aksi(Icons.history, 'Riwayat Absensi Saya'),
                Aksi(Icons.groups_2_outlined, 'Kelas Saya'),
              ]),
            ],
    );
  }
}
