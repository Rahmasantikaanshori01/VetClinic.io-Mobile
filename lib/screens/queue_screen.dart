import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_header.dart';

class QueueScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const QueueScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Antrean Klinik',
                onBack: () => onNavigate('home'),
              ),
              const SizedBox(height: 12),
              // Queue Hero Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                ),
                child: Column(
                  children: [
                    const CustomBadge(text: 'Menunggu', tone: 'peach'),
                    const SizedBox(height: 10),
                    Text(
                      'Nomor antrean Anda',
                      style: TextStyle(fontSize: 13, color: palette.muted, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'A01',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        color: palette.primary,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: palette.surface2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Sedang dilayani: ', style: TextStyle(fontSize: 13, color: palette.muted)),
                          Text('A07', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Estimasi waktu tunggu', style: TextStyle(fontSize: 12, color: palette.muted)),
                    Text(
                      '± 15 menit',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: palette.ink),
                    ),
                    const SizedBox(height: 20),
                    // Steps progress
                    Row(
                      children: [
                        _buildStepIndicator(label: 'Check-in', isPassed: true, isActive: false, palette: palette),
                        _buildStepLine(isPassed: true, palette: palette),
                        _buildStepIndicator(label: 'Menunggu', isPassed: true, isActive: true, palette: palette),
                        _buildStepLine(isPassed: false, palette: palette),
                        _buildStepIndicator(label: 'Dilayani', isPassed: false, isActive: false, palette: palette),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Details
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        VetIcon(name: VetIconName.stethoscope, size: 20, color: palette.primary),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Klinik Satwa Sejahtera', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                            Text('12 November 2025 · 09.00', style: TextStyle(fontSize: 12, color: palette.muted)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 22),
                    Row(
                      children: [
                        VetIcon(name: VetIconName.paw, size: 20, color: palette.primary),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mochi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                            Text('Konsultasi umum', style: TextStyle(fontSize: 12, color: palette.muted)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // QR Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: QrImageView(
                        data: 'A01|VTC-120925|Mochi',
                        version: QrVersions.auto,
                        size: 80.0,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'QR Kunjungan',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tunjukkan kode ini kepada resepsionis saat tiba di klinik.',
                            style: TextStyle(fontSize: 12, color: palette.muted, height: 1.3),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            style: TextButton.styleFrom(padding: EdgeInsets.zero),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('QR berhasil disimpan ke galeri')),
                              );
                            },
                            icon: VetIcon(name: VetIconName.download, size: 16, color: palette.primary),
                            label: Text('Simpan QR', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: palette.primary)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Notice
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surface2,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    VetIcon(name: VetIconName.bell, size: 18, color: palette.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pastikan notifikasi aplikasi aktif agar tidak melewatkan panggilan nomor antrean Anda.',
                        style: TextStyle(fontSize: 12, color: palette.ink),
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

  Widget _buildStepIndicator({
    required String label,
    required bool isPassed,
    required bool isActive,
    required VetThemePalette palette,
  }) {
    return Column(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isActive
                ? palette.primary
                : (isPassed ? palette.primary.withValues(alpha: 0.3) : palette.surface2),
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive || isPassed ? palette.primary : palette.muted.withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: isPassed
              ? const Center(child: Icon(Icons.check, size: 12, color: Colors.white))
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
            color: isActive ? palette.primary : palette.muted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine({required bool isPassed, required VetThemePalette palette}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        color: isPassed ? palette.primary : palette.muted.withValues(alpha: 0.2),
      ),
    );
  }
}

