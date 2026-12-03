import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';

/// Skeleton loading jadwal (sesuai mockup desain_loading_jadwal_siswa).
class ScheduleLoadingState extends StatefulWidget {
  final int itemCount;

  const ScheduleLoadingState({super.key, this.itemCount = 4});

  @override
  State<ScheduleLoadingState> createState() => _ScheduleLoadingStateState();
}

class _ScheduleLoadingStateState extends State<ScheduleLoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bar(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.borderPrimary.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(6),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      key: const Key('schedule_loading_state'),
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        itemCount: widget.itemCount,
        itemBuilder: (_, _) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 50,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 14),
                    _bar(30, 9),
                    const SizedBox(height: 6),
                    _bar(22, 7),
                  ],
                ),
              ),
              Container(
                width: 1.4,
                height: 76,
                margin: const EdgeInsets.only(right: 14),
                color: AppColors.borderPrimary,
              ),
              Expanded(
                child: Container(
                  height: 70,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundWhite.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderPrimary),
                  ),
                  child: Row(
                    children: [
                      _bar(28, 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _bar(double.infinity, 10),
                            const SizedBox(height: 8),
                            _bar(90, 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
