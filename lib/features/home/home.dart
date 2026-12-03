import 'package:flutter/material.dart';

import '../../core/constants/app_color.dart';
import '../../core/constants/role.dart';
import '../../core/constants/session.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/epic3_master_widgets.dart';
import '../absensi/pages/absensi_page.dart';
import '../alpha_warning/widgets/alpha_warning_badge.dart';
import '../attendance_fallback/pages/fallback_schedule_list_page.dart';
import '../attendance_history/pages/class_attendance_page.dart';
import '../attendance_history/pages/my_attendance_page.dart';
import '../attendance_input/pages/teacher_schedule_list_page.dart';
import '../attendance_report/pages/attendance_report_page.dart';
import '../auth/pages/login_page.dart';
import '../auth/pages/role_selection_page.dart';
import '../class_data/pages/my_class_page.dart';
import '../class_leave_widget/widgets/class_leave_widget.dart';
import '../jadwal/pages/jadwal_page.dart';
import '../kehadiran_guru/pages/scan_qr_page.dart';
import '../leave_approval/pages/leave_approval_list_page.dart';
import '../leave_request/pages/leave_request_page.dart';
import '../notifications/pages/notifications_page.dart';
import '../permission_letter/pages/permission_letter_history_page.dart';
import '../permission_letter/pages/permission_letter_page.dart';
import '../student_attendance/data/attendance_repository_provider.dart';
import '../student_attendance/data/student_attendance_repository.dart';
import '../student_data/pages/homeroom_students_page.dart';
import '../subject_data/pages/my_subjects_page.dart';
import '../surat/pages/surat_page.dart';

class HomePage extends StatefulWidget {
  final String activeRole;
  final StudentAttendanceRepository? attendanceRepository;

