import 'package:flutter/material.dart';

import '../legacy/core/theme.dart';
import '../epic6/generate.dart';
import '../epic6/service.dart';
import '../legacy/widgets/home.dart';
import 'kit.dart';

/// Epic 14 · Dashboard Wali Kelas (C1–C8).
enum WaliS {
  lengkap('C1 · Default (lengkap)'),
  selesai('C3 · Kegiatan 36/36 selesai + tanpa tinjauan'),
  tanpaKegiatan('C4 · Tanpa kegiatan hari ini'),
  libur('C5 · Hari libur'),
  bukanWali('C6 · Belum ditugaskan wali kelas'),
  rangka('C7 · Skeleton loading'),
  galat('C8 · Error Perlu Ditinjau');

  const WaliS(this.label);
  final String label;
}

class WaliBeranda extends StatefulWidget {
  const WaliBeranda({super.key});

  @override
  State<WaliBeranda> createState() => _WaliState();
}

class _WaliState extends State<WaliBeranda> {
  WaliS _s = WaliS.lengkap;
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
      _s = WaliS.lengkap;
    });
    _tunggu();
  }

  bool get _adaTinjau => _s == WaliS.lengkap || _s == WaliS.tanpaKegiatan;

  Widget _tinjau() {
    if (_s == WaliS.galat) {
      return Kartu(
        ikon: Icons.description_outlined,
        judul: 'Perlu Ditinjau',
        child: GalatBaris(_ulang),
      );
    }
    if (!_adaTinjau) {
      return const Kartu(
        ikon: Icons.description_outlined,
        judul: 'Perlu Ditinjau',
        child: Pesan('Tidak ada pengajuan yang perlu ditinjau'),
      );
    }
    Widget baris(String nama, String status) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                tagStatus(status),
              ],
            ),
          ),
          TombolKecil('Tinjau', () => snackBelum(context)),
        ],
      ),
    );
    return Kartu(
      ikon: Icons.description_outlined,
      judul: 'Perlu Ditinjau (2)',
      warna: Warna.kuning,
      child: Column(
        children: [
          baris('Bunga Citra L.', 'Sakit'),
          baris('Cahyo Nugroho', 'Izin'),
        ],
      ),
    );
  }

  Widget _subKegiatan(String nama, String jam, Tag tag, Widget tombol) =>
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line, width: 1.2),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.flag_outlined, size: 18, color: ungu),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        jam,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                tag,
              ],
            ),
            const SizedBox(height: 12),
            tombol,
          ],
        ),
      );

  Widget? _kegiatan() {
    const terisi0 = Tag('0/36 terisi', unguSoft, ungu);
    Widget absen(String l) =>
        Tombol(l, () => snackBelum(context), warna: ungu, tinggi: 42);
    switch (_s) {
      case WaliS.tanpaKegiatan:
        return null;
      case WaliS.selesai:
        return Kartu(
          ikon: Icons.flag_outlined,
          judul: 'Kegiatan Sekolah',
          child: _subKegiatan(
            'Upacara Bendera',
            '07.00–08.30',
            const Tag('36/36 selesai ✓', AppColors.greenSoft, AppColors.green),
            Tombol(
              'Lihat / Ubah',
              () => snackBelum(context),
              tinggi: 42,
              outline: true,
            ),
          ),
        );
      case WaliS.libur:
        return Kartu(
          ikon: Icons.flag_outlined,
          judul: 'Kegiatan Sekolah',
          child: _subKegiatan(
            'Doa Bersama Natal',
            '09.00–10.00',
            terisi0,
            absen('Absen Sekarang'),
          ),
        );
      default:
        return Kartu(
          ikon: Icons.flag_outlined,
          judul: 'Kegiatan Sekolah',
          child: Column(
            children: [
              _subKegiatan(
                'Upacara Bendera',
                '07.00–08.30',
                terisi0,
                absen('Absen Sekarang'),
              ),
              _subKegiatan(
                'Rapat OSIS',
                '13.00–14.00',
                const Tag('20/36 terisi', unguSoft, ungu),
                absen('Lanjutkan Absen'),
              ),
            ],
          ),
        );
    }
  }

  Widget _jadwal() => Kartu(
    ikon: Icons.calendar_today_outlined,
    judul: 'Jadwal Kelas Hari Ini',
    child: _s == WaliS.libur
        ? const Pesan('Tidak ada jadwal pada hari ini')
        : const Column(
            children: [
              BarisJadwal('08.00', 'Matematika Wajib', 'Bu Rina', 'Pelajaran'),
              BarisJadwal('09.30', 'Bahasa Indonesia', 'Pak Joko', 'Pelajaran'),
              BarisJadwal(
                '11.00',
                'Pemrograman Dasar',
                'Pak Budi',
                'Pelajaran',
              ),
              Align(alignment: Alignment.centerLeft, child: LinkLengkap()),
            ],
          ),
  );

  void _qr() => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => const GenerateQrPage(wali: true)));

  @override
  Widget build(BuildContext context) {
    final libur = _s == WaliS.libur;
    final bukan = _s == WaliS.bukanWali;
    final s6 = AttendanceService.instance;
    final keg = (_muat || _s == WaliS.rangka || bukan) ? null : _kegiatan();
    return DashBase(
      badge: 'Wali Kelas',
      badge2: bukan ? null : 'XI RPL 1',
      nama: 'Halo, Bu Rina',
      tanggal: tanggal(libur),
      onLong: () => tampilSkenario(context, [
        Grup('Skenario Beranda Wali Kelas', [
          for (final s in WaliS.values)
            Opsi(
              s.label,
              () => _s == s,
              () => setState(() {
                _s = s;
                _muat = false;
              }),
            ),
        ]),
        Grup('Skenario Generate QR (Epic 6)', [
          for (final d in DemoScenario.values)
            Opsi(d.label, () => s6.scenario == d, () => s6.scenario = d),
        ]),
      ]),
      isi: (_muat || _s == WaliS.rangka)
          ? const [Rangka(2), Rangka(2), Rangka(3)]
          : bukan
          ? const [
              Kartu(
                ikon: Icons.people_alt_outlined,
                judul: 'Wali Kelas',
                child: Pesan('Anda belum ditugaskan sebagai wali kelas'),
              ),
            ]
          : [
              if (libur) const BannerLibur('Hari Libur: Hari Natal'),
              _tinjau(),
              if (keg != null) keg,
              _jadwal(),
              GridAksi([
                const Aksi(Icons.checklist_rounded, 'Absensi Kelas'),
                Aksi(
                  Icons.qr_code_2,
                  'Generate QR Alternatif',
                  sub: 'Kamera QR: utamakan Mobile',
                  onTap: _qr,
                ),
                const Aksi(Icons.history, 'Riwayat Kegiatan Kelas'),
                const Aksi(Icons.person_add_alt_1_outlined, 'Kelola Kelas'),
                const Aksi(Icons.bar_chart_rounded, 'Rekap Kelas Saya'),
              ]),
            ],
    );
  }
}
