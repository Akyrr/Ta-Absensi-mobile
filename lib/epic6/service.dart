import 'dart:math';

/// Data jadwal yang sedang berlangsung.
class Jadwal {
  const Jadwal({
    required this.mapel,
    required this.guru,
    required this.jam,
    required this.kelas,
  });

  final String mapel;
  final String guru;
  final String jam;
  final String kelas;

  static const contoh = Jadwal(
    mapel: 'Matematika Wajib',
    guru: 'Budi Hartono, S.Si.',
    jam: '07:00 – 08:30',
    kelas: 'XI IPA 2',
  );
}

/// Sesi QR yang dibuat server.
class QrSession {
  const QrSession({
    required this.kode,
    required this.data,
    required this.detik,
  });

  final String kode; // kode cadangan
  final String data; // isi QR
  final int detik; // masa berlaku
}

enum KehadiranStatus { hadir, pengganti, tidakHadir }

enum AttendanceError {
  hariLibur,
  kegiatanSekolah,
  tidakAdaJam,
  rateLimit,
  jaringan,
  dilarang,
}

class AttendanceException implements Exception {
  const AttendanceException(this.error, [this.info]);

  final AttendanceError error;

  /// Keterangan tambahan untuk header (mis. nama hari libur).
  final String? info;
}

/// Skenario untuk mencoba semua tampilan tanpa backend.
enum DemoScenario {
  hadir('QR aktif → guru hadir'),
  pengganti('QR aktif → guru pengganti'),
  tidakHadir('QR aktif → guru tidak hadir'),
  kedaluwarsa('QR aktif → kedaluwarsa (bawaan)'),
  hariLibur('Hari libur'),
  kegiatanSekolah('Kegiatan sekolah'),
  tidakAdaJam('Tidak ada jam pelajaran'),
  rateLimit('Rate limit'),
  gagalJaringan('Gagal jaringan'),
  bukanPerwalian('Wali: bukan kelas perwalian (403)');

  const DemoScenario(this.label);
  final String label;
}

/// Service mock. Ganti isi method di bawah dengan panggilan API sebenarnya.
class AttendanceService {
  AttendanceService._();
  static final instance = AttendanceService._();

  // Bawaan: tidak ada konfirmasi guru, jadi hitung mundur berjalan penuh 30 detik.
  DemoScenario scenario = DemoScenario.kedaluwarsa;

  Future<QrSession> generateQr() async {
    // TODO: panggil API pembuatan QR.
    await Future.delayed(const Duration(milliseconds: 1200));

    switch (scenario) {
      case DemoScenario.hariLibur:
        throw const AttendanceException(
          AttendanceError.hariLibur,
          'Senin, 17 Agustus 2026 · Hari Kemerdekaan RI',
        );
      case DemoScenario.kegiatanSekolah:
        throw const AttendanceException(
          AttendanceError.kegiatanSekolah,
          'Classmeeting · 07:30 – 14:00',
        );
      case DemoScenario.tidakAdaJam:
        throw const AttendanceException(AttendanceError.tidakAdaJam);
      case DemoScenario.rateLimit:
        throw const AttendanceException(AttendanceError.rateLimit);
      case DemoScenario.gagalJaringan:
        throw const AttendanceException(AttendanceError.jaringan);
      case DemoScenario.bukanPerwalian:
        throw const AttendanceException(AttendanceError.dilarang);
      default:
        break;
    }

    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    final kode = List.generate(
      8,
      (_) => chars[rnd.nextInt(chars.length)],
    ).join();
    return QrSession(
      kode: kode,
      data: 'ABSENSI|$kode|${DateTime.now().millisecondsSinceEpoch}',
      detik: 30,
    );
  }

  /// Menunggu guru memindai QR / mengetik kode.
  /// Mengembalikan null jika tidak ada konfirmasi (QR kedaluwarsa).
  Future<KehadiranStatus?> menungguKonfirmasi(QrSession sesi) async {
    // TODO: ganti dengan polling / websocket.
    await Future.delayed(const Duration(seconds: 10));
    switch (scenario) {
      case DemoScenario.hadir:
        return KehadiranStatus.hadir;
      case DemoScenario.pengganti:
        return KehadiranStatus.pengganti;
      case DemoScenario.tidakHadir:
        return KehadiranStatus.tidakHadir;
      default:
        return null;
    }
  }
}
