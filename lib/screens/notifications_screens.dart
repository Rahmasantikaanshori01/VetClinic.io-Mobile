import 'package:flutter/material.dart';

import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStateScope.maybeOf(context)?.refreshNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshNotifications(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(
                  title: 'Notifikasi',
                  onBack: widget.onBack,
                  action: app.unreadNotificationsCount > 0
                      ? TextButton(
                          onPressed: () => app.markAllNotificationsRead(),
                          child: const Text('Tandai Dibaca'),
                        )
                      : null,
                ),
                const SizedBox(height: 16),
                if (app.loadingNotifications && app.notifications.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (app.notifications.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        'Belum ada notifikasi saat ini.',
                        style: TextStyle(color: palette.muted),
                      ),
                    ),
                  )
                else
                  ...app.notifications.map(
                    (n) => GestureDetector(
                      onTap: () {
                        app.markNotificationRead(n);
                        widget.onNavigate('notif-detail');
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: n.isUnread
                              ? palette.sage.withValues(alpha: 0.65)
                              : palette.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconForType(n.type),
                                color: palette.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          n.title,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: palette.ink,
                                          ),
                                        ),
                                      ),
                                      if (n.isUnread)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: palette.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    n.body,
                                    style: TextStyle(
                                        fontSize: 12.5, color: palette.muted),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    n.time,
                                    style: TextStyle(
                                        fontSize: 11, color: palette.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForType(String type) {
    final t = type.toLowerCase();
    if (t.contains('queue')) return Icons.confirmation_number_outlined;
    if (t.contains('payment') || t.contains('invoice')) {
      return Icons.receipt_long_outlined;
    }
    if (t.contains('vaccine')) return Icons.vaccines_outlined;
    if (t.contains('booking') || t.contains('appointment')) {
      return Icons.event_available_outlined;
    }
    return Icons.notifications_none_rounded;
  }
}

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final n = AppStateScope.of(context).selectedNotification;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Detail Notifikasi', onBack: onBack),
              const SizedBox(height: 20),
              if (n == null)
                const Text('Tidak ada notifikasi terpilih.')
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        n.time,
                        style: TextStyle(fontSize: 12, color: palette.muted),
                      ),
                      const Divider(height: 24),
                      Text(
                        n.body,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: palette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              if (n != null)
                PrimaryButton(
                  text: 'Buka Halaman Terkait',
                  onPressed: () {
                    final t = n.type.toLowerCase();
                    if (t.contains('payment') || t.contains('invoice')) {
                      onNavigate('payments');
                    } else if (t.contains('queue')) {
                      onNavigate('queue');
                    } else if (t.contains('medical') || t.contains('vaccine')) {
                      onNavigate('medical');
                    } else {
                      onNavigate('history');
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
