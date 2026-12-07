import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../core/constants/role.dart';
import '../models/master_subject_model.dart';

/// Kontrak Repository F3.4 — Data Mata Pelajaran (Lihat-Saja untuk Guru Mata Pelajaran).
abstract class SubjectDataRepository {
  /// Mengambil daftar mata pelajaran aktif yang diampu oleh Guru Mata Pelajaran.
  /// Hanya dapat diakses oleh `UserRole.guru` (403 FORBIDDEN untuk role lain).
  Future<List<MasterSubjectItem>> getMySubjects({
    required UserRole role,
  });
}

/// [MOCK DATA] Implementasi Repository F3.4 mengikuti persis gambar referensi Desain Epic 3:
/// 5 mata pelajaran yang diampu (MTK-W, MTK-PM, FIS-11, KIM-11, INF-11).
class MockSubjectDataRepository implements SubjectDataRepository {
  bool simulateEmptySubjects;
  bool simulateNetworkError;

  MockSubjectDataRepository({
    this.simulateEmptySubjects = false,
    this.simulateNetworkError = false,
  });

  static const List<MasterSubjectItem> _seedSubjects = [
    MasterSubjectItem(
      id: 'sub-01',
      code: 'MTK-W',
      name: 'Matematika Wajib',
    ),
    MasterSubjectItem(
      id: 'sub-02',
      code: 'MTK-PM',
      name: 'Matematika Peminatan',
    ),
    MasterSubjectItem(
      id: 'sub-03',
      code: 'FIS-11',
      name: 'Fisika',
    ),
    MasterSubjectItem(
      id: 'sub-04',
      code: 'KIM-11',
      name: 'Kimia',
    ),
    MasterSubjectItem(
      id: 'sub-05',
      code: 'INF-11',
      name: 'Informatika',
    ),
  ];

  @override
  Future<List<MasterSubjectItem>> getMySubjects({
    required UserRole role,
  }) async {
    if (!RoleAccessHelper.canViewMySubjects(role)) {
      throw Exception(
        'FORBIDDEN: Hanya Guru Mata Pelajaran yang dapat mengakses Mata Pelajaran Saya.',
      );
    }

    if (simulateNetworkError) {
      throw Exception('NETWORK_ERROR: Gagal memuat data. Coba lagi.');
    }

    if (simulateEmptySubjects) {
      return const [];
    }

    return List<MasterSubjectItem>.from(_seedSubjects);
  }
}

/// [API SKELETON] Implementasi HTTP Repository F3.4 (`GET /subjects`).
class ApiSubjectDataRepository implements SubjectDataRepository {
  final http.Client _client;
  final FlutterSecureStorage _storage;

  ApiSubjectDataRepository({
    http.Client? client,
    FlutterSecureStorage? storage,
  })  : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<List<MasterSubjectItem>> getMySubjects({
    required UserRole role,
  }) async {
    if (!RoleAccessHelper.canViewMySubjects(role)) {
      throw Exception(
        'FORBIDDEN: Hanya Guru Mata Pelajaran yang dapat mengakses Mata Pelajaran Saya.',
      );
    }

    final token = await _storage.read(key: 'access_token');
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/subjects');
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
    final raw = body['data'] as List<dynamic>? ?? [];
    return raw
        .map((e) => MasterSubjectItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
