import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../../master_data/data/master_data_repository_provider.dart';
import '../../student_data/pages/homeroom_students_page.dart';
import '../../subject_data/pages/my_subjects_page.dart';
import '../../subject_data/repositories/subject_data_repository.dart';
import '../models/master_class_model.dart';
import '../repositories/class_data_repository.dart';
import '../widgets/class_info_card.dart';
import '../widgets/classmate_list_card.dart';
import '../widgets/teacher_class_tile.dart';
import 'teacher_class_detail_page.dart';

/// Halaman F3.3 — Kelas Saya (Tersedia untuk 4 Role Mobile: Siswa, Siswa Inti, Wali Kelas, Guru Mata Pelajaran).
/// Mengikuti persis gambar referensi Desain Epic 3:
/// - Siswa (`desain_kelas_saya_siswa_412x917 1`): Kartu info kelas + daftar 31 Teman Sekelas (tanpa NISN)
/// - Siswa Inti (`desain_kelas_saya_siswa_inti_412x917 1`): Kartu info kelas + daftar 31 Teman Sekelas (tanpa NISN)
/// - Guru Mata Pelajaran (`desain_kelas_saya_guru_412x917 1`): Segmented Tab (`Kelas` | `Mata Pelajaran`) + daftar 6 kelas yang diajar -> tap menuju `TeacherClassDetailPage`
/// - Wali Kelas: Menampilkan informasi kelas yang menjadi tanggung jawabnya + tombol menuju F3.1 Siswa Kelas Saya.
class MyClassPage extends StatefulWidget {
  final UserRole role;
  final ClassDataRepository? repository;
  final SubjectDataRepository? subjectRepository;
  final bool isEmbedded;

  const MyClassPage({
    super.key,
    required this.role,
    this.repository,
    this.subjectRepository,
    this.isEmbedded = false,
  });

  @override
  State<MyClassPage> createState() => _MyClassPageState();
}

