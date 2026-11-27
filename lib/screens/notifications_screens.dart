import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class NotificationsScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const NotificationsScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Notifikasi',
              onBack: () => onNavigate('home'),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: MockData.notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final notif = MockData.notifications[index];
                  return GestureDetector(
                    onTap: () => onNavigate('notificationDetail'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: notif.isRead
                              ? palette.muted.withValues(alpha: 0.15)
                              : palette.primary.withValues(alpha: 0.35),
                          width: notif.isRead ? 1 : 1.5,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: palette.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: VetIcon(
                              name: notif.category == 'Booking'
                                  ? VetIconName.calendar
                                  : (notif.category == 'Kesehatan'
                                      ? VetIconName.medicine
                                      : VetIconName.card),
                              size: 20,
                              color: palette.primary,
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
                                    CustomBadge(
                                      text: notif.category,
                                      tone: notif.category == 'Booking'
                                          ? 'sage'
                                          : (notif.category == 'Kesehatan' ? 'orange' : 'lavender'),
                                    ),
                                    Text(notif.time, style: TextStyle(fontSize: 11, color: palette.muted)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  notif.title,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: notif.isRead ? FontWeight.w700 : FontWeight.w900,
                                    color: palette.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  notif.body,
                                  style: TextStyle(fontSize: 12.5, color: palette.muted, height: 1.3),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationDetailScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const NotificationDetailScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final notif = MockData.notifications[0];

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Pemberitahuan',
                onBack: () => onNavigate('notifications'),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const CustomBadge(text: 'Booking Kunjungan', tone: 'sage'),
                        Text(notif.time, style: TextStyle(fontSize: 12, color: palette.muted)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      notif.title,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      notif.body,
                      style: TextStyle(fontSize: 14, color: palette.muted, height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Harap datang 15 menit sebelum waktu konsultasi untuk proses check-in antrean di loket resepsionis.',
                      style: TextStyle(fontSize: 13, color: palette.ink, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Lihat Tiket QR & Antrean',
                onPressed: () => onNavigate('queue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

