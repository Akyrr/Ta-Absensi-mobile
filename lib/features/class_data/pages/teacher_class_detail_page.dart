import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../../master_data/data/master_data_repository_provider.dart';
import '../models/master_class_model.dart';
import '../repositories/class_data_repository.dart';
import '../widgets/class_info_card.dart';

/// Halaman F3.3 — Detail Kelas untuk Guru Mata Pelajaran (`GET /classes/{id}`).
/// Mengikuti persis gambar referensi `desain_detail_kelas_guru_412x917 1`:
/// - Header gelap dengan pill `< Kembali`, judul `Detail Kelas`, subjudul `Informasi singkat kelas`
/// - Kartu putih berisi Nama Kelas (`XI IPA 2`), Tingkat Kelas (`Kelas XI`),
///   Wali Kelas (`Ratna Wulandari, S.Pd.`), dan Tahun Ajaran (`2026/2027`)
/// - Banner informasi lihat-saja di bawah kartu
/// - TANPA daftar siswa untuk menjaga privasi.
class TeacherClassDetailPage extends StatefulWidget {
  final String classId;
  final MasterClassInfo? initialClassInfo;
  final UserRole role;
  final ClassDataRepository? repository;

  const TeacherClassDetailPage({
    super.key,
    required this.classId,
    this.initialClassInfo,
    this.role = UserRole.guru,
    this.repository,
  });

  @override
  State<TeacherClassDetailPage> createState() => _TeacherClassDetailPageState();
}

class _TeacherClassDetailPageState extends State<TeacherClassDetailPage> {
  bool _isLoading = true;
  String? _errorMessage;
  MasterClassInfo? _detail;

  ClassDataRepository get _repo =>
      widget.repository ?? MasterDataRepositoryProvider.classRepository;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _repo.getClassDetailForTeacher(
        role: widget.role,
        classId: widget.classId,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Epic3Header(
              backText: 'Kembali',
              onBack: () => Navigator.of(context).maybePop(),
              title: 'Detail Kelas',
              subtitle: 'Informasi singkat kelas',
            ),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Epic3BottomNavBar(
        selectedIndex: 1,
        secondTabLabel: 'Kelas Saya',
        unreadNotificationCount: 1,
        onTabSelected: (idx) {
          if (idx == 1) {
            Navigator.of(context).maybePop();
          } else {
            Navigator.of(context).maybePop();
          }
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingStateView(message: 'Memuat detail kelas...');
    }

    if (_errorMessage != null) {
      return AppErrorStateView(
        message: _errorMessage!,
        onRetry: _loadDetail,
      );
    }

    final info = _detail ?? widget.initialClassInfo;
    if (info == null) {
      return const Epic3EmptyStateView(
        icon: Icons.home_outlined,
        title: 'Data kelas tidak ditemukan',
        subtitle: 'Informasi detail kelas tidak tersedia.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        ClassInfoCard(
          classInfo: info,
          showAcademicYearRow: true,
        ),
        const SizedBox(height: 16),
        const Epic3ReadOnlyBanner(
          text:
              'Informasi kelas bersifat lihat-saja. Perubahan data dilakukan melalui platform web.',
        ),
      ],
    );
  }
}
