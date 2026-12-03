import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../core/constants/role.dart';
import '../models/master_class_model.dart';

/// Kontrak Repository F3.3 — Data Kelas (Lihat-Saja untuk 4 Role Mobile).
abstract class ClassDataRepository {
  /// Mengambil data kelas sesuai role pengguna yang login:
  /// - Siswa & Siswa Inti: Mengembalikan 1 item kelas + daftar nama teman sekelas (31 siswa) tanpa NISN.
  /// - Wali Kelas: Mengembalikan 1 item kelas yang menjadi tanggung jawabnya.
  /// - Guru Mata Pelajaran: Mengembalikan daftar kelas yang diajar pada tahun ajaran aktif.
  Future<List<MasterClassInfo>> getMyClasses({
    required UserRole role,
  });

  /// Mengambil detail ringkas kelas untuk Guru Mata Pelajaran (`GET /classes/{id}`).
  /// Sesuai aturan privasi PRD EPIC 3 v1.1 dan Desain Epic 3:
  /// Detail Kelas Guru TIDAK menyertakan daftar siswa.
  Future<MasterClassInfo> getClassDetailForTeacher({
    required UserRole role,
    required String classId,
  });
}

/// [MOCK DATA] Implementasi Repository F3.3 mengikuti persis gambar referensi Desain Epic 3:
/// - Siswa / Siswa Inti: Kelas XI IPA 2, Kelas XI, Wali Kelas Ratna Wulandari, S.Pd.,
///   Tahun ajaran 2026/2027, 31 teman sekelas (Aditya Pratama, Alya Nuraini, Bagas Setiawan, dst.).
/// - Guru Mata Pelajaran: 6 kelas yang diajar (X IPA 1, X IPA 3, XI IPA 2, XI IPS 1, XII IPA 1, XII IPA 2).
class MockClassDataRepository implements ClassDataRepository {
  bool simulateUnassignedClass;
  bool simulateNetworkError;

  MockClassDataRepository({
    this.simulateUnassignedClass = false,
    this.simulateNetworkError = false,
  });

  static const List<String> _xiIpa2Classmates31 = [
    'Aditya Pratama',
    'Alya Nuraini',
    'Bagas Setiawan',
    'Citra Maharani',
    'Dimas Ardiansyah',
    'Eka Putri Lestari',
    'Fajar Nugroho',
    'Gita Permata Sari',
    'Hafiz Ramadhan',
    'Indah Kusuma Wardani',
    'Joko Susilo',
    'Kartika Sari Dewi',
    'Luthfi Hakim',
    'Maya Anggraini',
    'Naufal Rizky',
    'Olivia Rahmawati',
    'Putra Mahendra',
    'Qori Amalia',
    'Rafi Ahmad Fauzi',
    'Salsabila Putri',
    'Taufik Hidayat',
    'Ulfah Khairunnisa',
    'Vino Bastian',
    'Wulan Guritno',
    'Xavier Alexander',
    'Yuni Shara',
    'Zaki Mubarak',
    'Anisa Rahma',
    'Bima Sakti',
    'Cinta Laura',
    'Daffa Wardhana',
  ];

  static const List<MasterClassInfo> _teacherClasses = [
    MasterClassInfo(
      id: 'cls-x-ipa-1',
      name: 'X IPA 1',
      gradeLabel: 'Kelas X',
      shortGradeLabel: 'Tingkat X',
      homeroomTeacherName: 'Siti Rahmawati, S.Pd.',
      academicYearName: '2026/2027',
    ),
    MasterClassInfo(
      id: 'cls-x-ipa-3',
      name: 'X IPA 3',
      gradeLabel: 'Kelas X',
      shortGradeLabel: 'Tingkat X',
      homeroomTeacherName: 'Budi Hartono, S.Si.',
      academicYearName: '2026/2027',
    ),
    MasterClassInfo(
      id: 'cls-xi-ipa-2',
      name: 'XI IPA 2',
      gradeLabel: 'Kelas XI',
      shortGradeLabel: 'Tingkat XI',
      homeroomTeacherName: 'Ratna Wulandari, S.Pd.',
      academicYearName: '2026/2027',
    ),
    MasterClassInfo(
      id: 'cls-xi-ips-1',
      name: 'XI IPS 1',
      gradeLabel: 'Kelas XI',
      shortGradeLabel: 'Tingkat XI',
      homeroomTeacherName: 'Agus Salim, M.Pd.',
      academicYearName: '2026/2027',
    ),
    MasterClassInfo(
      id: 'cls-xii-ipa-1',
      name: 'XII IPA 1',
      gradeLabel: 'Kelas XII',
      shortGradeLabel: 'Tingkat XII',
      homeroomTeacherName: 'Dewi Anggraini, S.Pd.',
      academicYearName: '2026/2027',
    ),
    MasterClassInfo(
      id: 'cls-xii-ipa-2',
      name: 'XII IPA 2',
      gradeLabel: 'Kelas XII',
      shortGradeLabel: 'Tingkat XII',
      homeroomTeacherName: 'Hendra Wijaya, M.Si.',
      academicYearName: '2026/2027',
    ),
  ];

