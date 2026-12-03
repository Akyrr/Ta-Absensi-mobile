import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/app_state_views.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../../master_data/data/master_data_repository_provider.dart';
import '../models/master_subject_model.dart';
import '../repositories/subject_data_repository.dart';
import '../widgets/subject_list_card.dart';

/// Halaman F3.4 — Mata Pelajaran Saya (Khusus Guru Mata Pelajaran, Lihat-Saja).
/// Mengikuti persis gambar referensi Desain Epic 3:
/// - `desain_mata_pelajaran_saya_guru_412...` (5 mata pelajaran yang Anda ampu)
/// - `desain_empty_mata_pelajaran_guru_41...` ("Belum ada mata pelajaran yang diampu")
class MySubjectsPage extends StatefulWidget {
  final UserRole role;
  final SubjectDataRepository? repository;
  final bool isEmbedded;
  final VoidCallback? onSwitchToClassTab;

  const MySubjectsPage({
    super.key,
    this.role = UserRole.guru,
    this.repository,
    this.isEmbedded = false,
    this.onSwitchToClassTab,
  });

  @override
  State<MySubjectsPage> createState() => _MySubjectsPageState();
}

class _MySubjectsPageState extends State<MySubjectsPage> {
  bool _isLoading = true;
  String? _errorMessage;
  List<MasterSubjectItem> _subjects = const [];

  SubjectDataRepository get _repo =>
      widget.repository ?? MasterDataRepositoryProvider.subjectRepository;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await _repo.getMySubjects(role: widget.role);
      if (!mounted) return;
      setState(() {
        _subjects = list;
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

  void _handleSwitchToClass() {
    if (widget.onSwitchToClassTab != null) {
      widget.onSwitchToClassTab!();
      return;
    }
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/my-class');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Guard hak akses: Hanya Guru Mata Pelajaran yang diizinkan mengakses F3.4
    if (!RoleAccessHelper.canViewMySubjects(widget.role)) {
      final forbiddenBody = const AppErrorStateView(
        message:
            'Halaman Mata Pelajaran Saya hanya tersedia untuk Guru Mata Pelajaran.',
      );
      if (widget.isEmbedded) return forbiddenBody;
      return Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        body: SafeArea(child: forbiddenBody),
      );
    }

    final subtitleText = _isLoading || _errorMessage != null
        ? 'Memuat mata pelajaran...'
        : (_subjects.isEmpty
            ? '0 mata pelajaran'
            : '${_subjects.length} mata pelajaran yang Anda ampu');

    final content = Column(
      children: [
        Epic3Header(
          roleBadgeText: 'Guru Mata Pelajaran',
          onBack: widget.isEmbedded
              ? null
              : (Navigator.of(context).canPop()
                  ? () => Navigator.of(context).pop()
                  : null),
          title: 'Mata Pelajaran Saya',
          subtitle: subtitleText,
          bottomChild: Epic3GuruSegmentedTabs(
            isClassSelected: false,
            onSelectClass: _handleSwitchToClass,
            onSelectSubject: () {},
          ),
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
      return const AppLoadingStateView(message: 'Memuat mata pelajaran...');
    }

    if (_errorMessage != null) {
      return AppErrorStateView(
        message: _errorMessage!,
        onRetry: _loadSubjects,
      );
    }

    if (_subjects.isEmpty) {
      return const Epic3EmptyStateView(
        icon: Icons.menu_book_outlined,
        assetIconPath: Epic3Assets.book,
        title: 'Belum ada mata pelajaran yang diampu',
        subtitle:
            'Mata pelajaran akan tampil setelah ditetapkan sebagai tugas mengajar Anda.',
      );
    }

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _loadSubjects,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        itemCount: _subjects.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return SubjectListCard(subject: _subjects[index]);
        },
      ),
    );
  }
}
