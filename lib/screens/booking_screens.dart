import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class BookingScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const BookingScreen({super.key, required this.onNavigate});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _step = 1;
  String _selectedClinic = MockData.clinics[0].name;
  String _selectedPet = 'Mochi';
  String _selectedService = 'Konsultasi Umum';
  int _selectedDate = 12;
  String _selectedTime = '09.00';
  final _complaintController = TextEditingController();
  final _notesController = TextEditingController();
  bool _consentAgreed = true;
  String _clinicQuery = '';

  @override
  void dispose() {
    _complaintController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < 7) {
      setState(() => _step++);
    } else {
      setState(() => _step = 8); // Success
    }
  }

  void _prev() {
    if (_step == 1) {
      widget.onNavigate('home');
    } else {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    if (_step == 8) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: VetIcon(name: VetIconName.check, size: 36, color: palette.primary),
                  ),
                ),
                const SizedBox(height: 20),
                Image.asset(
                  AppConstants.mascotPath,
                  width: 130,
                  height: 130,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),
                Text(
                  'Booking Berhasil!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: palette.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  'Janji kunjungan $_selectedPet sudah dibuat.',
                  style: TextStyle(fontSize: 14, color: palette.muted),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'NOMOR BOOKING',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: palette.muted),
                      ),
                      Text(
                        'VTC-120925',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.primary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: 'VTC-120925|$_selectedPet|$_selectedClinic',
                    version: QrVersions.auto,
                    size: 110.0,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '$_selectedDate November 2025 · $_selectedTime\n$_selectedClinic',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: palette.muted, height: 1.4),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Lihat QR & Antrean',
                  onPressed: () => widget.onNavigate('queue'),
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Kembali ke Beranda',
                  onPressed: () => widget.onNavigate('home'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Booking Kunjungan',
              onBack: _prev,
            ),
            // Progress Bar
            LinearProgressIndicator(
              value: _step / 7,
              backgroundColor: palette.muted.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
              minHeight: 4,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Langkah $_step dari 7',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: palette.muted),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_step == 1) _buildStep1(palette),
                    if (_step == 2) _buildStep2(palette),
                    if (_step == 3) _buildStep3(palette),
                    if (_step == 4) _buildStep4(palette),
                    if (_step == 5) _buildStep5(palette),
                    if (_step == 6) _buildStep6(palette),
                    if (_step == 7) _buildStep7(palette),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: PrimaryButton(
                label: _step == 7 ? 'Konfirmasi Booking' : 'Lanjutkan',
                icon: const VetIcon(name: VetIconName.arrow, size: 18, color: Colors.white),
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(VetThemePalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pilih klinik', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('Pilih klinik tujuan kunjungan.', style: TextStyle(fontSize: 13, color: palette.muted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.muted.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              VetIcon(name: VetIconName.search, size: 18, color: palette.muted),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _clinicQuery = v),
                  decoration: const InputDecoration(hintText: 'Cari klinik', border: InputBorder.none),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...MockData.clinics
            .where((c) => c.name.toLowerCase().contains(_clinicQuery.toLowerCase()))
            .map((c) {
          final isSel = _selectedClinic == c.name;
          return GestureDetector(
            onTap: () => setState(() => _selectedClinic = c.name),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSel ? palette.primary : palette.muted.withValues(alpha: 0.18),
                  width: isSel ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: VetIcon(name: VetIconName.stethoscope, size: 20, color: palette.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.name, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                        Text('${c.place}\n${c.open}', style: TextStyle(fontSize: 12, color: palette.muted)),
                      ],
                    ),
                  ),
                  if (isSel)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.check, size: 14, color: Colors.white),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep2(VetThemePalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hewan mana yang akan berkunjung?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('Pilih satu profil hewan peliharaan.', style: TextStyle(fontSize: 13, color: palette.muted)),
        const SizedBox(height: 16),
        ...MockData.pets.map((p) {
          final isSel = _selectedPet == p.name;
          return GestureDetector(
            onTap: () => setState(() => _selectedPet = p.name),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSel ? palette.primary : palette.muted.withValues(alpha: 0.18),
                  width: isSel ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Image.asset(AppConstants.mascotPath, width: 44, height: 44, fit: BoxFit.contain),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                        Text('${p.type} ${p.breed} · ${p.age}\n${p.weight} kg', style: TextStyle(fontSize: 12, color: palette.muted)),
                      ],
                    ),
                  ),
                  if (isSel)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.check, size: 14, color: Colors.white),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep3(VetThemePalette palette) {
    final services = [
      ['stethoscope', 'Konsultasi Umum', 'Rp 100.000'],
      ['shield', 'Vaksinasi', 'Mulai Rp 150.000'],
      ['history', 'Kontrol / Follow-up', 'Rp 80.000'],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pilih layanan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('Harga akhir dapat menyesuaikan hasil pemeriksaan dokter.', style: TextStyle(fontSize: 13, color: palette.muted)),
        const SizedBox(height: 16),
        ...services.map((s) {
          final isSel = _selectedService == s[1];
          return GestureDetector(
            onTap: () => setState(() => _selectedService = s[1]),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSel ? palette.primary : palette.muted.withValues(alpha: 0.18),
                  width: isSel ? 2 : 1,
                ),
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
                      name: s[0] == 'stethoscope' ? VetIconName.stethoscope : (s[0] == 'shield' ? VetIconName.shield : VetIconName.history),
                      size: 20,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s[1], style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                        Text(s[2], style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: palette.muted)),
                      ],
                    ),
                  ),
                  if (isSel)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(color: palette.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.check, size: 14, color: Colors.white),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStep4(VetThemePalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pilih tanggal kunjungan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('November 2025', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.muted)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [10, 11, 12, 13, 14, 15].map((d) {
            final isSel = _selectedDate == d;
            return GestureDetector(
              onTap: () => setState(() => _selectedDate = d),
              child: Container(
                width: 48,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSel ? palette.primary : palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.18)),
                ),
                child: Column(
                  children: [
                    Text(
                      d == 10 ? 'Sen' : (d == 11 ? 'Sel' : (d == 12 ? 'Rab' : (d == 13 ? 'Kam' : (d == 14 ? 'Jum' : 'Sab')))),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isSel ? Colors.white70 : palette.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$d',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: isSel ? Colors.white : palette.ink),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep5(VetThemePalette palette) {
    final pagiSlots = ['08.30', '09.00', '09.30', '10.00', '10.30'];
    final siangSlots = ['13.00', '13.30', '14.00', '14.30'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pilih jam kunjungan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('Jadwal dokter tersedia untuk pemeriksaan.', style: TextStyle(fontSize: 13, color: palette.muted)),
        const SizedBox(height: 16),
        Text('Pagi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: pagiSlots.map((t) {
            final isSel = _selectedTime == t;
            return ChoiceChip(
              label: Text(t),
              selected: isSel,
              selectedColor: palette.primary,
              backgroundColor: palette.surface,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: isSel ? Colors.white : palette.ink),
              onSelected: (val) {
                if (val) setState(() => _selectedTime = t);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text('Siang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: siangSlots.map((t) {
            final isSel = _selectedTime == t;
            return ChoiceChip(
              label: Text(t),
              selected: isSel,
              selectedColor: palette.primary,
              backgroundColor: palette.surface,
              labelStyle: TextStyle(fontWeight: FontWeight.w700, color: isSel ? Colors.white : palette.ink),
              onSelected: (val) {
                if (val) setState(() => _selectedTime = t);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStep6(VetThemePalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ceritakan kondisi $_selectedPet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('Informasi ini membantu dokter hewan mempersiapkan ruang pemeriksaan.', style: TextStyle(fontSize: 13, color: palette.muted)),
        const SizedBox(height: 16),
        Text('Keluhan utama', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
        const SizedBox(height: 6),
        TextField(
          controller: _complaintController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Contoh: nafsu makan berkurang sejak 2 hari, agak lemas...',
            filled: true,
            fillColor: palette.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 14),
        Text('Catatan tambahan (Opsional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
        const SizedBox(height: 6),
        TextField(
          controller: _notesController,
          maxLines: 2,
          decoration: InputDecoration(
            hintText: 'Alergi makanan atau instruksi khusus...',
            filled: true,
            fillColor: palette.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
    );
  }

  Widget _buildStep7(VetThemePalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Konfirmasi Booking', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.ink)),
        Text('Pastikan seluruh informasi sudah sesuai.', style: TextStyle(fontSize: 13, color: palette.muted)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
          ),
          child: Column(
            children: [
              _buildSummaryRow('Klinik', _selectedClinic, palette),
              _buildSummaryRow('Hewan', _selectedPet, palette),
              _buildSummaryRow('Layanan', _selectedService, palette),
              _buildSummaryRow('Jadwal', '$_selectedDate Nov 2025 · $_selectedTime', palette),
              _buildSummaryRow('Estimasi Biaya', _selectedService == 'Vaksinasi' ? 'Mulai Rp 150.000' : 'Rp 100.000', palette),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Checkbox(
              value: _consentAgreed,
              activeColor: palette.primary,
              onChanged: (v) => setState(() => _consentAgreed = v ?? false),
            ),
            Expanded(
              child: Text(
                'Saya menyetujui klinik mengakses data kesehatan $_selectedPet untuk sesi kunjungan ini.',
                style: TextStyle(fontSize: 12, color: palette.ink),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String val, VetThemePalette palette) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: palette.muted)),
          Text(val, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: palette.ink)),
        ],
      ),
    );
  }
}

class BookingDetailScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const BookingDetailScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CustomHeader(
                title: 'Detail Booking',
                onBack: () => onNavigate('history'),
              ),
              const SizedBox(height: 12),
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
                    const CustomBadge(text: 'Dikonfirmasi', tone: 'sage'),
                    const SizedBox(height: 8),
                    Text(
                      'NOMOR BOOKING',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: palette.muted),
                    ),
                    Text(
                      'VTC-120925',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: palette.primary),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: QrImageView(
                        data: 'VTC-120925|Mochi|KlinikSatwaSejahtera',
                        version: QrVersions.auto,
                        size: 140.0,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('QR booking berhasil disimpan ke perangkat')),
                        );
                      },
                      icon: VetIcon(name: VetIconName.download, size: 16, color: palette.primary),
                      label: Text('Simpan QR', style: TextStyle(color: palette.primary, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    _buildRow('Klinik', 'Klinik Satwa Sejahtera', palette),
                    _buildRow('Hewan', 'Mochi', palette),
                    _buildRow('Layanan', 'Konsultasi Umum', palette),
                    _buildRow('Tanggal', '12 November 2025', palette),
                    _buildRow('Waktu', '09.00 WIB', palette),
                    _buildRow('Status', 'Menunggu kedatangan', palette),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Lihat QR & Antrean',
                onPressed: () => onNavigate('queue'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Batalkan Booking?'),
                      content: const Text('Apakah Anda yakin ingin membatalkan jadwal booking ini?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tidak')),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onNavigate('history');
                          },
                          child: const Text('Ya, Batalkan', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Batalkan Booking', style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String val, VetThemePalette palette) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: palette.muted)),
          Text(val, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: palette.ink)),
        ],
      ),
    );
  }
}

