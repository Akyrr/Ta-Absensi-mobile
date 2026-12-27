import 'package:flutter/material.dart';

import '../legacy/core/theme.dart';
import '../legacy/widgets/app_widgets.dart';
import '../legacy/widgets/home.dart';

// Warna tambahan khusus dashboard (perkiraan dari Figma).
const slate = Color(0xFF5B7391);
const slateSoft = Color(0xFFEAF0F5);
const ungu = Color(0xFF6F5A87);
const unguSoft = Color(0xFFEFE9F4);
const kuningSoft = Color(0xFFFCF6E4);
const kuningGaris = Color(0xFFEBD9A0);
const _rangka = Color(0xFFEFE9E7);

String tanggal(bool libur) =>
    libur ? 'Jumat, 25 Desember 2026' : 'Senin, 30 November 2026';

// ---------------------------------------------------------------- Kerangka

/// Header + isi + navbar untuk semua Beranda (Epic 14).
class DashBase extends StatelessWidget {
  const DashBase({
    super.key,
    required this.badge,
    this.badge2,
    required this.nama,
    required this.tanggal,
    required this.isi,
    this.onLong,
  });

  final String badge;
  final String? badge2;
  final String nama;
  final String tanggal;
  final List<Widget> isi;
  final VoidCallback? onLong;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      badge: badge,
      badge2: badge2,
      title: nama,
      subtitle: tanggal,
      contentHeight: 126,
      overlap: 18,
      onTitleLongPress: onLong,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: isi),
      bottom: AppNav(
        index: 0,
        kelas: 'Siswa Kelas',
        onChanged: (i) {
          if (i != 0) snackBelum(context);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Kartu

enum Warna { putih, outline, kuning, slate }

class IkonTile extends StatelessWidget {
  const IkonTile(this.ikon, this.bg, this.fg, {super.key, this.ukuran = 38});
  final IconData ikon;
  final Color bg;
  final Color fg;
  final double ukuran;

  @override
  Widget build(BuildContext context) => Container(
    width: ukuran,
    height: ukuran,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(ikon, size: ukuran * 0.52, color: fg),
  );
}

class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.ikon,
    required this.judul,
    required this.child,
    this.warna = Warna.putih,
    this.ikonBg,
    this.ikonFg,
    this.sub,
  });

  final IconData ikon;
  final String judul;

  /// Teks pendukung tepat di bawah judul (sejajar dengan judul, bukan ikon).
  final String? sub;
  final Widget child;
  final Warna warna;
  final Color? ikonBg;
  final Color? ikonFg;

  @override
  Widget build(BuildContext context) {
    final bg = switch (warna) {
      Warna.kuning => kuningSoft,
      Warna.slate => slateSoft,
      _ => Colors.white,
    };
    final garis = switch (warna) {
      Warna.kuning => kuningGaris,
      Warna.slate => slate,
      Warna.outline => AppColors.ink,
      _ => null,
    };
    final ib =
        ikonBg ??
        switch (warna) {
          Warna.kuning => const Color(0xFFF5E4B6),
          Warna.slate => slate,
          _ => AppColors.blush,
        };
    final iF =
        ikonFg ??
        switch (warna) {
          Warna.kuning => const Color(0xFF9A7420),
          Warna.slate => Colors.white,
          _ => AppColors.ink,
        };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: garis == null ? null : Border.all(color: garis, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: sub == null
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              IkonTile(ikon, ib, iF),
              const SizedBox(width: 12),
              Expanded(
                child: sub == null
                    ? Text(
                        judul,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 34),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                judul,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sub!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class Pesan extends StatelessWidget {
  const Pesan(this.teks, {super.key});
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: SizedBox(
      width: double.infinity,
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, color: AppColors.muted),
      ),
    ),
  );
}

class Tag extends StatelessWidget {
  const Tag(this.label, this.bg, this.fg, {super.key});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg),
    ),
  );
}

Tag tagStatus(String s) {
  switch (s) {
    case 'Kegiatan':
      return const Tag('Kegiatan', unguSoft, ungu);
    case 'Pelajaran':
      return const Tag('Pelajaran', Color(0xFFF3EDEC), Color(0xFF4A4244));
    case 'Hadir':
      return const Tag('Hadir', AppColors.greenSoft, AppColors.green);
    case 'Belum Konfirmasi':
      return const Tag(
        'Belum Konfirmasi',
        Color(0xFFF9EDC9),
        Color(0xFF8A6A1F),
      );
    case 'Guru Pengganti':
      return const Tag('Guru Pengganti', Color(0xFFE6ECF4), Color(0xFF4A6A94));
    case 'Tidak Hadir':
      return const Tag('Tidak Hadir', AppColors.redSoft, AppColors.red);
    case 'Sakit':
      return const Tag('Sakit', unguSoft, ungu);
    default: // Izin
      return Tag(s, const Color(0xFFE3EBF3), const Color(0xFF4A6A94));
  }
}

// ---------------------------------------------------------------- Baris

class BarisJadwal extends StatelessWidget {
  const BarisJadwal(this.jam, this.judul, this.sub, this.status, {super.key});
  final String jam;
  final String judul;
  final String sub;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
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
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          tagStatus(status),
        ],
      ),
    );
  }
}

class BarisOrang extends StatelessWidget {
  const BarisOrang(this.nama, this.sub, this.status, {super.key});
  final String nama;
  final String sub;
  final String status;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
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
              const SizedBox(height: 2),
              Text(
                sub,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
        tagStatus(status),
      ],
    ),
  );
}