  const HomePage({
    super.key,
    required this.activeRole,
    this.attendanceRepository,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late StudentAttendanceRepository _repo;
  int _selectedTabIndex = 0;
  int _unreadNotifCount = 2;

  UserRole? get _parsedRole => RoleAccessHelper.parseRole(widget.activeRole);

  @override
  void initState() {
    super.initState();
    _repo =
        widget.attendanceRepository ?? AttendanceRepositoryProvider.instance;
    final parsed = _parsedRole;
    if (parsed != null) {
      UserSession().currentRole = parsed;
    }
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.attendanceRepository != null &&
        widget.attendanceRepository != _repo) {
      _repo = widget.attendanceRepository!;
    }
    if (oldWidget.activeRole != widget.activeRole) {
      _selectedTabIndex = 0;
      final parsed = _parsedRole;
      if (parsed != null) {
        UserSession().currentRole = parsed;
      }
    }
  }

  void _logout(BuildContext context) {
    UserSession().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  void _switchRole(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const RoleSelectionPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (RoleAccessHelper.isStudentRole(_parsedRole)) {
      return _buildStudentShell(context, _parsedRole!);
    }

    if (_parsedRole == UserRole.waliKelas) {
      return _buildWaliKelasShell(context);
    }

    if (_parsedRole == UserRole.guruMataPelajaran) {
      return _buildGuruShell(context);
    }

    return _buildDefaultDashboard(context);
  }

  PreferredSizeWidget _buildDashboardAppBar(String title) {
    return AppBar(
      title: Text(title),
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'switch_role') {
              _switchRole(context);
            } else if (value == 'logout') {
              _logout(context);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem<String>(
              value: 'switch_role',
              child: Row(
                children: [
                  Icon(Icons.swap_horiz_rounded, color: AppColors.textPrimary),
                  SizedBox(width: 8),
                  Text('Ganti Role'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: AppColors.textPrimary),
                  SizedBox(width: 8),
                  Text('Logout'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // 1. SHELL SISWA & SISWA INTI
  // ============================================================
  Widget _buildStudentShell(BuildContext context, UserRole role) {
    final isSiswaInti = role == UserRole.siswaInti;
    final titles = [
      isSiswaInti ? 'Dashboard Siswa Inti' : 'Dashboard Siswa',
      'Kelas Saya',
      'Jadwal Pelajaran',
      'Notifikasi',
      'Profil Pengguna',
    ];

    final safeIndex = _selectedTabIndex.clamp(0, titles.length - 1);
    final hideAppBar = safeIndex == 1 || safeIndex == 2 || safeIndex == 3;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: hideAppBar ? null : _buildDashboardAppBar(titles[safeIndex]),
      body: SafeArea(
        child: _buildStudentTabBody(context, role, safeIndex),
      ),
      bottomNavigationBar: Epic3BottomNavBar(
        selectedIndex: safeIndex,
        secondTabLabel: 'Kelas Saya',
        unreadNotificationCount: _unreadNotifCount,
        onTabSelected: (idx) {
          setState(() => _selectedTabIndex = idx);
        },
      ),
    );
  }

  Widget _buildStudentTabBody(
    BuildContext context,
    UserRole role,
    int tabIndex,
  ) {
    final isSiswaInti = role == UserRole.siswaInti;
    if (tabIndex == 1) {
      return MyClassPage(role: role, isEmbedded: true);
    }
    if (tabIndex == 2) {
      return JadwalPage(role: role, isEmbedded: true);
    }
    if (tabIndex == 3) {
      return NotificationsPage(
        role: role,
        isEmbedded: true,
        onUnreadCountChanged: (count) {
          setState(() => _unreadNotifCount = count);
        },
      );
    }
    if (tabIndex == 4) {
      return _buildProfileView(
        name: _repo.currentStudentName,
        identifierLabel: 'NISN: 0054000005',
        classOrUnit: 'Kelas ${_repo.currentClassName}',
        role: role,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DashboardHeroCard(
            name: _repo.currentStudentName,
            subtitle: 'Kelas ${_repo.currentClassName}',
            roleLabel: role.title,
            icon: isSiswaInti ? Icons.groups_rounded : Icons.person_rounded,
          ),
          const SizedBox(height: 16),
          ClassLeaveWidget(
            activeRole: role,
            repository: _repo,
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Master Data Kelas (EPIC 3)',
            subtitle: 'Informasi kelas dan daftar teman sekelas (lihat-saja)',
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.groups_rounded,
            accentColor: AppColors.brandPrimary,
            accentBg: AppColors.backgroundSecondary,
            title: 'Kelas Saya (F3.3)',
            subtitle: 'Lihat informasi kelas, wali kelas & daftar teman sekelas',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MyClassPage(role: role),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Menu Kehadiran & Perizinan (EPIC 5)',
            subtitle: 'Akses absensi pribadi dan pengajuan izin kelas',
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.calendar_month_rounded,
            accentColor: AppColors.statusHadir,
            accentBg: AppColors.statusHadirBg,
            title: 'Riwayat Absensi Saya',
            subtitle: 'Kalender kehadiran bulanan & detail per jam pelajaran',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MyAttendancePage(
                  activeRole: role,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.edit_calendar_rounded,
            accentColor: AppColors.statusIzin,
            accentBg: AppColors.statusIzinBg,
            title: 'Ajukan Izin / Sakit',
            subtitle: 'Pengajuan harian sebelum pukul 09:00 WIB dengan bukti',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => LeaveRequestPage(
                  activeRole: role,
                  repository: _repo,
                ),
              ),
            ),
          ),
          if (isSiswaInti) ...[
            const SizedBox(height: 12),
            _DashboardMenuTile(
              icon: Icons.upload_file_rounded,
              accentColor: AppColors.statusDispensasi,
              accentBg: AppColors.statusDispensasiBg,
              title: 'Upload Surat Pulang / Dispensasi',
              subtitle:
                  'Unggah surat pulang tatib atau dispensasi siswa sekelas',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PermissionLetterPage(
                    activeRole: role,
                    repository: _repo,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // 2. SHELL WALI KELAS
  // ============================================================
  Widget _buildWaliKelasShell(BuildContext context) {
    const titles = [
      'Dashboard Wali Kelas',
      'Siswa Kelas Saya',
      'Jadwal Pelajaran',
      'Notifikasi',
      'Profil Wali Kelas',
    ];
    final safeIndex = _selectedTabIndex.clamp(0, titles.length - 1);
    final hideAppBar = safeIndex == 1 || safeIndex == 2 || safeIndex == 3;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: hideAppBar ? null : _buildDashboardAppBar(titles[safeIndex]),
      body: SafeArea(
        child: _buildWaliKelasTabBody(context, safeIndex),
      ),
      bottomNavigationBar: Epic3BottomNavBar(
        selectedIndex: safeIndex,
        secondTabLabel: 'Siswa Kelas',
        unreadNotificationCount: _unreadNotifCount,
        onTabSelected: (idx) {
          setState(() => _selectedTabIndex = idx);
        },
      ),
    );
  }

  Widget _buildWaliKelasTabBody(BuildContext context, int tabIndex) {
    if (tabIndex == 1) {
      return const HomeroomStudentsPage(
        role: UserRole.waliKelas,
        isEmbedded: true,
      );
    }
    if (tabIndex == 2) {
      return const JadwalPage(
        role: UserRole.waliKelas,
        isEmbedded: true,
      );
    }
    if (tabIndex == 3) {
      return NotificationsPage(
        role: UserRole.waliKelas,
        isEmbedded: true,
        onUnreadCountChanged: (count) {
          setState(() => _unreadNotifCount = count);
        },
      );
    }
    if (tabIndex == 4) {
      return _buildProfileView(
        name: _repo.currentHomeroomTeacherName,
        identifierLabel: 'NIP: 19810510 200604 1 012',
        classOrUnit: 'Wali Kelas ${_repo.currentClassName}',
        role: UserRole.waliKelas,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DashboardHeroCard(
            name: _repo.currentHomeroomTeacherName,
            subtitle: 'Wali Kelas ${_repo.currentClassName}',
            roleLabel: UserRole.waliKelas.title,
            icon: Icons.supervisor_account_rounded,
          ),
          const SizedBox(height: 16),
          ClassLeaveWidget(
            activeRole: UserRole.waliKelas,
            repository: _repo,
          ),
          const SizedBox(height: 16),
          _buildAlphaWarningOverviewCard(),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Master Data Perwalian (EPIC 3)',
            subtitle: 'Daftar siswa kelas perwalian dan informasi kelas (lihat-saja)',
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.groups_rounded,
            accentColor: AppColors.brandPrimary,
            accentBg: AppColors.backgroundSecondary,
            title: 'Siswa Kelas Saya (F3.1)',
            subtitle: 'Lihat daftar siswa aktif & cari berdasarkan nama atau NISN',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HomeroomStudentsPage(
                  role: UserRole.waliKelas,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.home_work_outlined,
            accentColor: AppColors.brandSecondary,
            accentBg: AppColors.backgroundSecondary,
            title: 'Kelas Saya (F3.3)',
            subtitle: 'Lihat detail kelas yang menjadi tanggung jawab perwalian',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MyClassPage(
                  role: UserRole.waliKelas,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Menu Wali Kelas (EPIC 5)',
            subtitle:
                'Kelola absensi fallback, koreksi absensi, persetujuan izin & rekap kelas',
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: _repo,
            builder: (context, _) {
              final draftCount = _repo.homeroomDraftCount;
              return _DashboardMenuTile(
                icon: Icons.fact_check_outlined,
                accentColor: AppColors.statusIzin,
                accentBg: AppColors.statusIzinBg,
                title: 'Persetujuan Izin / Sakit',
                subtitle:
                    'Periksa bukti dan setujui atau tolak pengajuan siswa (F5.7)',
                badgeCount: draftCount,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LeaveApprovalListPage(
                      activeRole: UserRole.waliKelas,
                      repository: _repo,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.warning_amber_rounded,
            accentColor: AppColors.statusIzin,
            accentBg: AppColors.statusIzinBg,
            title: 'Input Absensi Fallback',
            subtitle:
                'Absen siswa saat guru mapel tidak hadir & tanpa pengganti (F5.2)',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FallbackScheduleListPage(
                  activeRole: UserRole.waliKelas,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.edit_note_rounded,
            accentColor: AppColors.statusSakit,
            accentBg: AppColors.statusSakitBg,
            title: 'Absensi Kelas & Koreksi Status',
            subtitle:
                'Lihat/filter kehadiran kelas, ubah absensi (F5.3/F5.4) & peringatan Alpha (F5.10)',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ClassAttendancePage(
                  activeRole: UserRole.waliKelas,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.assessment_outlined,
            accentColor: AppColors.statusHadir,
            accentBg: AppColors.statusHadirBg,
            title: 'Rekap Absensi Kelas',
            subtitle:
                'Filter mingguan/bulanan & export laporan Excel (.xlsx) (F5.5)',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AttendanceReportPage(
                  activeRole: UserRole.waliKelas,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Akses Cepat Lainnya',
            subtitle: 'Surat kelas & jadwal pembelajaran',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CompactQuickCard(
                  icon: Icons.description_outlined,
                  label: 'Surat Siswa (F5.8)',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PermissionLetterHistoryPage(
                        activeRole: UserRole.waliKelas,
                        repository: _repo,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactQuickCard(
                  icon: Icons.checklist_rounded,
                  label: 'Presensi SMK',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AbsensiPage()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactQuickCard(
                  icon: Icons.schedule_rounded,
                  label: 'Jadwal',
                  onTap: () => Navigator.pushNamed(context, '/jadwal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAlphaWarningOverviewCard() {
    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final flaggedStudents = _repo.alphaWarningSummariesByStudent.values
            .where((s) => s.hasWarning)
            .toList()
          ..sort((a, b) => b.totalAlphaDays.compareTo(a.totalAlphaDays));

        if (flaggedStudents.isEmpty) return const SizedBox.shrink();

        return AppCard(
          padding: const EdgeInsets.all(16),
          borderColor: AppColors.statusAlpha.withValues(alpha: 0.4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.statusAlphaBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.statusAlpha,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Peringatan Akumulasi Alpha (F5.10)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Tahun Ajaran ${_repo.currentAcademicYearName} • Ambang 3, 5, dan 9 Hari',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...flaggedStudents.map(
                (summary) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          summary.studentName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      AlphaWarningBadge(summary: summary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // 3. SHELL GURU MATA PELAJARAN
  // ============================================================
  Widget _buildGuruShell(BuildContext context) {
    const titles = [
      'Dashboard Guru Mata Pelajaran',
      'Kelas Saya',
      'Jadwal Pelajaran',
      'Notifikasi',
      'Profil Guru',
    ];
    final safeIndex = _selectedTabIndex.clamp(0, titles.length - 1);
    final hideAppBar = safeIndex == 1 || safeIndex == 2 || safeIndex == 3;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: hideAppBar ? null : _buildDashboardAppBar(titles[safeIndex]),
      body: SafeArea(
        child: _buildGuruTabBody(context, safeIndex),
      ),
      bottomNavigationBar: Epic3BottomNavBar(
        selectedIndex: safeIndex,
        secondTabLabel: 'Kelas Saya',
        unreadNotificationCount: _unreadNotifCount,
        onTabSelected: (idx) {
          setState(() => _selectedTabIndex = idx);
        },
      ),
    );
  }

  Widget _buildGuruTabBody(BuildContext context, int tabIndex) {
    if (tabIndex == 1) {
      return const MyClassPage(
        role: UserRole.guruMataPelajaran,
        isEmbedded: true,
      );
    }
    if (tabIndex == 2) {
      return const JadwalPage(
        role: UserRole.guruMataPelajaran,
        isEmbedded: true,
      );
    }
    if (tabIndex == 3) {
      return NotificationsPage(
        role: UserRole.guruMataPelajaran,
        isEmbedded: true,
        onUnreadCountChanged: (count) {
          setState(() => _unreadNotifCount = count);
        },
      );
    }
    if (tabIndex == 4) {
      return _buildProfileView(
        name: _repo.currentSubjectTeacherName,
        identifierLabel: 'NIP: 19840214 200801 1 007',
        classOrUnit: 'Guru Produktif RPL',
        role: UserRole.guruMataPelajaran,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DashboardHeroCard(
            name: _repo.currentSubjectTeacherName,
            subtitle: 'Guru Produktif Rekayasa Perangkat Lunak',
            roleLabel: UserRole.guruMataPelajaran.title,
            icon: Icons.school_rounded,
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Master Data Mengajar (EPIC 3)',
            subtitle: 'Daftar kelas yang diajar dan mata pelajaran yang diampu',
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.groups_rounded,
            accentColor: AppColors.brandPrimary,
            accentBg: AppColors.backgroundSecondary,
            title: 'Kelas Saya (F3.3)',
            subtitle: 'Lihat daftar kelas yang Anda ajar beserta detail kelas',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MyClassPage(
                  role: UserRole.guruMataPelajaran,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.menu_book_rounded,
            accentColor: AppColors.brandSecondary,
            accentBg: AppColors.backgroundSecondary,
            title: 'Mata Pelajaran Saya (F3.4)',
            subtitle: 'Lihat daftar mata pelajaran aktif yang Anda ampu',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const MySubjectsPage(
                  role: UserRole.guruMataPelajaran,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Menu Absensi Siswa (EPIC 5)',
            subtitle:
                'Input ceklis kehadiran per jadwal, koreksi hari yang sama & rekap',
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.checklist_rounded,
            accentColor: AppColors.statusHadir,
            accentBg: AppColors.statusHadirBg,
            title: 'Input Absensi Siswa (F5.1)',
            subtitle:
                'Form ceklis kehadiran siswa setelah konfirmasi QR guru (Epic 6)',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TeacherScheduleListPage(
                  activeRole: UserRole.guruMataPelajaran,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.edit_note_rounded,
            accentColor: AppColors.statusSakit,
            accentBg: AppColors.statusSakitBg,
            title: 'Lihat & Edit Absensi Kelas (F5.3 / F5.4)',
            subtitle:
                'Lihat absensi kelas yang diajar & ubah ceklis milik sendiri di hari yang sama',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ClassAttendancePage(
                  activeRole: UserRole.guruMataPelajaran,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.assessment_outlined,
            accentColor: AppColors.statusIzin,
            accentBg: AppColors.statusIzinBg,
            title: 'Rekap & Export Absensi (F5.5)',
            subtitle: 'Lihat rekap kehadiran & unduh file Excel (.xlsx)',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AttendanceReportPage(
                  activeRole: UserRole.guruMataPelajaran,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DashboardMenuTile(
            icon: Icons.description_outlined,
            accentColor: AppColors.statusDispensasi,
            accentBg: AppColors.statusDispensasiBg,
            title: 'Referensi Surat Pulang / Dispensasi (F5.8)',
            subtitle:
                'Lihat surat yang diunggah Siswa Inti sebagai acuan absensi',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PermissionLetterHistoryPage(
                  activeRole: UserRole.guruMataPelajaran,
                  repository: _repo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const AppSectionHeader(
            title: 'Modul Guru Lainnya',
            subtitle: 'Scan QR kehadiran guru, jurnal mengajar & jadwal',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CompactQuickCard(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan QR Guru',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScanQrPage()),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactQuickCard(
                  icon: Icons.menu_book_rounded,
                  label: 'Jurnal Guru',
                  onTap: () => Navigator.pushNamed(context, '/jurnal'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactQuickCard(
                  icon: Icons.schedule_rounded,
                  label: 'Jadwal',
                  onTap: () => Navigator.pushNamed(context, '/jadwal'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // 4. PROFIL & LOG AKTIVITAS EPIC 5
  // ============================================================
  Widget _buildProfileView({
    required String name,
    required String identifierLabel,
    required String classOrUnit,
    required UserRole role,
  }) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.brandPrimary,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$identifierLabel • $classOrUnit',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderPrimary),
                ),
                child: Text(
                  'Role Aktif: ${role.title}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              AppSecondaryButton(
                label: 'Ganti Role (Mode Pratinjau)',
                icon: Icons.swap_horiz_rounded,
                onPressed: () => _switchRole(context),
              ),
              const SizedBox(height: 10),
              AppPrimaryButton(
                label: 'Keluar (Logout)',
                icon: Icons.logout_rounded,
                backgroundColor: AppColors.statusAlpha,
                onPressed: () => _logout(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const AppSectionHeader(
          title: 'Log Aktivitas EPIC 5 (Integrasi Epic 13)',
          subtitle: 'Catatan event input, koreksi, approval, export & Alpha',
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: _repo,
          builder: (context, _) {
            final events = _repo.activityEventLogs;
            if (events.isEmpty) {
              return const AppCard(
                child: Text(
                  'Belum ada aktivitas tercatat pada sesi ini.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textTertiary,
                  ),
                ),
              );
            }
            return Column(
              children: events.take(10).map((ev) {
                return AppCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            ev.eventCode,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandPrimary,
                            ),
                          ),
                          Text(
                            ev.actorName,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ev.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  /// Dipertahankan agar alur Dashboard Gabungan yang sudah ada tetap berjalan normal.
  Widget _buildDefaultDashboard(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Gabungan'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'switch_role') {
                _switchRole(context);
              } else if (value == 'logout') {
                _logout(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'switch_role',
                child: Row(
                  children: [
                    Icon(Icons.swap_horiz_rounded),
                    SizedBox(width: 8),
                    Text('Pilih Role EPIC 5'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Icon(
                Icons.dashboard_outlined,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Selamat Datang!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Dashboard Gabungan (${widget.activeRole})',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/jurnal'),
                child: const Text('Jurnal Guru'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/jadwal'),
                child: const Text('Jadwal'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SuratPage()),
                ),
                child: const Text('Surat'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ScanQrPage()),
                ),
                child: const Text('Scan QR Kehadiran'),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeroCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String roleLabel;
  final IconData icon;

  const _DashboardHeroCard({
    required this.name,
    required this.subtitle,
    required this.roleLabel,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.textWhite.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.textWhite, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textWhite.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.textWhite.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roleLabel,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardMenuTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final Color accentBg;
  final String title;
  final String subtitle;
  final int badgeCount;
  final VoidCallback onTap;

  const _DashboardMenuTile({
    required this.icon,
    required this.accentColor,
    required this.accentBg,
    required this.title,
    required this.subtitle,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: accentColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (badgeCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        key: const Key('draft_count_badge'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.statusAlpha,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textWhite,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.brandTertiary,
          ),
        ],
      ),
    );
  }
}

class _CompactQuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CompactQuickCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      borderRadius: 14,
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 22, color: AppColors.brandPrimary),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
