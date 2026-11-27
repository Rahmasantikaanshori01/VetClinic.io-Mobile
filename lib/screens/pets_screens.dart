import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class PetsListScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const PetsListScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Hewan Peliharaan',
              onBack: () => onNavigate('profile'),
              action: IconButton(
                icon: VetIcon(name: VetIconName.plus, size: 20, color: palette.primary),
                onPressed: () => onNavigate('petForm'),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ...MockData.pets.map((p) => _buildPetCard(context, p, palette)),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () => onNavigate('petForm'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: palette.primary.withValues(alpha: 0.35),
                          style: BorderStyle.solid,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VetIcon(name: VetIconName.plus, size: 20, color: palette.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Tambah Hewan Baru',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPetCard(BuildContext context, Pet pet, VetThemePalette palette) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: palette.ink.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                AppConstants.mascotPath,
                width: 60,
                height: 60,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          pet.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: palette.ink,
                          ),
                        ),
                        CustomBadge(text: pet.condition, tone: 'sage'),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pet.type} ${pet.breed} · ${pet.age}',
                      style: TextStyle(fontSize: 13, color: palette.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pet.weight} kg',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: palette.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ID: ${pet.microchip ?? "Belum terpasang"}',
                style: TextStyle(fontSize: 11.5, color: palette.muted),
              ),
              GestureDetector(
                onTap: () => onNavigate('pet'),
                child: Row(
                  children: [
                    Text(
                      'Lihat Detail',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: palette.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    VetIcon(name: VetIconName.arrow, size: 14, color: palette.primary),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PetDetailScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const PetDetailScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final pet = MockData.pets[0]; // Mochi

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Profil Hewan',
                onBack: () => onNavigate('pets'),
                action: IconButton(
                  icon: VetIcon(name: VetIconName.edit, size: 20, color: palette.primary),
                  onPressed: () => onNavigate('petForm'),
                ),
              ),
              const SizedBox(height: 12),
              // Hero
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [palette.surface, palette.surface2],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                ),
                child: Column(
                  children: [
                    Image.asset(AppConstants.mascotPath, width: 100, height: 100, fit: BoxFit.contain),
                    const SizedBox(height: 12),
                    const CustomBadge(text: 'Sehat & Terawat', tone: 'sage'),
                    const SizedBox(height: 6),
                    Text(
                      pet.name,
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: palette.ink),
                    ),
                    Text(
                      '${pet.type} ${pet.breed}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.muted),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatBox('Usia', pet.age, palette),
                        const SizedBox(width: 12),
                        _buildStatBox('Berat', '${pet.weight} kg', palette),
                        const SizedBox(width: 12),
                        _buildStatBox('Status', pet.condition, palette),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Identification Info
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Data Identifikasi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                    const SizedBox(height: 12),
                    _buildRow('Nomor Mikrochip', pet.microchip ?? '-', palette),
                    _buildRow('Jenis Hewan', pet.type, palette),
                    _buildRow('Ras', pet.breed, palette),
                    _buildRow('Catatan Khusus', pet.notes ?? 'Tidak ada', palette),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Quick Shortcuts
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: BorderSide(color: palette.primary),
                      ),
                      onPressed: () => onNavigate('medical'),
                      icon: VetIcon(name: VetIconName.heart, size: 16, color: palette.primary),
                      label: Text('Rekam Medis', style: TextStyle(color: palette.primary, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: BorderSide(color: palette.primary),
                      ),
                      onPressed: () => onNavigate('vaccines'),
                      icon: VetIcon(name: VetIconName.shield, size: 16, color: palette.primary),
                      label: Text('Vaksinasi', style: TextStyle(color: palette.primary, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              PrimaryButton(
                label: 'Booking Kunjungan untuk Mochi',
                onPressed: () => onNavigate('booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String val, VetThemePalette palette) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: palette.muted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.ink)),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String val, VetThemePalette palette) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(fontSize: 12.5, color: palette.muted)),
          ),
          Expanded(
            child: Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
          ),
        ],
      ),
    );
  }
}

class PetFormScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const PetFormScreen({super.key, required this.onNavigate});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  String _type = 'Kucing';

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
              CustomHeader(title: 'Formulir Hewan', onBack: () => widget.onNavigate('pets')),
              const SizedBox(height: 14),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: palette.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.primary, width: 2),
                      ),
                      child: Center(
                        child: VetIcon(name: VetIconName.camera, size: 32, color: palette.primary),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Unggah Foto Hewan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: palette.primary)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildField('Nama hewan', _nameController, 'Contoh: Mochi', palette),
              Text('Jenis hewan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
              const SizedBox(height: 6),
              Row(
                children: ['Kucing', 'Anjing', 'Kelinci', 'Lainnya'].map((t) {
                  final isSel = _type == t;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(t),
                      selected: isSel,
                      selectedColor: palette.primary,
                      backgroundColor: palette.surface,
                      labelStyle: TextStyle(fontWeight: FontWeight.w700, color: isSel ? Colors.white : palette.ink),
                      onSelected: (val) {
                        if (val) setState(() => _type = t);
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              _buildField('Ras', _breedController, 'Contoh: Persia, Beagle', palette),
              _buildField('Usia', _ageController, 'Contoh: 2 tahun', palette),
              _buildField('Berat badan (kg)', _weightController, 'Contoh: 3.2', palette, keyboardType: TextInputType.number),
              _buildField('Catatan khusus & alergi', _notesController, 'Tuliskan instruksi atau pantangan makanan', palette, maxLines: 3),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Simpan Profil Hewan',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profil hewan berhasil disimpan')),
                  );
                  widget.onNavigate('pets');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, String hint, VetThemePalette palette, {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              filled: true,
              fillColor: palette.surface,
              hintText: hint,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}

