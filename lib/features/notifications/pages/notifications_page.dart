import 'package:flutter/material.dart';

import '../../../core/constants/app_color.dart';
import '../../../core/constants/role.dart';
import '../../../core/widgets/epic3_master_widgets.dart';

class AppNotificationItem {
  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final String categoryLabel;
  final bool isUnread;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.categoryLabel,
    this.isUnread = false,
  });

  AppNotificationItem copyWith({bool? isUnread}) {
    return AppNotificationItem(
      id: id,
      title: title,
      message: message,
      timeLabel: timeLabel,
      categoryLabel: categoryLabel,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}

/// Halaman Notifikasi pada tab bawah ke-4 ("Notifikasi") sesuai Desain Epic 3.
/// Menggunakan header gelap `Epic3Header` dan ikon lonceng `ic_bell.png`.
class NotificationsPage extends StatefulWidget {
  final UserRole role;
  final bool isEmbedded;
  final ValueChanged<int>? onUnreadCountChanged;

  const NotificationsPage({
    super.key,
    required this.role,
    this.isEmbedded = false,
    this.onUnreadCountChanged,
  });

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late List<AppNotificationItem> _items;

  @override
  void initState() {
    super.initState();
    _items = _seedNotificationsForRole(widget.role);
  }

  @override
  void didUpdateWidget(covariant NotificationsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.role != widget.role) {
      _items = _seedNotificationsForRole(widget.role);
    }
  }

  List<AppNotificationItem> _seedNotificationsForRole(UserRole role) {
    switch (role) {
      case UserRole.waliKelas:
        return const [
          AppNotificationItem(
            id: 'notif-wk-1',
            title: 'Pengajuan Izin Baru — XI IPA 2',
            message:
                'Alya Nuraini mengajukan izin sakit untuk hari ini dan menunggu persetujuan Wali Kelas.',
            timeLabel: '10 menit lalu',
            categoryLabel: 'Perizinan Kelas',
            isUnread: true,
          ),
          AppNotificationItem(
            id: 'notif-wk-2',
            title: 'Peringatan Akumulasi Alpha',
            message:
                'Dimas Ardiansyah (XI IPA 2) telah mencapai 3 hari Alpha pada tahun ajaran 2026/2027.',
            timeLabel: '1 jam lalu',
            categoryLabel: 'Peringatan Alpha',
            isUnread: true,
          ),
          AppNotificationItem(
            id: 'notif-wk-3',
            title: 'Pembaruan Data Siswa Kelas XI IPA 2',
            message:
                'Daftar 32 siswa aktif kelas XI IPA 2 telah disinkronkan dari platform web.',
            timeLabel: 'Kemarin',
            categoryLabel: 'Master Data',
            isUnread: false,
          ),
        ];
      case UserRole.guruMataPelajaran:
      case UserRole.kurikulum:
        return const [
          AppNotificationItem(
            id: 'notif-gr-1',
            title: 'Pengingat Input Absensi Mengajar',
            message:
                'Jadwal Matematika Wajib di kelas XI IPA 2 telah dimulai. Silakan isi ceklis kehadiran siswa.',
            timeLabel: '15 menit lalu',
            categoryLabel: 'Jadwal Mengajar',
            isUnread: true,
          ),
          AppNotificationItem(
            id: 'notif-gr-2',
            title: 'Surat Dispensasi Siswa — XI IPA 2',
            message:
                'Siswa Inti XI IPA 2 mengunggah surat dispensasi kegiatan OSIS sebagai referensi absensi.',
            timeLabel: '2 jam lalu',
            categoryLabel: 'Referensi Surat',
            isUnread: true,
          ),
          AppNotificationItem(
            id: 'notif-gr-3',
            title: 'Penugasan Kelas & Mata Pelajaran Aktif',
            message:
                '6 kelas dan 5 mata pelajaran pada tahun ajaran 2026/2027 telah aktif di akun Anda.',
            timeLabel: 'Kemarin',
            categoryLabel: 'Master Data',
            isUnread: false,
          ),
        ];
      case UserRole.siswaInti:
      case UserRole.siswa:
        return const [
          AppNotificationItem(
            id: 'notif-sw-1',
            title: 'Pengajuan Izin Disetujui Wali Kelas',
            message:
                'Pengajuan izin Anda telah disetujui oleh Wali Kelas Ratna Wulandari, S.Pd.',
            timeLabel: '25 menit lalu',
            categoryLabel: 'Status Izin',
            isUnread: true,
          ),
          AppNotificationItem(
            id: 'notif-sw-2',
            title: 'Absensi Jam Pelajaran Ke-1 Tercatat',
            message:
                'Kehadiran Anda pada mata pelajaran Matematika Wajib tercatat sebagai Hadir.',
            timeLabel: '2 jam lalu',
            categoryLabel: 'Kehadiran',
            isUnread: false,
          ),
          AppNotificationItem(
            id: 'notif-sw-3',
            title: 'Informasi Kelas XI IPA 2',
            message:
                'Anda terdaftar di kelas XI IPA 2 pada tahun ajaran 2026/2027.',
            timeLabel: '2 hari lalu',
            categoryLabel: 'Kelas Saya',
            isUnread: false,
          ),
        ];
    }
  }

  int get _unreadCount => _items.where((e) => e.isUnread).length;

  void _markAllAsRead() {
    setState(() {
      _items = _items.map((e) => e.copyWith(isUnread: false)).toList();
    });
    widget.onUnreadCountChanged?.call(0);
  }

  void _markSingleAsRead(String id) {
    setState(() {
      _items = _items
          .map((e) => e.id == id ? e.copyWith(isUnread: false) : e)
          .toList();
    });
    widget.onUnreadCountChanged?.call(_unreadCount);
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

  @override
  Widget build(BuildContext context) {
    final unread = _unreadCount;

    final content = Column(
      children: [
        Epic3Header(
          roleBadgeText: _roleBadgeLabel,
          onBack: widget.isEmbedded
              ? null
              : (Navigator.of(context).canPop()
                  ? () => Navigator.of(context).pop()
                  : null),
          title: 'Notifikasi',
          subtitle: unread > 0
              ? '$unread pemberitahuan belum dibaca'
              : 'Semua pemberitahuan sudah dibaca',
          trailingAction: unread > 0
              ? InkWell(
                  onTap: _markAllAsRead,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.textWhite.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Tandai Dibaca',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                )
              : null,
        ),
        Expanded(
          child: _items.isEmpty
              ? const Epic3EmptyStateView(
                  icon: Icons.notifications_none_rounded,
                  assetIconPath: Epic3Assets.bell,
                  title: 'Belum ada notifikasi',
                  subtitle:
                      'Pemberitahuan terkait kelas, jadwal, dan kehadiran akan muncul di sini.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return _NotificationCard(
                      item: item,
                      onTap: () => _markSingleAsRead(item.id),
                    );
                  },
                ),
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
}

class _NotificationCard extends StatelessWidget {
  final AppNotificationItem item;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundWhite,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: item.isUnread
                  ? AppColors.brandSecondary.withValues(alpha: 0.45)
                  : AppColors.borderPrimary,
              width: item.isUnread ? 1.2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.backgroundPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      Epic3Assets.bell,
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.brandPrimary,
                        size: 20,
                      ),
                    ),
                    if (item.isUnread)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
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
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundPrimary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.categoryLabel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          item.timeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            item.isUnread ? FontWeight.w800 : FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
