import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../config/api_config.dart';
import '../../../core/constants/role.dart';
import '../models/schedule_model.dart';
import '../utils/schedule_date_utils.dart';
import 'schedule_repository.dart';

/// [API] Implementasi HTTP F4.3: `GET /api/v1/schedules?date_from=&date_to=`.
///
/// - Tidak mengirim class_id / teacher_id: Backend wajib melakukan scoping
///   berdasarkan token akun yang login.
/// - BELUM AKTIF secara default (lihat [ScheduleRepositoryProvider]) karena
///   endpoint belum terdaftar di ApiConfig. Status integrasi: belum diuji ke Backend.
/// - Penanda "belum punya relasi kelas/jadwal" diasumsikan HTTP 404 atau
///   `code` = NO_CLASS / NOT_HOMEROOM / NO_TEACHING_SCHEDULE — wajib dikonfirmasi
///   dengan kontrak Backend.
class ApiScheduleRepository implements ScheduleRepository {
  final http.Client _client;
  final FlutterSecureStorage _storage;

  ApiScheduleRepository({http.Client? client, FlutterSecureStorage? storage})
      : _client = client ?? http.Client(),
        _storage = storage ?? const FlutterSecureStorage();

  static const _noRelationCodes = {
    'NO_CLASS',
    'NOT_HOMEROOM',
    'NO_TEACHING_SCHEDULE',
  };

  @override
  Future<ScheduleQueryResult> getSchedules({
    required UserRole role,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    if (!ScheduleDateUtils.isValidRange(dateFrom, dateTo)) {
      throw const ScheduleInvalidRangeException();
    }
    if (role == UserRole.kurikulum) {
      throw const ScheduleAccessDeniedException();
    }

    final token = await _storage.read(key: 'access_token') ?? '';
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/v1/schedules').replace(
      queryParameters: {
        'date_from': ScheduleDateUtils.apiDate(dateFrom),
        'date_to': ScheduleDateUtils.apiDate(dateTo),
      },
    );

    final response = await _client
        .get(uri, headers: ApiConfig.authHeaders(token))
        .timeout(ApiConfig.timeout);

    Map<String, dynamic> body = const {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {}

    final code = body['code']?.toString().toUpperCase();
    if (response.statusCode == 404 || _noRelationCodes.contains(code)) {
      throw ScheduleNoRelationException(code ?? 'NOT_FOUND');
    }
    if (response.statusCode == 403) {
      throw const ScheduleAccessDeniedException();
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data. Coba lagi.');
    }

    final rawData = body['data'];
    List<dynamic> rawList = const [];
    if (rawData is List) {
      rawList = rawData;
    } else if (rawData is Map<String, dynamic> && rawData['schedules'] is List) {
      rawList = rawData['schedules'] as List<dynamic>;
    }

    final items = rawList
        .whereType<Map<String, dynamic>>()
        .map(ScheduleItem.fromJson)
        .toList()
      ..sort(ScheduleItem.compare);

    final meta = body['meta'];
    String? scope;
    if (meta is Map<String, dynamic>) {
      scope = meta['class_name']?.toString();
    }
    if (scope == null && role != UserRole.guruMataPelajaran && items.isNotEmpty) {
      scope = items.first.className;
    }

    return ScheduleQueryResult(
      scopeLabel: scope,
      dateFrom: ScheduleDateUtils.dateOnly(dateFrom),
      dateTo: ScheduleDateUtils.dateOnly(dateTo),
      items: items,
    );
  }
}
