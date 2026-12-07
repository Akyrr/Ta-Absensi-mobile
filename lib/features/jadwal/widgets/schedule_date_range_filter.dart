import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../utils/schedule_date_utils.dart';

/// Filter tanggal jadwal (sesuai mockup Desain Epic 4):
/// - Baris judul "< Senin, 30 November 2026 >" + pill "Hari ini"/"Kembali ke hari ini".
/// - Strip 7 hari (Sen–Min) dengan titik penanda hari yang memiliki jadwal.
/// - Ketuk judul/ikon kalender untuk memilih RENTANG tanggal (date range picker).
///
/// Widget ini stateless/terkontrol; seluruh state dikelola oleh pemanggil.
class ScheduleDateRangeFilter extends StatelessWidget {
  /// Tinggi tetap kartu agar bisa ditumpuk rapi di atas header.
  static const double cardHeight = 152;
  static const String invalidRangeMessage = 'Rentang tanggal tidak valid';

  final DateTime today;
  final DateTime selectedDay;
  final bool isRangeMode;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final Set<DateTime> daysWithSchedules;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback onBackToToday;
  final VoidCallback onPickRange;

  const ScheduleDateRangeFilter({
    super.key,
    required this.today,
    required this.selectedDay,
    required this.isRangeMode,
    required this.rangeStart,
    required this.rangeEnd,
    this.daysWithSchedules = const {},
    required this.onPrevious,
    required this.onNext,
    required this.onSelectDay,
    required this.onBackToToday,
    required this.onPickRange,
  });

