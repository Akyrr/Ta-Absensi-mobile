import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../core/constants/role.dart';
import '../models/master_student_model.dart';

/// Kontrak Repository F3.1 — Data Siswa (Lihat-Saja untuk Wali Kelas).
abstract class StudentDataRepository {
  /// Mengambil daftar siswa aktif di kelas perwalian Wali Kelas.
  /// - Hanya dapat diakses oleh `UserRole.waliKelas` (403 FORBIDDEN untuk role lain).
  /// - Mendukung pencarian parsial case-insensitive berdasarkan nama atau NISN.
  Future<HomeroomStudentsResult> getHomeroomStudents({
    required UserRole role,
    String searchQuery = '',
  });
}

/// [MOCK DATA] Implementasi Repository F3.1 untuk pengembangan/demo sebelum endpoint
/// `GET /students` tersedia di Backend.
/// Data siswa mengikuti persis gambar referensi Desain Epic 3 (Kelas XI IPA 2 • 32 siswa).
class MockStudentDataRepository implements StudentDataRepository {
  bool simulateUnassignedHomeroom;
  bool simulateEmptyClass;
  bool simulateNetworkError;

  MockStudentDataRepository({
    this.simulateUnassignedHomeroom = false,
    this.simulateEmptyClass = false,
    this.simulateNetworkError = false,
  });

  static const String defaultHomeroomClassId = 'cls-xi-ipa-2';
  static const String defaultHomeroomClassName = 'XI IPA 2';

  static final List<MasterStudentItem> _xiIpa2Students = [
    const MasterStudentItem(
      id: 'std-01',
      fullName: 'Aditya Pratama',
      nisn: '0051234501',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-02',
      fullName: 'Alya Nuraini',
      nisn: '0051234502',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-03',
      fullName: 'Bagas Setiawan',
      nisn: '0051234503',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-04',
      fullName: 'Citra Maharani',
      nisn: '0051234504',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-05',
      fullName: 'Dimas Ardiansyah',
      nisn: '0051234505',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-06',
      fullName: 'Eka Putri Lestari',
      nisn: '0051234506',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-07',
      fullName: 'Fajar Nugroho',
      nisn: '0051234507',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-08',
      fullName: 'Gita Permata Sari',
      nisn: '0051234508',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-09',
      fullName: 'Hafiz Ramadhan',
      nisn: '0051234509',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-10',
      fullName: 'Indah Kusuma Wardani',
      nisn: '0051234510',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-11',
      fullName: 'Joko Susilo',
      nisn: '0051234511',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-12',
      fullName: 'Kartika Sari Dewi',
      nisn: '0051234512',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-13',
      fullName: 'Luthfi Hakim',
      nisn: '0051234513',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-14',
      fullName: 'Maya Anggraini',
      nisn: '0051234514',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-15',
      fullName: 'Naufal Rizky',
      nisn: '0051234515',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-16',
      fullName: 'Olivia Rahmawati',
      nisn: '0051234516',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-17',
      fullName: 'Putra Mahendra',
      nisn: '0051234517',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-18',
      fullName: 'Qori Amalia',
      nisn: '0051234518',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-19',
      fullName: 'Rafi Ahmad Fauzi',
      nisn: '0051234519',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-20',
      fullName: 'Salsabila Putri',
      nisn: '0051234520',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-21',
      fullName: 'Taufik Hidayat',
      nisn: '0051234521',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-22',
      fullName: 'Ulfah Khairunnisa',
      nisn: '0051234522',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-23',
      fullName: 'Vino Bastian',
      nisn: '0051234523',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-24',
      fullName: 'Wulan Guritno',
      nisn: '0051234524',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-25',
      fullName: 'Xavier Alexander',
      nisn: '0051234525',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-26',
      fullName: 'Yuni Shara',
      nisn: '0051234526',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-27',
      fullName: 'Zaki Mubarak',
      nisn: '0051234527',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-28',
      fullName: 'Anisa Rahma',
      nisn: '0051234528',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-29',
      fullName: 'Bima Sakti',
      nisn: '0051234529',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-30',
      fullName: 'Cinta Laura',
      nisn: '0051234530',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-31',
      fullName: 'Daffa Wardhana',
      nisn: '0051234531',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
    const MasterStudentItem(
      id: 'std-32',
      fullName: 'Elsa Maharani',
      nisn: '0051234532',
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
    ),
  ];

  static List<MasterStudentItem> get seedStudents =>
      List.unmodifiable(_xiIpa2Students);

  @override
  Future<HomeroomStudentsResult> getHomeroomStudents({
    required UserRole role,
    String searchQuery = '',
  }) async {
    if (!RoleAccessHelper.canViewHomeroomStudents(role)) {
      throw Exception('FORBIDDEN: Hanya Wali Kelas yang dapat mengakses Data Siswa.');
    }

    if (simulateNetworkError) {
      throw Exception('NETWORK_ERROR: Gagal memuat data. Coba lagi.');
    }

    if (simulateUnassignedHomeroom) {
      return const HomeroomStudentsResult(
        isAssignedHomeroom: false,
        classId: '',
        className: '',
        totalStudentsInClass: 0,
        students: [],
      );
    }

    if (simulateEmptyClass) {
      return const HomeroomStudentsResult(
        isAssignedHomeroom: true,
        classId: defaultHomeroomClassId,
        className: defaultHomeroomClassName,
        totalStudentsInClass: 0,
        students: [],
      );
    }

    final normalizedQuery = searchQuery.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? List<MasterStudentItem>.from(_xiIpa2Students)
        : _xiIpa2Students.where((student) {
            return student.fullName.toLowerCase().contains(normalizedQuery) ||
                student.nisn.toLowerCase().contains(normalizedQuery);
          }).toList();

    return HomeroomStudentsResult(
      isAssignedHomeroom: true,
      classId: defaultHomeroomClassId,
      className: defaultHomeroomClassName,
      totalStudentsInClass: _xiIpa2Students.length,
      students: filtered,
    );
  }
}

/// [API SKELETON] Implementasi HTTP Repository F3.1 (`GET /students`).
/// Siap diaktifkan ketika endpoint Backend Epic 3 telah tersedia.
class ApiStudentDataRepository implements StudentDataRepository {
  final http.Client _client;
  final FlutterSecureStorage _storage;

  ApiStudentDataRepository({
    http.Client? client,
    FlutterSecureStorage? storage,
  })  : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<HomeroomStudentsResult> getHomeroomStudents({
    required UserRole role,
    String searchQuery = '',
  }) async {
    if (!RoleAccessHelper.canViewHomeroomStudents(role)) {
      throw Exception('FORBIDDEN: Hanya Wali Kelas yang dapat mengakses Data Siswa.');
    }

    final token = await _storage.read(key: 'access_token');
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/students').replace(
      queryParameters: {
        if (searchQuery.trim().isNotEmpty) 'search': searchQuery.trim(),
      },
    );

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
    final data = body['data'] as Map<String, dynamic>? ?? body;
    final isAssigned = data['is_assigned_homeroom'] as bool? ?? true;
    final rawList = (data['students'] as List<dynamic>? ?? []);
    final students = rawList
        .map((e) => MasterStudentItem.fromJson(e as Map<String, dynamic>))
        .toList();

    return HomeroomStudentsResult(
      isAssignedHomeroom: isAssigned,
      classId: (data['class_id'] ?? '').toString(),
      className: (data['class_name'] ?? '').toString(),
      totalStudentsInClass:
          (data['total_students'] as num?)?.toInt() ?? students.length,
      students: students,
    );
  }
}
