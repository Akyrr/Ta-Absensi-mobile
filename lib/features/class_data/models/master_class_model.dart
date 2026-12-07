/// Model informasi kelas lihat-saja untuk F3.3 — Data Kelas (Mobile).
/// Mendukung:
/// - Siswa / Siswa Inti: Informasi kelas + daftar nama teman sekelas (TANPA NISN, TANPA foto).
/// - Wali Kelas: Informasi kelas yang menjadi tanggung jawabnya.
/// - Guru Mata Pelajaran: Daftar kelas yang diajar + halaman Detail Kelas (TANPA daftar siswa).
class MasterClassInfo {
  final String id;
  final String name;
  final String gradeLabel;
  final String shortGradeLabel;
  final String homeroomTeacherName;
  final String academicYearName;
  final int classmatesCount;
  final List<String> classmateNames;

  const MasterClassInfo({
    required this.id,
    required this.name,
    required this.gradeLabel,
    required this.shortGradeLabel,
    required this.homeroomTeacherName,
    required this.academicYearName,
    this.classmatesCount = 0,
    this.classmateNames = const [],
  });

  factory MasterClassInfo.fromJson(Map<String, dynamic> json) {
    final rawClassmates = json['classmates'] as List<dynamic>? ?? [];
    final names = rawClassmates
        .map((item) => item is Map<String, dynamic>
            ? (item['name'] ?? item['full_name'] ?? '').toString()
            : item.toString())
        .where((s) => s.isNotEmpty)
        .toList();

    final rawGrade = (json['grade'] ?? json['grade_label'] ?? 'XI').toString();
    final normalizedGradeLabel =
        rawGrade.toLowerCase().startsWith('kelas') ? rawGrade : 'Kelas $rawGrade';
    final normalizedShortGrade = rawGrade.toLowerCase().startsWith('tingkat')
        ? rawGrade
        : 'Tingkat ${rawGrade.replaceAll(RegExp(r'^[Kk]elas\s*'), '')}';

    return MasterClassInfo(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      gradeLabel: normalizedGradeLabel,
      shortGradeLabel: normalizedShortGrade,
      homeroomTeacherName:
          (json['homeroom_teacher_name'] ?? json['wali_kelas'] ?? '-').toString(),
      academicYearName:
          (json['academic_year_name'] ?? json['tahun_ajaran'] ?? '2026/2027')
              .toString(),
      classmatesCount:
          (json['classmates_count'] as num?)?.toInt() ?? names.length,
      classmateNames: names,
    );
  }
}
