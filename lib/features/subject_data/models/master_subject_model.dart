/// Model mata pelajaran lihat-saja untuk F3.4 — Mata Pelajaran Saya (Guru Mata Pelajaran).
/// Sesuai PRD EPIC 3 v1.1 dan Desain Epic 3:
/// - Menampilkan Kode Mapel (badge kecil) dan Nama Mata Pelajaran.
/// - Tidak menampilkan status Aktif/Nonaktif di Mobile.
class MasterSubjectItem {
  final String id;
  final String code;
  final String name;

  const MasterSubjectItem({
    required this.id,
    required this.code,
    required this.name,
  });

  factory MasterSubjectItem.fromJson(Map<String, dynamic> json) {
    return MasterSubjectItem(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? json['subject_code'] ?? '').toString(),
      name: (json['name'] ?? json['subject_name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
      };
}
