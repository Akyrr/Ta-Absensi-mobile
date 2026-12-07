import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/epic3_master_widgets.dart';
import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../utils/schedule_date_utils.dart';
import 'schedule_card.dart';
import 'schedule_date_range_filter.dart';
import 'schedule_empty_state.dart';
import 'schedule_error_state.dart';
import 'schedule_loading_state.dart';

/// Kerangka halaman Lihat Jadwal (F4.3) yang dipakai ulang oleh seluruh variasi
/// role (FE 1: Siswa, Siswa Inti; FE 2: Guru, Wali Kelas) agar header melengkung,
/// kartu kalender mengambang, filter rentang tanggal, validasi, loading, empty,
/// error, dan daftar kartu per hari 100% seragam.
class ScheduleListScaffold extends StatefulWidget {
  final UserRole role;
  final String roleBadgeText;
  final String pageTitle;
  final ScheduleInfoMode infoMode;
  final String noRelationSubtitle;
  final String noRelationTitle;
  final String noRelationDescription;
  final IconData noRelationIcon;
  final String? noRelationAssetIcon;
  final ScheduleRepository? repository;
  final DateTime? initialDate;
  final DateTime? initialRangeStart;
  final DateTime? initialRangeEnd;
  final ValueChanged<ScheduleItem> onTapSchedule;
  final VoidCallback? onBack;

  const ScheduleListScaffold({
    super.key,
    required this.role,
    required this.roleBadgeText,
    required this.pageTitle,
    required this.infoMode,
    required this.noRelationSubtitle,
    required this.noRelationTitle,
    required this.noRelationDescription,
    required this.noRelationIcon,
    this.noRelationAssetIcon,
    this.repository,
    this.initialDate,
    this.initialRangeStart,
    this.initialRangeEnd,
    required this.onTapSchedule,
    this.onBack,
  });

  @override
  State<ScheduleListScaffold> createState() => _ScheduleListScaffoldState();
}

class _ScheduleListScaffoldState extends State<ScheduleListScaffold> {
  late DateTime _today;
  late DateTime _selectedDay;
  late bool _isRangeMode;
  late DateTime _rangeStart;
  late DateTime _rangeEnd;

  bool _isLoading = true;
  bool _hasNoRelation = false;
  bool _hasInvalidRange = false;
  String? _errorMessage;
  ScheduleQueryResult? _result;
  int _activeRequestToken = 0;

  ScheduleRepository get _repo =>
      widget.repository ?? ScheduleRepositoryProvider.instance;

  @override
  void initState() {
    super.initState();
    _today = ScheduleDateUtils.dateOnly(widget.initialDate ?? DateTime.now());
    _selectedDay = _today;
    if (widget.initialRangeStart != null && widget.initialRangeEnd != null) {
      _isRangeMode = true;
      _rangeStart = ScheduleDateUtils.dateOnly(widget.initialRangeStart!);
      _rangeEnd = ScheduleDateUtils.dateOnly(widget.initialRangeEnd!);
    } else {
      _isRangeMode = false;
      _rangeStart = ScheduleDateUtils.startOfWeek(_selectedDay);
      _rangeEnd = ScheduleDateUtils.endOfWeek(_selectedDay);
    }
    _fetchSchedules();
  }

