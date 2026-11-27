import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_header.dart';

class HistoryScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const HistoryScreen({super.key, required this.onNavigate});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _tab = 'Kunjungan';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Riwayat',
              onBack: () => widget.onNavigate('home'),
            ),
            // Segmented Control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: ['Kunjungan', 'Kesehatan', 'Pembayaran'].map((item) {
                    final isSel = _tab == item;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _tab = item),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSel ? palette.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                              color: isSel ? Colors.white : palette.ink,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            // Title & Filter line
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tab == 'Kunjungan'
                        ? 'Aktivitas terbaru'
                        : _tab == 'Kesehatan'
                            ? 'Riwayat kesehatan'
                            : 'Transaksi terbaru',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: palette.ink,
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      side: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Filter riwayat dibuka')),
                      );
                    },
                    icon: VetIcon(name: VetIconName.filter, size: 14, color: palette.muted),
                    label: Text('Filter', style: TextStyle(fontSize: 12, color: palette.ink, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                children: [
                  if (_tab == 'Kunjungan') ..._buildKunjunganTab(palette),
                  if (_tab == 'Kesehatan') ..._buildKesehatanTab(palette),
                  if (_tab == 'Pembayaran') ..._buildPembayaranTab(palette),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildKunjunganTab(VetThemePalette palette) {
    return [
      _buildCard(
        palette: palette,
        onTap: () => widget.onNavigate('bookingDetail'),
        badgeText: 'Dikonfirmasi',
        badgeTone: 'sage',
        dateText: '12 Nov 2025',
        title: 'Konsultasi Umum',
        subtitle: 'Klinik Satwa Sejahtera',
        extra: 'Mochi · 09.00',
        extraIcon: VetIconName.clock,
      ),
      _buildCard(
        palette: palette,
        onTap: () => widget.onNavigate('record'),
        badgeText: 'Selesai',
        badgeTone: 'gray',
        dateText: '5 Sep 2025',
        title: 'Vaksinasi Rabies',
        subtitle: 'Klinik Hewan PawCare',
        extra: 'Mochi · Rekam medis tersedia',
        extraIcon: VetIconName.receipt,
      ),
      _buildCard(
        palette: palette,
        onTap: () {},
        badgeText: 'Dibatalkan',
        badgeTone: 'red',
        dateText: '20 Jun 2025',
        title: 'Pemeriksaan Umum',
        subtitle: 'VetPlus Pet Clinic',
        extra: 'Mochi',
        extraIcon: VetIconName.paw,
      ),
    ];
  }

  List<Widget> _buildKesehatanTab(VetThemePalette palette) {
    return [
      ...MockData.medicalRecords.map((r) => _buildCard(
            palette: palette,
            onTap: () => widget.onNavigate('record'),
            badgeText: r.status,
            badgeTone: r.status == 'Selesai' ? 'sage' : 'gray',
            dateText: r.date,
            title: r.title,
            subtitle: r.clinicName,
            extra: 'Mochi · Informasi medis disetujui',
            extraIcon: VetIconName.heart,
          )),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: () => widget.onNavigate('medical'),
        icon: Text(
          'Lihat seluruh rekam medis',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary),
        ),
        label: VetIcon(name: VetIconName.arrow, size: 16, color: palette.primary),
      ),
    ];
  }

  List<Widget> _buildPembayaranTab(VetThemePalette palette) {
    return [
      _buildPaymentTile(
        palette: palette,
        title: 'Klinik Satwa Sejahtera',
        subtitle: '12 Nov 2025 · Mochi',
        amount: 'Rp 285.000',
        status: 'Belum dibayar',
        tone: 'orange',
        onTap: () => widget.onNavigate('payment'),
      ),
      _buildPaymentTile(
        palette: palette,
        title: 'Klinik Hewan PawCare',
        subtitle: '5 Sep 2025 · Mochi',
        amount: 'Rp 250.000',
        status: 'Dibayar',
        tone: 'sage',
        onTap: () => widget.onNavigate('receipt'),
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: () => widget.onNavigate('payments'),
        icon: Text(
          'Lihat seluruh pembayaran',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary),
        ),
        label: VetIcon(name: VetIconName.arrow, size: 16, color: palette.primary),
      ),
    ];
  }

  Widget _buildCard({
    required VetThemePalette palette,
    required VoidCallback onTap,
    required String badgeText,
    required String badgeTone,
    required String dateText,
    required String title,
    required String subtitle,
    required String extra,
    required VetIconName extraIcon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomBadge(text: badgeText, tone: badgeTone),
                Text(dateText, style: TextStyle(fontSize: 12, color: palette.muted)),
              ],
            ),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 12.5, color: palette.muted)),
            const Divider(height: 20),
            Row(
              children: [
                VetIcon(name: extraIcon, size: 14, color: palette.primary),
                const SizedBox(width: 6),
                Text(extra, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: palette.ink)),
                const Spacer(),
                VetIcon(name: VetIconName.chevron, size: 16, color: palette.muted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentTile({
    required VetThemePalette palette,
    required String title,
    required String subtitle,
    required String amount,
    required String status,
    required String tone,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: VetIcon(
                name: status == 'Dibayar' ? VetIconName.check : VetIconName.receipt,
                size: 20,
                color: palette.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomBadge(text: status, tone: tone),
                  const SizedBox(height: 4),
                  Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: palette.muted)),
                ],
              ),
            ),
            Text(amount, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: palette.ink)),
          ],
        ),
      ),
    );
  }
}

