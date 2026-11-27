import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_header.dart';

class MedicalScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const MedicalScreen({super.key, required this.onNavigate});

  @override
  State<MedicalScreen> createState() => _MedicalScreenState();
}

class _MedicalScreenState extends State<MedicalScreen> {
  String _tab = 'Riwayat';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Rekam Medis',
              onBack: () => widget.onNavigate('history'),
            ),
            // Pet Strip Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: GestureDetector(
                onTap: () => widget.onNavigate('pet'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    children: [
                      Image.asset(AppConstants.mascotPath, width: 36, height: 36, fit: BoxFit.contain),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mochi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                            Text('Kucing · 2 tahun · 3.2 kg', style: TextStyle(fontSize: 12, color: palette.muted)),
                          ],
                        ),
                      ),
                      VetIcon(name: VetIconName.chevron, size: 18, color: palette.muted),
                    ],
                  ),
                ),
              ),
            ),
            // Segment Tabs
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
                  children: ['Riwayat', 'Vaksinasi', 'Resep'].map((item) {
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_tab == 'Riwayat') ..._buildRiwayatTab(palette),
                  if (_tab == 'Vaksinasi') ..._buildVaksinasiTab(palette),
                  if (_tab == 'Resep') ..._buildResepTab(palette),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRiwayatTab(VetThemePalette palette) {
    return [
      ...MockData.medicalRecords.asMap().entries.map((entry) {
        final i = entry.key;
        final r = entry.value;
        return GestureDetector(
          onTap: () => widget.onNavigate('record'),
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: i == 0 ? palette.primary : palette.muted.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.date, style: TextStyle(fontSize: 11.5, color: palette.muted)),
                      const SizedBox(height: 2),
                      Text(r.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                      Text(r.clinicName, style: TextStyle(fontSize: 12.5, color: palette.muted)),
                      const SizedBox(height: 8),
                      CustomBadge(text: r.status, tone: i == 0 ? 'sage' : 'gray'),
                    ],
                  ),
                ),
                VetIcon(name: VetIconName.chevron, size: 18, color: palette.muted),
              ],
            ),
          ),
        );
      }),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surface2,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            VetIcon(name: VetIconName.shield, size: 18, color: palette.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Riwayat lintas klinik ditampilkan sesuai persetujuan Anda dan klinik asal.',
                style: TextStyle(fontSize: 12, color: palette.ink),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildVaksinasiTab(VetThemePalette palette) {
    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CustomBadge(text: 'Mendatang', tone: 'orange'),
                  const SizedBox(height: 6),
                  Text(
                    'Vaksin Rabies',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: palette.ink),
                  ),
                  Text(
                    'Jadwal berikutnya · 20 November 2025',
                    style: TextStyle(fontSize: 12.5, color: palette.muted),
                  ),
                ],
              ),
            ),
            VetIcon(name: VetIconName.shield, size: 40, color: palette.primary),
          ],
        ),
      ),
      const SizedBox(height: 16),
      ...MockData.vaccines.map((v) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: VetIcon(name: VetIconName.check, size: 16, color: palette.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(v.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                      Text('${v.date} · ${v.clinicName}', style: TextStyle(fontSize: 12, color: palette.muted)),
                      const SizedBox(height: 2),
                      Text('Telah diberikan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: palette.primary)),
                    ],
                  ),
                ),
                VetIcon(name: VetIconName.chevron, size: 16, color: palette.muted),
              ],
            ),
          )),
      const SizedBox(height: 12),
      TextButton.icon(
        onPressed: () => widget.onNavigate('vaccines'),
        icon: Text('Lihat detail vaksinasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary)),
        label: VetIcon(name: VetIconName.arrow, size: 16, color: palette.primary),
      ),
    ];
  }

  List<Widget> _buildResepTab(VetThemePalette palette) {
    return [
      ...MockData.prescriptions.map((pr) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomBadge(text: pr.status, tone: pr.isReady ? 'sage' : 'yellow'),
                    Text(pr.clinicName, style: TextStyle(fontSize: 12, color: palette.muted)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(pr.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                const SizedBox(height: 2),
                Text('Dosis: ${pr.dosage}', style: TextStyle(fontSize: 13, color: palette.ink)),
                Text('Aturan: ${pr.instruction}', style: TextStyle(fontSize: 12.5, color: palette.muted)),
              ],
            ),
          )),
      const SizedBox(height: 12),
      TextButton.icon(
        onPressed: () => widget.onNavigate('prescriptions'),
        icon: Text('Lihat riwayat resep digital', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary)),
        label: VetIcon(name: VetIconName.arrow, size: 16, color: palette.primary),
      ),
    ];
  }
}

class MedicalDetailScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const MedicalDetailScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final record = MockData.medicalRecords[0];

    final sections = [
      ['Keluhan', record.complaints],
      ['Hasil pemeriksaan', record.examination],
      ['Diagnosis', record.diagnosis],
      ['Tindakan & perawatan', record.treatment],
      ['Instruksi lanjutan', record.instructions],
    ];

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Detail Rekam Medis',
                onBack: () => onNavigate('medical'),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomBadge(text: 'Selesai', tone: 'sage'),
                    const SizedBox(height: 8),
                    Text(record.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: palette.ink)),
                    const SizedBox(height: 4),
                    Text('${record.date} · ${record.clinicName}', style: TextStyle(fontSize: 13, color: palette.muted)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        VetIcon(name: VetIconName.paw, size: 16, color: palette.primary),
                        const SizedBox(width: 6),
                        Text('Mochi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
                        const SizedBox(width: 14),
                        VetIcon(name: VetIconName.stethoscope, size: 16, color: palette.primary),
                        const SizedBox(width: 6),
                        Text(record.doctorName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Laporan Klinis Dokter',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
              ),
              const SizedBox(height: 12),
              ...sections.asMap().entries.map((entry) {
                final idx = entry.key + 1;
                final s = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '$idx',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s[0], style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                            const SizedBox(height: 4),
                            Text(s[1], style: TextStyle(fontSize: 13, color: palette.muted, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surface2,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    VetIcon(name: VetIconName.shield, size: 18, color: palette.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Informasi rekam medis ini disetujui klinik untuk dilihat pemilik dan tidak dapat diubah.',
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
}

class VaccinesScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const VaccinesScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(title: 'Buku Vaksin Digital', onBack: () => onNavigate('medical')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [palette.surface, palette.surface2]),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CustomBadge(text: 'Sertifikat Aktif', tone: 'sage'),
                        const SizedBox(height: 10),
                        Text('Mochi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: palette.ink)),
                        Text('Status vaksinasi tahunan: Terlindungi', style: TextStyle(fontSize: 13, color: palette.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Riwayat Vaksinasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink)),
                  const SizedBox(height: 10),
                  ...MockData.vaccines.map((v) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: palette.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                              child: VetIcon(name: VetIconName.shield, size: 20, color: palette.primary),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(v.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                                  Text('${v.date} · ${v.clinicName}', style: TextStyle(fontSize: 12.5, color: palette.muted)),
                                  if (v.nextDueDate != null) ...[
                                    const SizedBox(height: 4),
                                    Text('Jatuh tempo berikutnya: ${v.nextDueDate}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: palette.primary)),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrescriptionsScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const PrescriptionsScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(title: 'Resep Digital', onBack: () => onNavigate('medical')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: MockData.prescriptions
                    .map((p) => Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  CustomBadge(text: p.status, tone: p.isReady ? 'sage' : 'peach'),
                                  Text(p.clinicName, style: TextStyle(fontSize: 12, color: palette.muted)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(p.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink)),
                              const SizedBox(height: 4),
                              Text('Dosis: ${p.dosage}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: palette.ink)),
                              Text('Aturan: ${p.instruction}', style: TextStyle(fontSize: 12.5, color: palette.muted)),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FollowUpsScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const FollowUpsScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(title: 'Kontrol & Perawatan', onBack: () => onNavigate('medical')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: MockData.followUps
                    .map((f) => Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            children: [
                              VetIcon(
                                name: f.isCompleted ? VetIconName.check : VetIconName.clock,
                                size: 22,
                                color: f.isCompleted ? palette.primary : palette.muted,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(f.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                                    Text('${f.date} · ${f.clinicName}', style: TextStyle(fontSize: 12.5, color: palette.muted)),
                                    const SizedBox(height: 2),
                                    Text(f.notes, style: TextStyle(fontSize: 12, color: palette.ink)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