  @override
  void didUpdateWidget(covariant ScheduleListScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role ||
        oldWidget.repository != widget.repository) {
      _fetchSchedules();
    }
  }

  DateTime get _queryFrom =>
      _isRangeMode ? _rangeStart : ScheduleDateUtils.startOfWeek(_selectedDay);

  DateTime get _queryTo =>
      _isRangeMode ? _rangeEnd : ScheduleDateUtils.endOfWeek(_selectedDay);

  Future<void> _fetchSchedules() async {
    final from = _queryFrom;
    final to = _queryTo;

    if (!ScheduleDateUtils.isValidRange(from, to)) {
      setState(() {
        _isLoading = false;
        _hasInvalidRange = true;
        _errorMessage = null;
        _hasNoRelation = false;
        _result = null;
      });
      return;
    }

    final token = ++_activeRequestToken;
    setState(() {
      _isLoading = true;
      _hasInvalidRange = false;
      _errorMessage = null;
      _hasNoRelation = false;
      // Kosongkan hasil lama agar tidak tampil seolah sesuai filter baru.
      _result = null;
    });

    try {
      final res = await _repo.getSchedules(
        role: widget.role,
        dateFrom: from,
        dateTo: to,
      );
      if (!mounted || token != _activeRequestToken) return;
      setState(() {
        _result = res;
        _isLoading = false;
      });
    } on ScheduleNoRelationException {
      if (!mounted || token != _activeRequestToken) return;
      setState(() {
        _hasNoRelation = true;
        _isLoading = false;
      });
    } on ScheduleInvalidRangeException {
      if (!mounted || token != _activeRequestToken) return;
      setState(() {
        _hasInvalidRange = true;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || token != _activeRequestToken) return;
      setState(() {
        _errorMessage = ScheduleErrorState.defaultMessage;
        _isLoading = false;
      });
    }
  }

  void _selectDay(DateTime day) {
    final normalized = ScheduleDateUtils.dateOnly(day);
    final currentWeekStart = ScheduleDateUtils.startOfWeek(_selectedDay);
    final nextWeekStart = ScheduleDateUtils.startOfWeek(normalized);
    final changedWeek = !ScheduleDateUtils.isSameDay(
      currentWeekStart,
      nextWeekStart,
    );

    setState(() {
      _isRangeMode = false;
      _selectedDay = normalized;
    });

    if (changedWeek || _result == null || _errorMessage != null) {
      _fetchSchedules();
    }
  }

  void _backToToday() {
    final needRefetch = _isRangeMode ||
        !ScheduleDateUtils.isSameDay(
          ScheduleDateUtils.startOfWeek(_selectedDay),
          ScheduleDateUtils.startOfWeek(_today),
        ) ||
        _result == null;
    setState(() {
      _isRangeMode = false;
      _selectedDay = _today;
      _rangeStart = ScheduleDateUtils.startOfWeek(_today);
      _rangeEnd = ScheduleDateUtils.endOfWeek(_today);
    });
    if (needRefetch) {
      _fetchSchedules();
    }
  }

  Future<void> _openRangePicker() async {
    final picked = await showScheduleDateRangeModal(
      context: context,
      initialStart: _isRangeMode ? _rangeStart : _selectedDay,
      initialEnd:
          _isRangeMode ? _rangeEnd : ScheduleDateUtils.addDays(_selectedDay, 6),
      today: _today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _isRangeMode = true;
      _rangeStart = ScheduleDateUtils.dateOnly(picked.start);
      _rangeEnd = ScheduleDateUtils.dateOnly(picked.end);
    });
    _fetchSchedules();
  }

  String _headerSubtitle() {
    if (_hasNoRelation) return widget.noRelationSubtitle;
    if (_hasInvalidRange) return 'Periksa rentang tanggal';
    final res = _result;
    final scope = res?.scopeLabel;
    if (_isRangeMode) {
      final total = res?.items.length ?? 0;
      if (scope != null && scope.isNotEmpty) {
        return '$scope • $total jadwal pada rentang terpilih';
      }
      return '$total jadwal pada rentang terpilih';
    }
    final dayCount = res?.itemsOn(_selectedDay).length ?? 0;
    if (_isLoading && res == null) {
      return scope != null && scope.isNotEmpty
          ? '$scope • Memuat jadwal...'
          : 'Memuat jadwal...';
    }
    if (scope != null && scope.isNotEmpty) {
      return '$scope • $dayCount jadwal hari ini';
    }
    return '$dayCount jadwal hari ini';
  }

  @override
  Widget build(BuildContext context) {
    if (_hasNoRelation && !_isLoading) {
      return Column(
        children: [
          Epic3Header(
            roleBadgeText: widget.roleBadgeText,
            onBack: widget.onBack,
            title: widget.pageTitle,
            subtitle: widget.noRelationSubtitle,
          ),
          Expanded(
            child: ScheduleEmptyState(
              icon: widget.noRelationIcon,
              assetIconPath: widget.noRelationAssetIcon,
              title: widget.noRelationTitle,
              subtitle: widget.noRelationDescription,
            ),
          ),
        ],
      );
    }

    const headerVisibleHeight = 104.0;
    const cardOverlap = 52.0;
    final daysWithSchedules = _result?.items
            .map((e) => ScheduleDateUtils.dateOnly(e.date))
            .toSet() ??
        const <DateTime>{};

    return ColoredBox(
      color: AppColors.backgroundPrimary,
      child: Column(
        children: [
          SizedBox(
            height: headerVisibleHeight +
                (ScheduleDateRangeFilter.cardHeight - cardOverlap),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Epic3Header(
                  roleBadgeText: widget.roleBadgeText,
                  onBack: widget.onBack,
                  title: widget.pageTitle,
                  subtitle: _headerSubtitle(),
                  bottomChild: const SizedBox(height: cardOverlap - 8),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  top: headerVisibleHeight - 10,
                  child: ScheduleDateRangeFilter(
                    today: _today,
                    selectedDay: _selectedDay,
                    isRangeMode: _isRangeMode,
                    rangeStart: _rangeStart,
                    rangeEnd: _rangeEnd,
                    daysWithSchedules: daysWithSchedules,
                    onPrevious: () =>
                        _selectDay(ScheduleDateUtils.addDays(_selectedDay, -1)),
                    onNext: () =>
                        _selectDay(ScheduleDateUtils.addDays(_selectedDay, 1)),
                    onSelectDay: _selectDay,
                    onBackToToday: _backToToday,
                    onPickRange: _openRangePicker,
                  ),
                ),
              ],
            ),
          ),
          if (_hasInvalidRange) const ScheduleRangeValidationMessage(),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: _isRangeMode
                  ? null
                  : (details) {
                      final v = details.primaryVelocity ?? 0;
                      if (v < -250) {
                        _selectDay(ScheduleDateUtils.addDays(_selectedDay, 1));
                      } else if (v > 250) {
                        _selectDay(ScheduleDateUtils.addDays(_selectedDay, -1));
                      }
                    },
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const ScheduleLoadingState();
    }

    if (_hasInvalidRange) {
      return const ScheduleEmptyState.range();
    }

    if (_errorMessage != null) {
      return ScheduleErrorState(
        message: _errorMessage!,
        onRetry: _fetchSchedules,
      );
    }

    final res = _result;
    if (_isRangeMode) {
      final grouped = res?.groupedByDate() ?? const <DateTime, List<ScheduleItem>>{};
      if (grouped.isEmpty) {
        return const ScheduleEmptyState.range();
      }
      final dates = grouped.keys.toList()..sort();
      return RefreshIndicator(
        color: AppColors.brandPrimary,
        onRefresh: _fetchSchedules,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            for (final date in dates) ...[
              ScheduleDaySectionHeader(
                label: ScheduleDateUtils.sectionHeader(date),
                count: grouped[date]!.length,
              ),
              ...List.generate(grouped[date]!.length, (idx) {
                final list = grouped[date]!;
                final item = list[idx];
                return ScheduleCard(
                  schedule: item,
                  infoMode: widget.infoMode,
                  isFirst: idx == 0,
                  isLast: idx == list.length - 1,
                  onTap: () => widget.onTapSchedule(item),
                );
              }),
              const SizedBox(height: 6),
            ],
          ],
        ),
      );
    }

    final dayItems = res?.itemsOn(_selectedDay) ?? const <ScheduleItem>[];
    if (dayItems.isEmpty) {
      return RefreshIndicator(
        color: AppColors.brandPrimary,
        onRefresh: _fetchSchedules,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 16),
            ScheduleEmptyState.day(),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.brandPrimary,
      onRefresh: _fetchSchedules,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        itemCount: dayItems.length,
        itemBuilder: (context, index) {
          final item = dayItems[index];
          return ScheduleCard(
            schedule: item,
            infoMode: widget.infoMode,
            isFirst: index == 0,
            isLast: index == dayItems.length - 1,
            onTap: () => widget.onTapSchedule(item),
          );
        },
      ),
    );
  }
}
