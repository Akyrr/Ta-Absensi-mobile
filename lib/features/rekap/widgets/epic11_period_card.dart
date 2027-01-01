import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/report_models.dart';

class Epic11PeriodCard extends StatelessWidget {
  final ReportPeriodPreset selectedPreset;
  final String dateRangeText;
  final bool isPlaceholderText;
  final String? errorMessage;
  final ValueChanged<ReportPeriodPreset> onSelectPreset;
  final VoidCallback onTapDateRange;

  const Epic11PeriodCard({
    super.key,
    required this.selectedPreset,
    required this.dateRangeText,
    required this.isPlaceholderText,
    this.errorMessage,
    required this.onSelectPreset,
    required this.onTapDateRange,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorMessage != null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderCard, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 preset buttons: Minggu ini | Bulan ini | Semester ini | Kustom
          Row(
            children: [
              for (int i = 0; i < ReportPeriodPreset.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _PeriodPresetButton(
                    label: ReportPeriodPreset.values[i].label,
                    selected: selectedPreset == ReportPeriodPreset.values[i],
                    onTap: () => onSelectPreset(ReportPeriodPreset.values[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          // Date range selector field
          Material(
            color: AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onTapDateRange,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasError
                        ? AppColors.borderError
                        : AppColors.borderCard,
                    width: hasError ? 1.4 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: hasError
                          ? AppColors.textSecondary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        dateRangeText,
                        style: TextStyle(
                          color: isPlaceholderText
                              ? AppColors.textTertiary
                              : AppColors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: AppColors.statusError,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      color: AppColors.statusError,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodPresetButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodPresetButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.brandPrimary : AppColors.backgroundWhite,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? null
                : Border.all(color: AppColors.borderCard, width: 1),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? AppColors.textWhite : AppColors.textPrimary,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}
