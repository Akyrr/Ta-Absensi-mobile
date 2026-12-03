import 'package:flutter/material.dart';

import '../constants/app_color.dart';

/// Daftar path aset gambar & ikon asli dari Desain Epic 3 & 4.
class Epic3Assets {
  Epic3Assets._();

  static const String headerBg = 'assets/icons/epic3/header_bg.png';
  static const String classBadge = 'assets/icons/epic3/ic_class_badge.png';
  static const String people = 'assets/icons/epic3/ic_people.png';
  static const String book = 'assets/icons/epic3/ic_book.png';
  static const String building = 'assets/icons/epic3/ic_building.png';
  static const String bell = 'assets/icons/epic3/ic_bell.png';
}

/// Header melengkung gelap (#282333) sesuai referensi visual Desain Epic 3 & 4.
/// Menggunakan gambar latar `header_bg.png` beserta lingkaran dekoratifnya,
/// mendukung badge role (atau tombol "< Kembali"), judul utama, subjudul,
/// serta slot opsional di bagian bawah (Search Bar, Segmented Tab, atau spacer overlay).
class Epic3Header extends StatelessWidget {
  final String? roleBadgeText;
  final String? backText;
  final VoidCallback? onBack;
  final String title;
  final String? subtitle;
  final Widget? bottomChild;
  final Widget? trailingAction;

