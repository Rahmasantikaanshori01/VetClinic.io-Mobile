import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme/theme_provider.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class QueueScreen extends StatefulWidget {
  const QueueScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends State<QueueScreen> {
  AppController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppStateScope.maybeOf(context);
      if (app != null) {
        _controller = app;
        app.refreshQueueAndBookings();
        app.startQueuePolling();
      }
    });
  }

  @override
  void dispose() {
    _controller?.stopQueuePolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final live = app.liveQueue;
    final liveQueueItem = live?.queue;
    final activeBookings = app.activeQueueBookings;
    final hasAnyData = liveQueueItem != null || activeBookings.isNotEmpty;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshQueueAndBookings(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(
                  title: 'Nomor Antrean & QR',
                  onBack: widget.onBack,
                  action: CircleIconButton(
                    icon: Icons.refresh_rounded,
                    onPressed: () => app.refreshQueueAndBookings(),
                  ),
                ),
                const SizedBox(height: 16),
                if (app.loadingQueue && !hasAnyData)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (app.queueError != null && !hasAnyData)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(app.queueError!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          text: 'Muat Ulang',
                          onPressed: () => app.refreshQueueAndBookings(),
                        ),
                      ],
                    ),
                  )
                else if (!hasAnyData)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Text('🎫', style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 12),
                        Text(
                          'Belum ada booking atau antrean aktif saat ini',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Booking kunjungan yang aktif akan muncul di sini beserta QR check-in. Setelah check-in di klinik, nomor antrean live akan tampil otomatis.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: palette.muted),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          text: 'Buat Booking Kunjungan',
                          onPressed: () => widget.onNavigate('booking'),
                        ),
                        if (app.appointments.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          SecondaryButton(
                            text: 'Lihat Riwayat Booking',
                            onPressed: () => widget.onNavigate('history'),
                          ),
                        ],
                      ],
                    ),
                  )
                else ...[
                  if (liveQueueItem != null && live != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: palette.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          Text(
                            liveQueueItem.clinicName.isNotEmpty
                                ? liveQueueItem.clinicName
                                : 'Antrean Aktif',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            liveQueueItem.number,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${liveQueueItem.petName} • ${liveQueueItem.statusLabel}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _QueueStat(
                                label: 'Antrean di Depan',
                                value: '${live.aheadCount}',
                              ),
                              _QueueStat(
                                label: 'Estimasi Tunggu',
                                value: '${live.estimatedWaitMinutes} mnt',
                              ),
                              _QueueStat(
                                label: 'Sedang Dilayani',
                                value: live.currentlyServing ?? '-',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (liveQueueItem.qrToken != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            QrImageView(
                              data: liveQueueItem.qrToken!,
                              version: QrVersions.auto,
                              size: 84,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'QR Antrean Kunjungan',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tunjukkan ke petugas klinik jika diminta verifikasi ulang.\nPembaruan otomatis tiap 15 detik.',
                                    style: TextStyle(
                                        fontSize: 11.5, color: palette.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (live.activeQueues.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Daftar Antrean Aktif (${live.activeQueues.length})',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...live.activeQueues.map(
                        (q) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: q.isUser ? palette.sage : palette.surface,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${q.number} • ${q.petName}',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: palette.ink,
                                      ),
                                    ),
                                    Text(
                                      q.serviceName,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 12, color: palette.muted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              CustomBadge(
                                text: q.statusLabel,
                                tone: q.isUser ? 'sage' : 'gray',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],

                  if (activeBookings.isNotEmpty) ...[
                    if (liveQueueItem != null) const SizedBox(height: 20),
                    Text(
                      'Booking & Tiket Antrean (${activeBookings.length})',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...activeBookings.map(
                      (booking) => _BookingQueueCard(
                        booking: booking,
                        ownerFallback: app.currentUser?.name,
                        onOpenDetail: () {
                          app.selectedBooking = booking;
                          widget.onNavigate('booking-detail');
                        },
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingQueueCard extends StatelessWidget {
  const _BookingQueueCard({
    required this.booking,
    this.ownerFallback,
    required this.onOpenDetail,
  });

  final Booking booking;
  final String? ownerFallback;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final qrPayload = booking.qrCheckInPayload;
    final ownerName = (booking.ownerName != null && booking.ownerName!.isNotEmpty)
        ? booking.ownerName!
        : (ownerFallback ?? '-');

    return GestureDetector(
      onTap: onOpenDetail,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.bookingCode,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CustomBadge(
                  text: booking.statusLabel,
                  tone: booking.status == 'pending' ? 'yellow' : 'sage',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.clinicName} • ${booking.petName}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pemilik: $ownerName • ${booking.serviceName}',
              style: TextStyle(fontSize: 12, color: palette.muted),
            ),
            const SizedBox(height: 2),
            Text(
              '${booking.date} • ${booking.time} WIB${booking.doctorName != null ? ' • ${booking.doctorName}' : ''}',
              style: TextStyle(fontSize: 12, color: palette.muted),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: booking.queueNumber != null ? palette.sage : palette.surface2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                booking.queueNumber != null
                    ? 'Nomor Antrean: ${booking.queueNumber}'
                    : booking.queueStatusSummary,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: booking.queueNumber != null ? palette.primary : palette.ink,
                ),
              ),
            ),
            if (qrPayload != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data: qrPayload,
                      version: QrVersions.auto,
                      size: 86,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'QR Check-In Booking',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tunjukkan ke petugas resepsionis untuk menerbitkan nomor antrean klinik.',
                          style: TextStyle(fontSize: 11.5, color: palette.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 10),
              Text(
                'QR Check-In belum tersedia selama booking menunggu konfirmasi klinik.',
                style: TextStyle(fontSize: 11.5, color: palette.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QueueStat extends StatelessWidget {
  const _QueueStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