  bool get _isOnToday =>
      !isRangeMode && ScheduleDateUtils.isSameDay(selectedDay, today);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: cardHeight,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderPrimary),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              if (!isRangeMode)
                _chevron(Icons.chevron_left_rounded, onPrevious,
                    const Key('schedule_prev_day'))
              else
                const SizedBox(width: 32),
              Expanded(
                child: Column(
                  children: [
                    InkWell(
                      key: const Key('schedule_pick_range'),
                      onTap: onPickRange,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                isRangeMode
                                    ? '${ScheduleDateUtils.shortDate(rangeStart)} — ${ScheduleDateUtils.shortDate(rangeEnd)}'
                                    : ScheduleDateUtils.fullDate(selectedDay),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    _todayPill(),
                  ],
                ),
              ),
              if (!isRangeMode)
                _chevron(Icons.chevron_right_rounded, onNext,
                    const Key('schedule_next_day'))
              else
                const SizedBox(width: 32),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: isRangeMode ? _rangeSummary() : _weekStrip(),
          ),
        ],
      ),
    );
  }

  Widget _chevron(IconData icon, VoidCallback onTap, Key key) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 32,
        height: 32,
        child: Icon(icon, color: AppColors.textPrimary, size: 22),
      ),
    );
  }

  Widget _todayPill() {
    if (_isOnToday) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.statusHadirBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Hari ini',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: AppColors.statusHadir,
          ),
        ),
      );
    }
    return InkWell(
      key: const Key('schedule_back_to_today'),
      onTap: onBackToToday,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.backgroundPrimary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderPrimary),
        ),
        child: const Text(
          'Kembali ke hari ini',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _weekStrip() {
    final weekStart = ScheduleDateUtils.startOfWeek(selectedDay);
    return Row(
      children: List.generate(7, (i) {
        final day = ScheduleDateUtils.addDays(weekStart, i);
        final isSelected = ScheduleDateUtils.isSameDay(day, selectedDay);
        final hasSchedule = daysWithSchedules
            .any((d) => ScheduleDateUtils.isSameDay(d, day));
        return Expanded(
          child: InkWell(
            key: Key('schedule_day_${ScheduleDateUtils.apiDate(day)}'),
            onTap: () => onSelectDay(day),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ScheduleDateUtils.shortDayName(day),
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.textWhite.withValues(alpha: 0.85)
                          : AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? AppColors.textWhite
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: hasSchedule
                          ? (isSelected
                              ? AppColors.textWhite
                              : AppColors.brandTertiary)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _rangeSummary() {
    final isValid = ScheduleDateUtils.isValidRange(rangeStart, rangeEnd);
    final days = isValid ? ScheduleDateUtils.dayCount(rangeStart, rangeEnd) : 0;
    return InkWell(
      onTap: onPickRange,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isValid ? AppColors.borderPrimary : AppColors.statusError,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.date_range_rounded,
              size: 20,
              color: isValid ? AppColors.brandSecondary : AppColors.statusError,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '[ ${ScheduleDateUtils.longDate(rangeStart)} ] — [ ${ScheduleDateUtils.longDate(rangeEnd)} ]',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isValid
                        ? 'Rentang $days hari • ketuk untuk mengubah rentang'
                        : invalidRangeMessage,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isValid
                          ? AppColors.textTertiary
                          : AppColors.statusError,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pesan validasi yang ditampilkan di bawah filter tanggal.
class ScheduleRangeValidationMessage extends StatelessWidget {
  final String message;

  const ScheduleRangeValidationMessage({
    super.key,
    this.message = ScheduleDateRangeFilter.invalidRangeMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('schedule_invalid_range_banner'),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 15,
            color: AppColors.statusError,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.statusError,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet pemilihan Tanggal Mulai & Tanggal Akhir untuk filter rentang
/// tanggal dengan validasi: tanggal akhir tidak boleh lebih awal dari
/// tanggal mulai ("Rentang tanggal tidak valid").
Future<DateTimeRange?> showScheduleDateRangeModal({
  required BuildContext context,
  required DateTime initialStart,
  required DateTime initialEnd,
  required DateTime today,
}) {
  return showModalBottomSheet<DateTimeRange>(
    context: context,
    backgroundColor: AppColors.backgroundWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ScheduleRangePickerSheet(
      initialStart: initialStart,
      initialEnd: initialEnd,
      today: today,
    ),
  );
}

class _ScheduleRangePickerSheet extends StatefulWidget {
  final DateTime initialStart;
  final DateTime initialEnd;
  final DateTime today;

  const _ScheduleRangePickerSheet({
    required this.initialStart,
    required this.initialEnd,
    required this.today,
  });

  @override
  State<_ScheduleRangePickerSheet> createState() =>
      _ScheduleRangePickerSheetState();
}

class _ScheduleRangePickerSheetState extends State<_ScheduleRangePickerSheet> {
  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    _start = ScheduleDateUtils.dateOnly(widget.initialStart);
    _end = ScheduleDateUtils.dateOnly(widget.initialEnd);
  }

  bool get _isValid => ScheduleDateUtils.isValidRange(_start, _end);

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(widget.today.year - 1, 1, 1),
      lastDate: DateTime(widget.today.year + 2, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = ScheduleDateUtils.dateOnly(picked);
      } else {
        _end = ScheduleDateUtils.dateOnly(picked);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Filter Rentang Tanggal',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih tanggal mulai dan tanggal akhir untuk melihat daftar jadwal.',
              style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _dateBox(
                    key: const Key('range_start_button'),
                    label: 'Tanggal Mulai',
                    date: _start,
                    onTap: () => _pickDate(isStart: true),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '—',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                Expanded(
                  child: _dateBox(
                    key: const Key('range_end_button'),
                    label: 'Tanggal Akhir',
                    date: _end,
                    onTap: () => _pickDate(isStart: false),
                  ),
                ),
              ],
            ),
            if (!_isValid) ...[
              const SizedBox(height: 10),
              const Text(
                ScheduleDateRangeFilter.invalidRangeMessage,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.statusError,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Minggu Ini'),
                  onPressed: () {
                    setState(() {
                      _start = ScheduleDateUtils.startOfWeek(widget.today);
                      _end = ScheduleDateUtils.endOfWeek(widget.today);
                    });
                  },
                ),
                ActionChip(
                  label: const Text('14 Hari'),
                  onPressed: () {
                    setState(() {
                      _start = ScheduleDateUtils.dateOnly(widget.today);
                      _end = ScheduleDateUtils.addDays(widget.today, 13);
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                key: const Key('apply_range_button'),
                onPressed: _isValid
                    ? () => Navigator.of(context).pop(
                          DateTimeRange(start: _start, end: _end),
                        )
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  disabledBackgroundColor: AppColors.textDisabled,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Terapkan Rentang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateBox({
    required Key key,
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isValid ? AppColors.borderPrimary : AppColors.statusError,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ScheduleDateUtils.shortDate(date),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