  const Epic3Header({
    super.key,
    this.roleBadgeText,
    this.backText,
    this.onBack,
    required this.title,
    this.subtitle,
    this.bottomChild,
    this.trailingAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                Epic3Assets.headerBg,
                fit: BoxFit.cover,
                alignment: Alignment.topRight,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            // Elemen lingkaran dekoratif lembut sesuai gambar desain
            Positioned(
              right: -28,
              top: -32,
              child: Container(
                width: 145,
                height: 145,
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.045),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 54,
              bottom: -24,
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.035),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (onBack != null)
                        InkWell(
                          onTap: onBack,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandSecondary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.chevron_left_rounded,
                                  size: 16,
                                  color: AppColors.textWhite,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  backText ?? 'Kembali',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (roleBadgeText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandSecondary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            roleBadgeText!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textWhite,
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      ?trailingAction,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textWhite,
                      letterSpacing: -0.2,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textWhite.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                  if (bottomChild != null) ...[
                    const SizedBox(height: 16),
                    bottomChild!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Segmented Tab ("Kelas" | "Mata Pelajaran") khusus tampilan Guru di Desain Epic 3.
class Epic3GuruSegmentedTabs extends StatelessWidget {
  final bool isClassSelected;
  final VoidCallback onSelectClass;
  final VoidCallback onSelectSubject;

  const Epic3GuruSegmentedTabs({
    super.key,
    required this.isClassSelected,
    required this.onSelectClass,
    required this.onSelectSubject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: const Key('epic3_tab_kelas'),
              onTap: onSelectClass,
              borderRadius: BorderRadius.circular(11),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isClassSelected
                      ? AppColors.brandPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  'Kelas',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isClassSelected
                        ? AppColors.textWhite
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              key: const Key('epic3_tab_mapel'),
              onTap: onSelectSubject,
              borderRadius: BorderRadius.circular(11),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: !isClassSelected
                      ? AppColors.brandPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  'Mata Pelajaran',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: !isClassSelected
                        ? AppColors.textWhite
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ilustrasi Empty State lingkaran ganda sesuai gambar Desain Epic 3 & 4.
class Epic3EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String? assetIconPath;
  final String title;
  final String subtitle;

  const Epic3EmptyStateView({
    super.key,
    required this.icon,
    this.assetIconPath,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 132,
              height: 132,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 124,
                    height: 124,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSecondary.withValues(
                        alpha: 0.7,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.borderPrimary,
                        width: 1.2,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 18,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.statusIzin.withValues(alpha: 0.28),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 22,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.brandTertiary.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brandPrimary.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: assetIconPath != null
                        ? Image.asset(
                            assetIconPath!,
                            width: 34,
                            height: 34,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              icon,
                              size: 34,
                              color: AppColors.brandSecondary,
                            ),
                          )
                        : Icon(
                            icon,
                            size: 34,
                            color: AppColors.brandSecondary,
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget ikon kotak kelas (`ic_class_badge.png`) sesuai gambar referensi Desain Epic 3.
class Epic3ClassBadgeIcon extends StatelessWidget {
  final double size;

  const Epic3ClassBadgeIcon({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        Epic3Assets.classBadge,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.brandPrimary,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Image.asset(
            Epic3Assets.building,
            width: size * 0.5,
            height: size * 0.5,
            color: AppColors.textWhite,
            errorBuilder: (_, _, _) => Icon(
              Icons.home_work_outlined,
              color: AppColors.textWhite,
              size: size * 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Lingkaran avatar inisial 2 huruf sesuai desain kartu Siswa & Teman Sekelas.
class Epic3InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;

  const Epic3InitialsAvatar({super.key, required this.name, this.size = 38});

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length.clamp(1, 2))
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.backgroundPrimary,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Banner informasi lihat-saja di bagian bawah Detail Kelas / Detail Jadwal.
class Epic3ReadOnlyBanner extends StatelessWidget {
  final String text;

  const Epic3ReadOnlyBanner({
    super.key,
    this.text =
        'Informasi kelas bersifat lihat-saja. Perubahan data dilakukan melalui platform web.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.statusSakitBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.statusSakit.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.statusSakit,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Navigation Bar 5-tab sesuai gambar referensi Desain Epic 3 & 4:
/// 1. Beranda
/// 2. Siswa Kelas (Wali Kelas) atau Kelas Saya (Siswa, Siswa Inti, Guru)
/// 3. Jadwal
/// 4. Notifikasi (ikon lonceng `ic_bell.png` + titik merah notifikasi)
/// 5. Profil
class Epic3BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final String secondTabLabel;
  final int unreadNotificationCount;
  final ValueChanged<int> onTabSelected;

  const Epic3BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.secondTabLabel,
    this.unreadNotificationCount = 1,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                label: 'Beranda',
                iconWidget: Icon(
                  selectedIndex == 0
                      ? Icons.home_rounded
                      : Icons.home_outlined,
                  size: 22,
                  color: selectedIndex == 0
                      ? AppColors.brandPrimary
                      : AppColors.textTertiary,
                ),
              ),
              _buildNavItem(
                index: 1,
                label: secondTabLabel,
                iconWidget: selectedIndex == 1
                    ? const Icon(
                        Icons.people_alt_rounded,
                        size: 22,
                        color: AppColors.brandPrimary,
                      )
                    : Image.asset(
                        Epic3Assets.people,
                        width: 22,
                        height: 22,
                        color: AppColors.textTertiary,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.people_outline_rounded,
                          size: 22,
                          color: AppColors.textTertiary,
                        ),
                      ),
              ),
              _buildNavItem(
                index: 2,
                label: 'Jadwal',
                iconWidget: Icon(
                  selectedIndex == 2
                      ? Icons.calendar_month_rounded
                      : Icons.calendar_today_outlined,
                  size: 20,
                  color: selectedIndex == 2
                      ? AppColors.brandPrimary
                      : AppColors.textTertiary,
                ),
              ),
              _buildNavItem(
                index: 3,
                label: 'Notifikasi',
                iconWidget: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      Epic3Assets.bell,
                      width: 21,
                      height: 21,
                      color: selectedIndex == 3
                          ? AppColors.brandPrimary
                          : AppColors.textTertiary,
                      errorBuilder: (_, _, _) => Icon(
                        selectedIndex == 3
                            ? Icons.notifications_rounded
                            : Icons.notifications_none_rounded,
                        size: 22,
                        color: selectedIndex == 3
                            ? AppColors.brandPrimary
                            : AppColors.textTertiary,
                      ),
                    ),
                    if (unreadNotificationCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          key: const Key('epic3_nav_notif_dot'),
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.statusAlpha,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _buildNavItem(
                index: 4,
                label: 'Profil',
                iconWidget: Icon(
                  selectedIndex == 4
                      ? Icons.person_rounded
                      : Icons.person_outline_rounded,
                  size: 22,
                  color: selectedIndex == 4
                      ? AppColors.brandPrimary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required Widget iconWidget,
  }) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: InkWell(
        key: Key('epic3_bottom_nav_$index'),
        onTap: () => onTabSelected(index),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.backgroundPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: iconWidget,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.brandPrimary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