class _MyClassPageState extends State<MyClassPage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<MasterClassInfo> _classes = const [];

  /// Khusus Guru Mata Pelajaran ketika berada di tab "Kelas Saya" (embedded atau standalone),
  /// segmented tab dapat berpindah langsung antara "Kelas" dan "Mata Pelajaran".
  bool _showSubjectsTabForTeacher = false;

  ClassDataRepository get _repo =>
      widget.repository ?? MasterDataRepositoryProvider.classRepository;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void didUpdateWidget(covariant MyClassPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role) {
      _showSubjectsTabForTeacher = false;
      _loadClasses();
    }
  }

  Future<void> _loadClasses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _repo.getMyClasses(role: widget.role);
      if (!mounted) return;
      setState(() {
        _classes = list;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data. Coba lagi.';
        _isLoading = false;
      });
    }
  }

  String get _roleBadgeLabel {
    switch (widget.role) {
      case UserRole.guruMataPelajaran:
        return 'Guru Mata Pelajaran';
      case UserRole.waliKelas:
        return 'Wali Kelas';
      case UserRole.siswaInti:
        return 'Siswa Inti';
      case UserRole.siswa:
        return 'Siswa';
      case UserRole.kurikulum:
        return 'Kurikulum';
    }
  }

  String? get _headerSubtitle {
    if (_isLoading || _errorMessage != null || _classes.isEmpty) {
      return null;
    }
    switch (widget.role) {
      case UserRole.guruMataPelajaran:
        return '${_classes.length} kelas yang Anda ajar';
      case UserRole.waliKelas:
      case UserRole.siswaInti:
      case UserRole.siswa:
      case UserRole.kurikulum:
        return 'Tahun ajaran ${_classes.first.academicYearName}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Jika Guru memilih tab "Mata Pelajaran" pada segmented tab di header:
    if (widget.role == UserRole.guruMataPelajaran && _showSubjectsTabForTeacher) {
      return MySubjectsPage(
        role: widget.role,
        repository: widget.subjectRepository,
        isEmbedded: widget.isEmbedded,
        onSwitchToClassTab: () {
          setState(() {
            _showSubjectsTabForTeacher = false;
          });
        },
      );
    }

    final isTeacher = widget.role == UserRole.guruMataPelajaran;

    final content = Column(
      children: [
        Epic3Header(
          roleBadgeText: _roleBadgeLabel,
          onBack: widget.isEmbedded
              ? null
              : (Navigator.of(context).canPop()
                  ? () => Navigator.of(context).pop()
                  : null),
          title: 'Kelas Saya',
          subtitle: _headerSubtitle,
          bottomChild: isTeacher
              ? Epic3GuruSegmentedTabs(
                  isClassSelected: true,
                  onSelectClass: () {},
                  onSelectSubject: () {
                    setState(() {
                      _showSubjectsTabForTeacher = true;
                    });
                  },
                )
              : null,
        ),
        Expanded(
          child: _buildBody(),
        ),
      ],
    );

    if (widget.isEmbedded) {
      return ColoredBox(
        color: AppColors.backgroundPrimary,
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(child: content),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingStateView(message: 'Memuat data kelas...');
    }

    if (_errorMessage != null) {
      return AppErrorStateView(
        message: _errorMessage!,
        onRetry: _loadClasses,
      );
    }

    if (_classes.isEmpty) {
      return _buildEmptyStateForRole();
    }

    switch (widget.role) {
      case UserRole.siswa:
      case UserRole.siswaInti:
        return _buildStudentClassBody(_classes.first);
      case UserRole.waliKelas:
        return _buildHomeroomClassBody(_classes.first);
      case UserRole.guruMataPelajaran:
      case UserRole.kurikulum:
        return _buildTeacherClassListBody(_classes);
    }
  }

  Widget _buildEmptyStateForRole() {
    switch (widget.role) {
      case UserRole.siswa:
      case UserRole.siswaInti:
        return const Epic3EmptyStateView(
          icon: Icons.home_outlined,
          assetIconPath: Epic3Assets.building,
          title: 'Anda belum tergabung di kelas manapun',
          subtitle:
              'Informasi kelas akan tampil setelah Anda ditempatkan di sebuah kelas.',
        );
      case UserRole.waliKelas:
        return const Epic3EmptyStateView(
          icon: Icons.domain_outlined,
          assetIconPath: Epic3Assets.building,
          title: 'Anda belum ditugaskan sebagai wali kelas',
          subtitle:
              'Informasi kelas akan tampil setelah Anda ditetapkan sebagai wali kelas.',
        );
      case UserRole.guruMataPelajaran:
      case UserRole.kurikulum:
        return const Epic3EmptyStateView(
          icon: Icons.home_work_outlined,
          assetIconPath: Epic3Assets.building,
          title: 'Belum ada kelas yang diajar',
          subtitle:
              'Daftar kelas akan tampil setelah jadwal mengajar Anda ditetapkan.',
        );
    }
  }

  Widget _buildStudentClassBody(MasterClassInfo classInfo) {
    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadClasses,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          ClassInfoCard(
            classInfo: classInfo,
            showAcademicYearRow: false,
          ),
          const SizedBox(height: 20),
          ClassmateListCard(
            classmateNames: classInfo.classmateNames,
            totalCount: classInfo.classmatesCount,
          ),
        ],
      ),
    );
  }

  Widget _buildHomeroomClassBody(MasterClassInfo classInfo) {
    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadClasses,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          ClassInfoCard(
            classInfo: classInfo,
            showAcademicYearRow: true,
          ),
          const SizedBox(height: 16),
          const Epic3ReadOnlyBanner(
            text:
                'Informasi kelas bersifat lihat-saja. Perubahan data dilakukan melalui platform web.',
          ),
          const SizedBox(height: 16),
          Material(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              key: const Key('f33_open_homeroom_students_btn'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HomeroomStudentsPage(role: widget.role),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderPrimary),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.backgroundPrimary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.people_alt_outlined,
                        color: AppColors.brandPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lihat Daftar Siswa Kelas Saya',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${classInfo.name} • ${classInfo.classmatesCount} siswa aktif',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeacherClassListBody(List<MasterClassInfo> classes) {
    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadClasses,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        itemCount: classes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = classes[index];
          return TeacherClassTile(
            classInfo: item,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TeacherClassDetailPage(
                    classId: item.id,
                    initialClassInfo: item,
                    role: widget.role,
                    repository: widget.repository,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