  @override
  Future<List<MasterClassInfo>> getMyClasses({
    required UserRole role,
  }) async {
    if (!RoleAccessHelper.canViewMyClass(role)) {
      throw Exception('FORBIDDEN: Role tidak memiliki akses ke Data Kelas.');
    }

    if (simulateNetworkError) {
      throw Exception('NETWORK_ERROR: Gagal memuat data. Coba lagi.');
    }

    if (simulateUnassignedClass) {
      return const [];
    }

    switch (role) {
      case UserRole.siswa:
      case UserRole.siswaInti:
        return const [
          MasterClassInfo(
            id: 'cls-xi-ipa-2',
            name: 'XI IPA 2',
            gradeLabel: 'Kelas XI',
            shortGradeLabel: 'Tingkat XI',
            homeroomTeacherName: 'Ratna Wulandari, S.Pd.',
            academicYearName: '2026/2027',
            classmatesCount: 31,
            classmateNames: _xiIpa2Classmates31,
          ),
        ];
      case UserRole.waliKelas:
        return const [
          MasterClassInfo(
            id: 'cls-xi-ipa-2',
            name: 'XI IPA 2',
            gradeLabel: 'Kelas XI',
            shortGradeLabel: 'Tingkat XI',
            homeroomTeacherName: 'Ratna Wulandari, S.Pd.',
            academicYearName: '2026/2027',
            classmatesCount: 32,
          ),
        ];
      case UserRole.guruMataPelajaran:
        return List<MasterClassInfo>.from(_teacherClasses);
      case UserRole.kurikulum:
        throw Exception('FORBIDDEN: Role tidak memiliki akses ke Data Kelas Mobile.');
    }
  }

  @override
  Future<MasterClassInfo> getClassDetailForTeacher({
    required UserRole role,
    required String classId,
  }) async {
    if (role != UserRole.guruMataPelajaran) {
      throw Exception('FORBIDDEN: Detail kelas guru hanya untuk Guru Mata Pelajaran.');
    }

    if (simulateNetworkError) {
      throw Exception('NETWORK_ERROR: Gagal memuat data. Coba lagi.');
    }

    final found = _teacherClasses.firstWhere(
      (c) => c.id == classId,
      orElse: () => _teacherClasses[2], // Default XI IPA 2
    );

    // Pastikan daftar siswa kosong untuk menjaga privasi pada Detail Kelas Guru
    return MasterClassInfo(
      id: found.id,
      name: found.name,
      gradeLabel: found.gradeLabel,
      shortGradeLabel: found.shortGradeLabel,
      homeroomTeacherName: found.homeroomTeacherName,
      academicYearName: found.academicYearName,
      classmatesCount: 0,
      classmateNames: const [],
    );
  }
}

/// [API SKELETON] Implementasi HTTP Repository F3.3 (`GET /classes` & `GET /classes/{id}`).
class ApiClassDataRepository implements ClassDataRepository {
  final http.Client _client;
  final FlutterSecureStorage _storage;

  ApiClassDataRepository({
    http.Client? client,
    FlutterSecureStorage? storage,
  })  : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<List<MasterClassInfo>> getMyClasses({
    required UserRole role,
  }) async {
    if (!RoleAccessHelper.canViewMyClass(role)) {
      throw Exception('FORBIDDEN: Role tidak memiliki akses ke Data Kelas.');
    }

    final token = await _storage.read(key: 'access_token');
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/classes');
    final response = await _client
        .get(uri, headers: ApiConfig.authHeaders(token ?? ''))
        .timeout(ApiConfig.timeout);

    if (response.statusCode == 403) {
      throw Exception('FORBIDDEN: Akses ditolak.');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data. Coba lagi.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final raw = body['data'];
    if (raw is List) {
      return raw
          .map((e) => MasterClassInfo.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (raw is Map<String, dynamic>) {
      return [MasterClassInfo.fromJson(raw)];
    }
    return const [];
  }

  @override
  Future<MasterClassInfo> getClassDetailForTeacher({
    required UserRole role,
    required String classId,
  }) async {
    final token = await _storage.read(key: 'access_token');
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/classes/$classId');
    final response = await _client
        .get(uri, headers: ApiConfig.authHeaders(token ?? ''))
        .timeout(ApiConfig.timeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data. Coba lagi.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>? ?? body;
    final parsed = MasterClassInfo.fromJson(data);
    return MasterClassInfo(
      id: parsed.id,
      name: parsed.name,
      gradeLabel: parsed.gradeLabel,
      shortGradeLabel: parsed.shortGradeLabel,
      homeroomTeacherName: parsed.homeroomTeacherName,
      academicYearName: parsed.academicYearName,
      classmatesCount: 0,
      classmateNames: const [],
    );
  }
}
