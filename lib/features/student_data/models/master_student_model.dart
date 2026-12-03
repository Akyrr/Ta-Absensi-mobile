/// Model data siswa lihat-saja untuk F3.1 (Wali Kelas — Siswa Kelas Saya).
/// Sesuai PRD EPIC 3 v1.1 dan Desain Epic 3:
/// - Menampilkan Nama Lengkap dan NISN.
/// - Tidak menampilkan status Aktif/Nonaktif di Mobile karena API sudah memfilter siswa aktif.
class MasterStudentItem {
  final String id;
  final String fullName;
  final String nisn;
  final String classId;
  final String className;

  const MasterStudentItem({
    required this.id,
    required this.fullName,
    required this.nisn,
    required this.classId,
    required this.className,
  });

  factory MasterStudentItem.fromJson(Map<String, dynamic> json) {
    return MasterStudentItem(
      id: (json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? json['name'] ?? '').toString(),
      nisn: (json['nisn'] ?? '').toString(),
      classId: (json['class_id'] ?? '').toString(),
      className: (json['class_name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'nisn': nisn,
        'class_id': classId,
        'class_name': className,
      };
}

/// Hasil query daftar siswa untuk Wali Kelas (F3.1).
class HomeroomStudentsResult {
  /// False apabila Wali Kelas belum ditetapkan sebagai wali kelas (Epic 9).
  final bool isAssignedHomeroom;
  final String classId;
  final String className;
  final int totalStudentsInClass;
  final List<MasterStudentItem> students;

  const HomeroomStudentsResult({
    required this.isAssignedHomeroom,
    required this.classId,
    required this.className,
    required this.totalStudentsInClass,
    required this.students,
  });
}
