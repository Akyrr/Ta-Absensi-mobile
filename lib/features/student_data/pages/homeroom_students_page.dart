import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../../master_data/data/master_data_repository_provider.dart';
import '../models/master_student_model.dart';
import '../repositories/student_data_repository.dart';
import '../widgets/student_list_card.dart';

/// Halaman F3.1 — Siswa Kelas Saya (Khusus Role Wali Kelas, Lihat-Saja).
/// Mengikuti persis gambar referensi Desain Epic 3:
/// - `desain_siswa_kelas_412x917_revisi 1` (daftar 32 siswa + pencarian nama/NISN)
/// - `desain_empty_siswa_kelas_wali_kelas` ("Belum ada siswa di kelas ini")
/// - `mobile_wali_kelas_editable 1` ("Anda belum ditugaskan sebagai wali kelas")
class HomeroomStudentsPage extends StatefulWidget {
  final UserRole role;
  final StudentDataRepository? repository;
  final bool isEmbedded;

  const HomeroomStudentsPage({
    super.key,
    this.role = UserRole.waliKelas,
    this.repository,
    this.isEmbedded = false,
  });

  @override
  State<HomeroomStudentsPage> createState() => _HomeroomStudentsPageState();
}

class _HomeroomStudentsPageState extends State<HomeroomStudentsPage> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  HomeroomStudentsResult? _result;
  String _searchQuery = '';

  StudentDataRepository get _repo =>
      widget.repository ?? MasterDataRepositoryProvider.studentRepository;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents({String? query}) async {
    final activeQuery = query ?? _searchQuery;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await _repo.getHomeroomStudents(
        role: widget.role,
        searchQuery: activeQuery,
      );
      if (!mounted) return;
      setState(() {
        _result = res;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data. Coba lagi.';
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _loadStudents(query: value);
  }

  @override
  Widget build(BuildContext context) {
    // Guard hak akses: Hanya Wali Kelas yang diizinkan mengakses F3.1
    if (!RoleAccessHelper.canViewHomeroomStudents(widget.role)) {
      final forbiddenBody = const AppErrorStateView(
        message: 'Halaman Siswa Kelas Saya hanya tersedia untuk Wali Kelas.',
      );
      if (widget.isEmbedded) return forbiddenBody;
      return Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: SafeArea(child: forbiddenBody),
      );
    }

    final isAssigned = _result?.isAssignedHomeroom ?? true;
    final className = _result?.className ?? 'XI IPA 2';
    final totalCount = _result?.totalStudentsInClass ?? 0;

    final showSubtitleAndSearch =
        !_isLoading && _errorMessage == null && isAssigned;

    final content = Column(
      children: [
        Epic3Header(
          roleBadgeText: 'Wali Kelas',
          onBack: widget.isEmbedded
              ? null
              : (Navigator.of(context).canPop()
                  ? () => Navigator.of(context).pop()
                  : null),
          title: 'Siswa Kelas Saya',
          subtitle: showSubtitleAndSearch
              ? '$className • $totalCount siswa'
              : null,
          bottomChild: showSubtitleAndSearch ? _buildSearchField() : null,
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

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        key: const Key('f31_search_input'),
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Cari nama atau NISN...',
          hintStyle: const TextStyle(
            fontSize: 13,
            color: AppColors.textTertiary,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textTertiary,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textTertiary,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoadingStateView(message: 'Memuat data siswa...');
    }

    if (_errorMessage != null) {
      return AppErrorStateView(
        message: _errorMessage!,
        onRetry: () => _loadStudents(),
      );
    }

    final result = _result;
    if (result == null || !result.isAssignedHomeroom) {
      return const Epic3EmptyStateView(
        icon: Icons.domain_outlined,
        assetIconPath: Epic3Assets.building,
        title: 'Anda belum ditugaskan sebagai wali kelas',
        subtitle:
            'Daftar siswa akan tampil setelah Anda ditetapkan sebagai wali kelas.',
      );
    }

    if (result.totalStudentsInClass == 0) {
      return const Epic3EmptyStateView(
        icon: Icons.people_outline_rounded,
        assetIconPath: Epic3Assets.people,
        title: 'Belum ada siswa di kelas ini',
        subtitle:
            'Data siswa akan muncul setelah ditambahkan melalui platform web.',
      );
    }

    if (result.students.isEmpty && _searchQuery.trim().isNotEmpty) {
      return Epic3EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'Siswa tidak ditemukan',
        subtitle:
            'Tidak ada siswa dengan nama atau NISN "${_searchQuery.trim()}".',
      );
    }

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: () => _loadStudents(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Siswa',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${result.students.length} siswa',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...result.students.map(
            (student) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: StudentListCard(student: student),
            ),
          ),
        ],
      ),
    );
  }
}