class LinkLengkap extends StatelessWidget {
  const LinkLengkap({super.key});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => snackBelum(context),
    child: const Padding(
      padding: EdgeInsets.fromLTRB(0, 10, 0, 2),
      child: Row(
        children: [
          Text(
            'Lihat Jadwal Lengkap',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          SizedBox(width: 6),
          Icon(Icons.arrow_forward, size: 15),
        ],
      ),
    ),
  );
}

class BannerLibur extends StatelessWidget {
  const BannerLibur(this.teks, {super.key});
  final String teks;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 18),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: const Color(0xFFE8EEF3),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: 17,
          color: Color(0xFF3F4A56),
        ),
        const SizedBox(width: 10),
        Text(
          teks,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF3F4A56),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------- Tombol

class Tombol extends StatelessWidget {
  const Tombol(
    this.label,
    this.onTap, {
    super.key,
    this.ikon,
    this.warna = slate,
    this.tinggi = 48,
    this.outline = false,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? ikon;
  final Color warna;
  final double tinggi;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    final teks = Text(
      label,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    );
    return SizedBox(
      width: double.infinity,
      height: tinggi,
      child: outline
          ? OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.ink, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: teks,
            )
          : ElevatedButton.icon(
              onPressed: onTap,
              icon: ikon == null
                  ? const SizedBox.shrink()
                  : Icon(ikon, size: 19),
              label: teks,
              style: ElevatedButton.styleFrom(
                backgroundColor: warna,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
    );
  }
}

/// Tombol kecil gelap di dalam baris ("Tinjau", "Isi Jurnal").
class TombolKecil extends StatelessWidget {
  const TombolKecil(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 36,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

// ---------------------------------------------------------------- Status

/// Error terisolasi: satu kartu gagal, kartu lain tetap normal.
class GalatBaris extends StatelessWidget {
  const GalatBaris(this.onUlang, {super.key});
  final VoidCallback onUlang;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.warning_amber_rounded, size: 20, color: AppColors.red),
      const SizedBox(width: 10),
      const Expanded(
        child: Text(
          'Gagal memuat',
          style: TextStyle(fontSize: 13.5, color: AppColors.muted),
        ),
      ),
      SizedBox(
        height: 38,
        child: OutlinedButton(
          onPressed: onUlang,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.ink,
            side: const BorderSide(color: AppColors.ink, width: 1.2),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: const Text(
            'Coba Lagi',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    ],
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.w, this.h);
  final double w;
  final double h;

  @override
  Widget build(BuildContext context) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: _rangka,
      borderRadius: BorderRadius.circular(h),
    ),
  );
}

class Rangka extends StatelessWidget {
  const Rangka(this.baris, {super.key});
  final int baris;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 18),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _rangka,
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            const SizedBox(width: 12),
            const _Bar(156, 14),
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < baris; i++)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                _Bar(44, 11),
                SizedBox(width: 14),
                // Dua garis per baris: panjang penuh + pendek (sesuai Figma).
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bar(double.infinity, 11),
                      SizedBox(height: 6),
                      FractionallySizedBox(
                        widthFactor: 0.62,
                        child: _Bar(double.infinity, 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class RangkaGrid extends StatelessWidget {
  const RangkaGrid({super.key});

  @override
  Widget build(BuildContext context) {
    Widget kotak() => Expanded(
      child: Container(
        height: 76,
        decoration: BoxDecoration(
          color: _rangka,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
    return Row(children: [kotak(), const SizedBox(width: 14), kotak()]);
  }
}

// ---------------------------------------------------------------- Aksi

class Aksi {
  const Aksi(this.ikon, this.label, {this.sub, this.onTap});
  final IconData ikon;
  final String label;
  final String? sub;
  final VoidCallback? onTap;
}

/// Grid 2 kolom; tiap baris tingginya sama agar rapi dan sejajar.
class GridAksi extends StatelessWidget {
  const GridAksi(this.aksi, {super.key});
  final List<Aksi> aksi;

  @override
  Widget build(BuildContext context) {
    final baris = <Widget>[];
    for (var i = 0; i < aksi.length; i += 2) {
      baris.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Tile(aksi[i])),
                const SizedBox(width: 14),
                Expanded(
                  child: i + 1 < aksi.length
                      ? _Tile(aksi[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Column(children: baris);
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.a);
  final Aksi a;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: a.onTap ?? () => snackBelum(context),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              IkonTile(a.ikon, AppColors.blush, AppColors.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    if (a.sub != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        a.sub!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.muted,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Demo

class Opsi {
  const Opsi(this.label, this.aktif, this.pilih);
  final String label;
  final bool Function() aktif;
  final VoidCallback pilih;
}

class Grup {
  const Grup(this.judul, this.opsi);
  final String judul;
  final List<Opsi> opsi;
}

/// Khusus demo: dibuka dengan tekan lama pada judul "Halo, ...".
void tampilSkenario(BuildContext context, List<Grup> grup) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final g in grup) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 2),
                child: Text(
                  g.judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final o in g.opsi)
                ListTile(
                  dense: true,
                  title: Text(o.label),
                  trailing: o.aktif()
                      ? const Icon(Icons.check, color: AppColors.green)
                      : null,
                  onTap: () {
                    o.pilih();
                    Navigator.of(ctx).pop();
                  },
                ),
            ],
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- Data contoh

const jadwalSiswa = [
  ('07.00', 'Upacara Bendera', 'Kegiatan sekolah', 'Kegiatan'),
  ('08.00', 'Matematika Wajib', 'Bu Rina', 'Pelajaran'),
  ('09.30', 'Bahasa Indonesia', 'Pak Joko', 'Pelajaran'),
];

const izinSekelas = [
  ('Bunga Citra L.', 'Sakit · Disetujui', 'Sakit'),
  ('Cahyo Nugroho', 'Izin · Menunggu', 'Izin'),
];
