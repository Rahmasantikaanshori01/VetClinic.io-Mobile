import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class PetsListScreen extends StatefulWidget {
  const PetsListScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<PetsListScreen> createState() => _PetsListScreenState();
}

class _PetsListScreenState extends State<PetsListScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppStateScope.maybeOf(context);
      if (app != null) {
        app.refreshPets();
      }
    });
  }

  Future<void> _showClaimDialog(BuildContext context, AppController app) async {
    final ctrl = TextEditingController();
    String? err;
    bool busy = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Klaim Profil Walk-In'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Masukkan kode verifikasi 6 digit dari email untuk menautkan profil hewan dari kunjungan klinik sebelumnya.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kode Verifikasi',
                  border: OutlineInputBorder(),
                ),
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: const TextStyle(color: Colors.red, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: busy
                  ? null
                  : () async {
                      if (ctrl.text.trim().isEmpty) {
                        setS(() => err = 'Kode wajib diisi.');
                        return;
                      }
                      setS(() {
                        busy = true;
                        err = null;
                      });
                      try {
                        final msg = await app.claimWalkinProfile(ctrl.text.trim());
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(msg)));
                        }
                      } on ApiException catch (e) {
                        setS(() {
                          busy = false;
                          err = e.displayMessage;
                        });
                      }
                    },
              child: Text(busy ? 'Memproses...' : 'Klaim'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final filtered = app.pets.where((p) {
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.species.toLowerCase().contains(q) ||
          p.breed.toLowerCase().contains(q) ||
          p.patientCode.toLowerCase().contains(q);
    }).toList(growable: false);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshPets(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(
                  title: 'Daftar Hewan Saya',
                  onBack: widget.onBack,
                  action: GestureDetector(
                    onTap: () {
                      app.editingPet = null;
                      widget.onNavigate('pet-form');
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (app.pendingWalkinClaim) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: palette.yellow.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.verified_user_outlined, color: palette.ink),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Ada profil walk-in klinik yang menunggu verifikasi kode.',
                            style: TextStyle(fontSize: 12.5, color: palette.ink),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showClaimDialog(context, app),
                          child: const Text('Verifikasi'),
                        ),
                      ],
                    ),
                  ),
                ],
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: palette.muted, size: 19),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Cari nama hewan, spesies, kode...',
                            hintStyle: TextStyle(color: palette.muted, fontSize: 13),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (app.loadingPets && app.pets.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (app.petsError != null && app.pets.isEmpty)
                  _PetsErrorView(
                    message: app.petsError!,
                    onRetry: () => app.refreshPets(),
                  )
                else if (filtered.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Text('🐾', style: TextStyle(fontSize: 36)),
                        const SizedBox(height: 10),
                        Text(
                          app.pets.isEmpty
                              ? 'Belum ada hewan terdaftar'
                              : 'Hewan tidak ditemukan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          app.pets.isEmpty
                              ? 'Tambahkan hewan peliharaan Anda untuk mempermudah booking & pemantauan medis.'
                              : 'Coba ubah kata kunci pencarian.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: palette.muted),
                        ),
                        if (app.pets.isEmpty) ...[
                          const SizedBox(height: 16),
                          PrimaryButton(
                            text: 'Tambah Hewan',
                            onPressed: () {
                              app.editingPet = null;
                              widget.onNavigate('pet-form');
                            },
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ...filtered.map(
                    (pet) => GestureDetector(
                      onTap: () {
                        app.selectedPet = pet;
                        widget.onNavigate('pet-detail');
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: palette.ink.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: palette.sage,
                                borderRadius: BorderRadius.circular(16),
                                image: pet.photoUrl != null
                                    ? DecorationImage(
                                        image: NetworkImage(pet.photoUrl!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: pet.photoUrl == null
                                  ? Center(
                                      child: Text(pet.emoji,
                                          style: const TextStyle(fontSize: 28)),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          pet.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: palette.ink,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      CustomBadge(
                                        text: pet.status,
                                        tone: pet.isHealthy
                                            ? 'sage'
                                            : 'yellow',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${pet.species} • ${pet.breed} • ${pet.age}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.muted,
                                    ),
                                  ),
                                  if (pet.patientCode.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Kode: ${pet.patientCode}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: palette.primary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                color: palette.muted),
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
}

class PetDetailScreen extends StatelessWidget {
  const PetDetailScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  Future<void> _confirmDelete(
      BuildContext context, AppController app, Pet pet) async {
    final numId = pet.numericId;
    if (numId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus ${pet.name}?'),
        content: const Text(
          'Profil hewan akan dinonaktifkan dari daftar hewan aktif Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await app.deletePet(numId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${pet.name} dihapus dari daftar aktif.')),
        );
        onBack();
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final pet = app.selectedPet ??
        (app.pets.isNotEmpty ? app.pets.first : null);

    if (pet == null) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CustomHeader(title: 'Detail Hewan', onBack: onBack),
                const Spacer(),
                const Text('Tidak ada data hewan terpilih.'),
                const Spacer(),
              ],
            ),
          ),
        ),
      );
    }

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
                onBack: onBack,
                action: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleIconButton(
                      icon: Icons.edit_outlined,
                      onPressed: () {
                        app.editingPet = pet;
                        onNavigate('pet-form');
                      },
                    ),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.delete_outline_rounded,
                      onPressed: () => _confirmDelete(context, app, pet),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: palette.sage,
                        borderRadius: BorderRadius.circular(26),
                        image: pet.photoUrl != null
                            ? DecorationImage(
                                image: NetworkImage(pet.photoUrl!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: pet.photoUrl == null
                          ? Center(
                              child: Text(pet.emoji,
                                  style: const TextStyle(fontSize: 44)),
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      pet.name,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pet.species} • ${pet.breed}${pet.patientCode.isNotEmpty ? ' • ${pet.patientCode}' : ''}',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: palette.muted),
                    ),
                    const SizedBox(height: 10),
                    CustomBadge(
                      text: pet.status,
                      tone: pet.isHealthy ? 'sage' : 'yellow',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _PetStatTile(label: 'Usia', value: pet.age),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PetStatTile(label: 'Berat', value: pet.weight),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _PetStatTile(label: 'Kelamin', value: pet.gender),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(
                      label: 'Nomor Microchip',
                      value: pet.microchipNumber ?? '-',
                    ),
                    const Divider(height: 18),
                    _InfoRow(
                      label: 'Catatan Alergi',
                      value: pet.allergiesNotes ?? 'Tidak ada alergi tercatat',
                    ),
                    const Divider(height: 18),
                    _InfoRow(
                      label: 'Catatan Khusus',
                      value: pet.specialNotes ?? '-',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                text: 'Lihat Buku Medis ${pet.name}',
                onPressed: () {
                  app.medicalFilterPetId = pet.numericId;
                  onNavigate('medical');
                },
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                text: 'Buat Jadwal Booking',
                onPressed: () => onNavigate('booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PetFormScreen extends StatefulWidget {
  const PetFormScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _microchipCtrl = TextEditingController();
  final _allergiesCtrl = TextEditingController();
  final _specialNotesCtrl = TextEditingController();

  String _species = 'Kucing';
  String _sex = 'Jantan';
  String _conditionStatus = 'Sehat';
  Uint8List? _pickedPhotoBytes;
  String? _pickedPhotoName;
  bool _initialized = false;
  bool _submitting = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final app = AppStateScope.of(context);
      app.refreshTaxonomy();
      final edit = app.editingPet;
      if (edit != null) {
        _nameCtrl.text = edit.name;
        _species = edit.species;
        _breedCtrl.text = edit.breed == '-' ? '' : edit.breed;
        _sex = ['Jantan', 'Betina', 'Unknown'].contains(edit.gender)
            ? edit.gender
            : 'Unknown';
        _birthDateCtrl.text = edit.birthDate ?? '';
        _weightCtrl.text =
            edit.weightKg != null ? edit.weightKg.toString() : '';
        _conditionStatus = edit.status.isNotEmpty ? edit.status : 'Sehat';
        _microchipCtrl.text = edit.microchipNumber ?? '';
        _allergiesCtrl.text = edit.allergiesNotes ?? '';
        _specialNotesCtrl.text = edit.specialNotes ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _birthDateCtrl.dispose();
    _weightCtrl.dispose();
    _microchipCtrl.dispose();
    _allergiesCtrl.dispose();
    _specialNotesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedPhotoBytes = bytes;
      _pickedPhotoName = picked.name;
    });
  }

  Future<void> _pickBirthDate() async {
    final initial = DateTime.tryParse(_birthDateCtrl.text) ??
        DateTime.now().subtract(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1995),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDateCtrl.text = picked.toIso8601String().substring(0, 10);
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama hewan wajib diisi.');
      return;
    }
    final weight = _weightCtrl.text.trim().isNotEmpty
        ? double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'))
        : null;
    if (_weightCtrl.text.trim().isNotEmpty && (weight == null || weight <= 0)) {
      setState(() => _error = 'Berat badan harus berupa angka positif (kg).');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final app = AppStateScope.of(context);
      final photoFile = _pickedPhotoBytes != null && _pickedPhotoName != null
          ? MultipartUploadFile(
              field: 'photo',
              filename: _pickedPhotoName!,
              bytes: _pickedPhotoBytes!,
            )
          : null;

      await app.createOrUpdatePet(
        editingPetId: app.editingPet?.numericId,
        name: name,
        speciesName: _species,
        breedName: _breedCtrl.text.trim(),
        sex: _sex,
        birthDate: _birthDateCtrl.text.trim().isEmpty
            ? null
            : _birthDateCtrl.text.trim(),
        weightKg: weight,
        conditionStatus: _conditionStatus,
        microchipNumber: _microchipCtrl.text.trim(),
        allergiesNotes: _allergiesCtrl.text.trim(),
        specialNotes: _specialNotesCtrl.text.trim(),
        photoFile: photoFile,
      );
      app.editingPet = null;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data hewan berhasil disimpan.')),
      );
      widget.onBack();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.displayMessage);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final isEdit = app.editingPet != null;
    final speciesOptions = {
      ...app.taxonomy.species,
      _species,
    }.toList(growable: false);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: isEdit ? 'Edit Profil Hewan' : 'Tambah Hewan Baru',
                onBack: widget.onBack,
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: palette.sage,
                      borderRadius: BorderRadius.circular(24),
                      image: _pickedPhotoBytes != null
                          ? DecorationImage(
                              image: MemoryImage(_pickedPhotoBytes!),
                              fit: BoxFit.cover,
                            )
                          : (app.editingPet?.photoUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(app.editingPet!.photoUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null),
                    ),
                    child: _pickedPhotoBytes == null &&
                            app.editingPet?.photoUrl == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined,
                                  color: palette.ink),
                              const SizedBox(height: 4),
                              Text(
                                'Foto',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: palette.ink,
                                ),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.pink.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(fontSize: 12.5, color: Colors.red.shade900),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              _FormInput(
                controller: _nameCtrl,
                label: 'Nama Hewan *',
                hint: 'Contoh: Mochi',
              ),
              const SizedBox(height: 14),
              Text(
                'Spesies *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: speciesOptions.map((sp) {
                  final active = sp == _species;
                  return ChoiceChip(
                    label: Text(sp),
                    selected: active,
                    onSelected: (_) => setState(() => _species = sp),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              _FormInput(
                controller: _breedCtrl,
                label: 'Ras / Breed',
                hint: 'Contoh: British Shorthair',
              ),
              const SizedBox(height: 14),
              Text(
                'Jenis Kelamin',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['Jantan', 'Betina', 'Unknown'].map((g) {
                  final active = _sex == g;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _sex = g),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: active ? palette.primary : palette.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            g,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: active ? Colors.white : palette.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickBirthDate,
                      child: AbsorbPointer(
                        child: _FormInput(
                          controller: _birthDateCtrl,
                          label: 'Tanggal Lahir',
                          hint: 'YYYY-MM-DD',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _FormInput(
                      controller: _weightCtrl,
                      label: 'Berat (kg)',
                      hint: '4.2',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _FormInput(
                controller: _microchipCtrl,
                label: 'Nomor Microchip (opsional)',
                hint: 'ID microchip bila ada',
              ),
              const SizedBox(height: 14),
              _FormInput(
                controller: _allergiesCtrl,
                label: 'Catatan Alergi',
                hint: 'Contoh: Alergi ayam atau antibiotik tertentu',
              ),
              const SizedBox(height: 14),
              _FormInput(
                controller: _specialNotesCtrl,
                label: 'Catatan Khusus',
                hint: 'Kebiasaan atau riwayat penting',
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: _submitting ? 'Menyimpan...' : 'Simpan Data Hewan',
                isLoading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetsErrorView extends StatelessWidget {
  const _PetsErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, size: 36, color: Colors.red.shade400),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          SecondaryButton(text: 'Coba Lagi', onPressed: onRetry),
        ],
      ),
    );
  }
}

class _PetStatTile extends StatelessWidget {
  const _PetStatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: palette.muted),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: palette.muted),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
      ],
    );
  }
}

class _FormInput extends StatelessWidget {
  const _FormInput({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: palette.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
