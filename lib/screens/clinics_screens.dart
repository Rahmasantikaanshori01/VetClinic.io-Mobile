import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class ClinicsScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const ClinicsScreen({super.key, required this.onNavigate});

  @override
  State<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends State<ClinicsScreen> {
  String _filter = 'Terdekat';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    final visibleClinics = MockData.clinics.filter((clinic) {
      final matchesQuery = '${clinic.name} ${clinic.place}'
          .toLowerCase()
          .contains(_query.toLowerCase());
      if (!matchesQuery) return false;
      if (_filter == 'Buka sekarang') return clinic.open.startsWith('Buka sampai');
      if (_filter == 'Vaksinasi') return clinic.services.contains('Vaksinasi');
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Klinik Rekanan',
              onBack: () => widget.onNavigate('home'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  // Search Box
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: palette.muted.withValues(alpha: 0.18)),
                    ),
                    child: Row(
                      children: [
                        VetIcon(name: VetIconName.search, size: 18, color: palette.muted),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (val) => setState(() => _query = val),
                            style: TextStyle(fontSize: 14, color: palette.ink),
                            decoration: InputDecoration(
                              hintText: 'Cari klinik atau lokasi',
                              hintStyle: TextStyle(fontSize: 13.5, color: palette.muted.withValues(alpha: 0.7)),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Terdekat', 'Buka sekarang', 'Vaksinasi'].map((item) {
                        final isSel = _filter == item;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(item),
                            selected: isSel,
                            selectedColor: palette.primary,
                            backgroundColor: palette.surface,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isSel ? Colors.white : palette.ink,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            side: BorderSide(
                              color: isSel ? palette.primary : palette.muted.withValues(alpha: 0.2),
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _filter = item);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                itemCount: visibleClinics.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final c = visibleClinics[index];
                  return GestureDetector(
                    onTap: () => widget.onNavigate('clinic'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: palette.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: VetIcon(
                                name: VetIconName.stethoscope,
                                size: 24,
                                color: palette.primary,
                              ),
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
                                    Expanded(
                                      child: Text(
                                        c.name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: palette.ink,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    CustomBadge(
                                      text: c.open.contains('Buka') ? 'Buka' : 'Tutup',
                                      tone: c.tone,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  c.place,
                                  style: TextStyle(fontSize: 12.5, color: palette.muted),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  c.services,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: palette.primary,
                                  ),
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

class ClinicDetailScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const ClinicDetailScreen({super.key, required this.onNavigate});

  @override
  State<ClinicDetailScreen> createState() => _ClinicDetailScreenState();
}

class _ClinicDetailScreenState extends State<ClinicDetailScreen> {
  String _activeTab = 'Tentang';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final clinic = MockData.clinics[0];

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Detail Klinik',
              onBack: () => widget.onNavigate('clinics'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Cover
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            palette.surface,
                            palette.surface2,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: palette.primary.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: VetIcon(
                                name: VetIconName.stethoscope,
                                size: 32,
                                color: palette.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const CustomBadge(text: 'Buka sekarang', tone: 'sage'),
                          const SizedBox(height: 8),
                          Text(
                            clinic.name,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VetIcon(name: VetIconName.map, size: 15, color: palette.muted),
                              const SizedBox(width: 4),
                              Text(
                                clinic.place,
                                style: TextStyle(fontSize: 13, color: palette.muted),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Info Tabs
                    Row(
                      children: ['Tentang', 'Layanan', 'Jadwal'].map((item) {
                        final isSel = _activeTab == item;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _activeTab = item),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: isSel ? palette.primary : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                              ),
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                  color: isSel ? palette.primary : palette.muted,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Tab Content
                    if (_activeTab == 'Tentang') ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Informasi Klinik',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Klinik hewan mitra resmi VetClinic.io dengan fasilitas konsultasi, vaksinasi bersertifikat, pemeriksaan laboratorium, dan unit gawat darurat.',
                              style: TextStyle(fontSize: 13.5, color: palette.muted, height: 1.45),
                            ),
                            const SizedBox(height: 16),
                            _buildInfoRow(VetIconName.map, 'Lokasi', clinic.address, palette),
                            const SizedBox(height: 12),
                            _buildInfoRow(VetIconName.help, 'Kontak klinik', clinic.phone, palette),
                          ],
                        ),
                      ),
                    ] else if (_activeTab == 'Layanan') ...[
                      Text(
                        'Layanan & Estimasi Harga',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
                      ),
                      const SizedBox(height: 12),
                      _buildServiceItem(VetIconName.stethoscope, 'Konsultasi Umum', 'Mulai Rp 100.000', palette),
                      const SizedBox(height: 10),
                      _buildServiceItem(VetIconName.shield, 'Vaksinasi Terjadwal', 'Mulai Rp 150.000', palette),
                      const SizedBox(height: 10),
                      _buildServiceItem(VetIconName.medicine, 'Perawatan & Tindakan', 'Sesuai tindakan medis', palette),
                    ] else ...[
                      Text(
                        'Jadwal Operasional & Dokter',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
                      ),
                      const SizedBox(height: 12),
                      _buildInfoRow(VetIconName.clock, 'Senin - Sabtu', '08.00 - 20.00 WIB', palette),
                      const SizedBox(height: 10),
                      _buildInfoRow(VetIconName.clock, 'Minggu / Hari Libur', '09.00 - 17.00 WIB', palette),
                      const SizedBox(height: 10),
                      _buildInfoRow(VetIconName.user, 'Dokter Bertugas', 'drh. Sari, drh. Budi M.', palette),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: PrimaryButton(
                label: 'Booking Kunjungan',
                onPressed: () => widget.onNavigate('booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(VetIconName icon, String label, String val, VetThemePalette palette) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VetIcon(name: icon, size: 18, color: palette.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
              Text(val, style: TextStyle(fontSize: 12.5, color: palette.muted)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceItem(VetIconName icon, String title, String price, VetThemePalette palette) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: palette.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: VetIcon(name: icon, size: 20, color: palette.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: palette.ink)),
          ),
          Text(price, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary)),
        ],
      ),
    );
  }
}

extension ListFilterExtension<T> on List<T> {
  Iterable<T> filter(bool Function(T element) test) sync* {
    for (var element in this) {
      if (test(element)) yield element;
    }
  }
}

