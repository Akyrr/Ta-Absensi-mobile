enum UserRole {
  guruMataPelajaran(
    'Guru Mata Pelajaran',
    'Mengabsen siswa per jam & mengisi jurnal',
  ),
  waliKelas(
    'Wali Kelas',
    'Monitoring kehadiran kelas binaan & persetujuan izin/sakit',
  ),
  kurikulum(
    'Tim Kurikulum / Admin',
    'Pengelolaan jadwal, kelas, dan jurusan',
  ),
  siswaInti(
    'Siswa Inti',
    'Presensi mandiri, pengajuan izin/sakit & unggah surat kelas',
  ),
  siswa(
    'Siswa',
    'Melihat riwayat kehadiran pribadi & mengajukan izin/sakit',
  );

  /// Alias untuk `UserRole.guruMataPelajaran`.
  static const UserRole guru = UserRole.guruMataPelajaran;

  final String title;
  final String description;

  const UserRole(this.title, this.description);
}

class RoleAccessHelper {
  static UserRole? parseRole(String? rawRole) {
    if (rawRole == null) return null;
    final normalized = rawRole.trim().toLowerCase().replaceAll('-', '_');
    if (normalized.isEmpty) return null;

    if (normalized == 'siswa_inti' ||
        normalized == 'siswa inti' ||
        normalized == 'siswainti' ||
        normalized == 'core_student') {
      return UserRole.siswaInti;
    }
    if (normalized == 'siswa' || normalized == 'student') {
      return UserRole.siswa;
    }
    if (normalized == 'wali_kelas' ||
        normalized == 'wali kelas' ||
        normalized == 'walikelas' ||
        normalized == 'homeroom_teacher') {
      return UserRole.waliKelas;
    }
    if (normalized == 'guru_mata_pelajaran' ||
        normalized == 'guru mata pelajaran' ||
        normalized == 'guru_mapel' ||
        normalized == 'guru' ||
        normalized == 'teacher') {
      return UserRole.guruMataPelajaran;
    }
    if (normalized == 'kurikulum' ||
        normalized == 'admin' ||
        normalized == 'tim kurikulum / admin') {
      return UserRole.kurikulum;
    }
    return null;
  }

  static bool isStudentRole(UserRole? role) =>
      role == UserRole.siswa || role == UserRole.siswaInti;

  /// F5.1: Hanya Guru Mata Pelajaran
  static bool canInputTeacherChecklist(UserRole? role) =>
      role == UserRole.guruMataPelajaran;

  /// F5.2: Hanya Wali Kelas
  static bool canInputFallbackChecklist(UserRole? role) =>
      role == UserRole.waliKelas;

  /// F5.3: Guru (ceklis miliknya, hari yang sama) & Wali Kelas (kelasnya)
  static bool canEditAttendance(UserRole? role) =>
      role == UserRole.guruMataPelajaran || role == UserRole.waliKelas;

  /// F5.4 (Siswa/Siswa Inti): Melihat riwayat absensi diri sendiri
  static bool canViewMyAttendance(UserRole? role) => isStudentRole(role);

  /// F5.4 (Guru/Wali Kelas): Melihat & memfilter absensi kelas
  static bool canViewClassAttendance(UserRole? role) =>
      role == UserRole.guruMataPelajaran || role == UserRole.waliKelas;

  /// F5.5: Wali Kelas (kelasnya) & Guru (kelas/jadwal yang diajarnya)
  static bool canViewAttendanceReport(UserRole? role) =>
      role == UserRole.waliKelas || role == UserRole.guruMataPelajaran;

  /// F5.6: Siswa & Siswa Inti
  static bool canSubmitLeaveRequest(UserRole? role) => isStudentRole(role);

  /// F5.7: Hanya Wali Kelas
  static bool canApproveLeaveRequests(UserRole? role) =>
      role == UserRole.waliKelas;

  /// F5.8 (Upload): Hanya Siswa Inti
  static bool canUploadPermissionLetter(UserRole? role) =>
      role == UserRole.siswaInti;

  /// F5.8 (Lihat daftar surat sebagai referensi): Siswa Inti, Wali Kelas, Guru
  static bool canViewPermissionLetters(UserRole? role) =>
      role == UserRole.siswaInti ||
      role == UserRole.waliKelas ||
      role == UserRole.guruMataPelajaran;

  /// F5.9: Siswa, Siswa Inti, Wali Kelas
  static bool canViewClassLeaveWidget(UserRole? role) =>
      isStudentRole(role) || role == UserRole.waliKelas;

  /// F5.10: Hanya Wali Kelas
  static bool canViewAlphaWarnings(UserRole? role) =>
      role == UserRole.waliKelas;

  // ============================================================
  // EPIC 3 — MASTER DATA MANAGEMENT (MOBILE READ-ONLY)
  // ============================================================

  /// F3.1 Data Siswa (Mobile): Hanya Wali Kelas (lihat siswa kelasnya sendiri)
  static bool canViewHomeroomStudents(UserRole? role) =>
      role == UserRole.waliKelas;

  /// F3.3 Data Kelas (Mobile): Guru, Wali Kelas, Siswa Inti, dan Siswa
  static bool canViewMyClass(UserRole? role) =>
      role == UserRole.guruMataPelajaran ||
      role == UserRole.waliKelas ||
      role == UserRole.siswaInti ||
      role == UserRole.siswa;

  /// F3.4 Data Mata Pelajaran (Mobile): Hanya Guru Mata Pelajaran
  static bool canViewMySubjects(UserRole? role) =>
      role == UserRole.guruMataPelajaran;
}
