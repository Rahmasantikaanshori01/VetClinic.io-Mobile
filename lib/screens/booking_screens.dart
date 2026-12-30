import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _step = 1; // 1..7 + 8 success
  Clinic? _selectedClinic;
  Pet? _selectedPet;
  ClinicServiceModel? _selectedService;
  DoctorScheduleModel? _selectedDoctor;
  String _selectedDate = DateTime.now().toIso8601String().substring(0, 10);
  String? _selectedTime;
  ClinicAvailability? _availability;
  bool _loadingSlots = false;
  bool _loadingClinicDetail = false;
  bool _submitting = false;
  bool _consentMedical = true;
  String? _error;

  final _complaintCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  Booking? _createdBooking;
  bool _initDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initDone) {
      _initDone = true;
      final app = AppStateScope.of(context);
      app.refreshClinics();
      if (app.pets.isEmpty) app.refreshPets();
      if (app.bookingPreselectedClinicId != null) {
        final match =
            app.clinics.where((c) => c.id == app.bookingPreselectedClinicId);
        if (match.isNotEmpty) {
          _chooseClinic(match.first, advance: true);
        } else if (int.tryParse(app.bookingPreselectedClinicId!) != null) {
          _chooseClinic(
            Clinic(
              id: app.bookingPreselectedClinicId!,
              name: 'Klinik Dipilih',
              address: '',
              hasVaccination: false,
            ),
            advance: true,
          );
        }
      }
      if (app.pets.isNotEmpty) {
        _selectedPet = app.selectedPet ?? app.pets.first;
      }
    }
  }

  @override
  void dispose() {
    _complaintCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _chooseClinic(Clinic clinic, {bool advance = false}) async {
    final app = AppStateScope.of(context);
    setState(() {
      _selectedClinic = clinic;
      _selectedService = null;
      _selectedDoctor = null;
      _selectedTime = null;
      _loadingClinicDetail = true;
      _error = null;
    });
    if (clinic.numericId != null) {
      try {
        final detail =
            await app.clinicBookingRepo.fetchClinicDetail(clinic.numericId!);
        if (!mounted) return;
        if (!detail.isOperational) {
          setState(() {
            _selectedClinic = null;
            _selectedService = null;
            _error =
                'Klinik ${detail.name} sedang tidak aktif dan tidak menerima booking baru.';
          });
          await app.refreshClinics();
          return;
        }
        setState(() {
          _selectedClinic = detail;
          if (detail.services.isNotEmpty) {
            _selectedService = app.bookingPreselectedVaccination
                ? detail.services.firstWhere(
                    (s) => s.isVaccination,
                    orElse: () => detail.services.first,
                  )
                : detail.services.first;
          }
          if (advance) _step = 2;
        });
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() {
          _selectedClinic = null;
          _selectedService = null;
          _error = e.statusCode == 404
              ? 'Klinik ini sudah tidak aktif atau tidak tersedia untuk booking baru.'
              : e.displayMessage;
        });
        await app.refreshClinics();
      } finally {
        if (mounted) setState(() => _loadingClinicDetail = false);
      }
    }
  }

  Future<void> _loadSlots() async {
    final clinicId = _selectedClinic?.numericId;
    if (clinicId == null) return;
    setState(() {
      _loadingSlots = true;
      _error = null;
    });
    try {
      final avail = await AppStateScope.of(context).clinicBookingRepo.fetchAvailability(
            clinicId: clinicId,
            date: _selectedDate,
            doctorClinicUserId: _selectedDoctor?.clinicUserId,
          );
      if (!mounted) return;
      setState(() {
        _availability = avail;
        final validSelected = avail.slots
            .any((s) => s.isAvailable && s.time == _selectedTime);
        if (!validSelected) {
          final openSlots = avail.slots.where((s) => s.isAvailable);
          _selectedTime = openSlots.isNotEmpty ? openSlots.first.time : null;
        }
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.displayMessage);
    } finally {
      if (mounted) setState(() => _loadingSlots = false);
    }
  }

  Future<void> _submitBooking() async {
    if (_submitting) return;
    final clinicId = _selectedClinic?.numericId;
    final petId = _selectedPet?.numericId;
    final serviceId = _selectedService?.id;
    final time = _selectedTime;
    final complaint = _complaintCtrl.text.trim();

    if (clinicId == null || petId == null || serviceId == null || time == null) {
      setState(() => _error = 'Lengkapi klinik, hewan, layanan, dan jadwal.');
      return;
    }
    if (complaint.isEmpty) {
      setState(() => _error = 'Keluhan awal wajib diisi.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final created = await AppStateScope.of(context).createAppointment(
        clinicId: clinicId,
        petId: petId,
        clinicServiceId: serviceId,
        doctorClinicUserId: _selectedDoctor?.clinicUserId,
        appointmentDate: _selectedDate,
        appointmentTime: time,
        complaint: complaint,
        notes: _notesCtrl.text.trim(),
        consentMedicalAccess: _consentMedical,
      );
      if (!mounted) return;
      setState(() {
        _createdBooking = created;
        _step = 8;
      });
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

    if (_step == 8 && _createdBooking != null) {
      return _buildSuccessScreen(context, _createdBooking!);
    }

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomHeader(
                    title: 'Booking Kunjungan',
                    onBack: () {
                      if (_step > 1) {
                        setState(() {
                          _step--;
                          _error = null;
                        });
                      } else {
                        widget.onBack();
                      }
                    },
                    action: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_step / 7',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _step / 7,
                      minHeight: 6,
                      backgroundColor: palette.surface2,
                      color: palette.primary,
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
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
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _buildStepBody(app),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: PrimaryButton(
                text: _step == 7
                    ? (_submitting ? 'Memproses Booking...' : 'Konfirmasi Booking')
                    : 'Lanjut',
                isLoading: _submitting || _loadingClinicDetail,
                onPressed: (_submitting || _loadingClinicDetail)
                    ? null
                    : () => _handleNextStep(app),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNextStep(AppController app) {
    setState(() => _error = null);
    switch (_step) {
      case 1:
        if (_selectedClinic == null) {
          setState(() => _error = 'Pilih salah satu klinik tujuan.');
          return;
        }
        setState(() => _step = 2);
        break;
      case 2:
        if (_selectedPet == null) {
          setState(() => _error = 'Pilih atau daftarkan hewan terlebih dahulu.');
          return;
        }
        setState(() => _step = 3);
        break;
      case 3:
        if (_selectedService == null) {
          setState(() => _error = 'Pilih layanan yang dibutuhkan.');
          return;
        }
        setState(() => _step = 4);
        break;
      case 4:
        setState(() => _step = 5);
        _loadSlots();
        break;
      case 5:
        if (_selectedTime == null) {
          setState(() => _error = 'Pilih jam kunjungan yang tersedia.');
          return;
        }
        setState(() => _step = 6);
        break;
      case 6:
        if (_complaintCtrl.text.trim().isEmpty) {
          setState(() => _error = 'Keluhan awal wajib diisi.');
          return;
        }
        setState(() => _step = 7);
        break;
      case 7:
        _submitBooking();
        break;
    }
  }

  Widget _buildStepBody(AppController app) {
    final palette = ThemeScope.of(context);
    switch (_step) {
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '1. Pilih Klinik Tujuan',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.ink),
                  ),
                ),
                TextButton.icon(
                  onPressed:
                      app.loadingClinics ? null : () => app.refreshClinics(),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Segarkan'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (app.loadingClinics && app.clinics.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (app.clinicsError != null && app.clinics.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(app.clinicsError!, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    SecondaryButton(
                      text: 'Coba Lagi',
                      onPressed: () => app.refreshClinics(),
                    ),
                  ],
                ),
              )
            else if (app.clinics.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Belum ada klinik aktif yang tersedia untuk booking saat ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.muted),
                ),
              )
            else
              ...app.clinics.map((c) {
                final active = _selectedClinic?.id == c.id;
                return GestureDetector(
                  onTap: () => _chooseClinic(c),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: active ? palette.sage : palette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? palette.primary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: active
                                ? Colors.white
                                : palette.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.local_hospital_rounded,
                              color: palette.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.displayName,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink)),
                              Text(c.address,
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        CustomBadge(
                          text: c.statusLabel,
                          tone: c.isOpenNow ? 'sage' : 'gray',
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '2. Pilih Hewan Peliharaan',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.ink),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    app.editingPet = null;
                    widget.onNavigate('pet-form');
                  },
                  child: const Text('+ Hewan Baru'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (app.pets.isEmpty)
              const Text('Belum ada hewan terdaftar. Silakan tambah hewan baru.')
            else
              ...app.pets.map((p) {
                final active = _selectedPet?.id == p.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedPet = p),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: active ? palette.sage : palette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? palette.primary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(p.emoji, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink)),
                              Text('${p.species} • ${p.breed}',
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted)),
                            ],
                          ),
                        ),
                        if (active)
                          Icon(Icons.check_circle_rounded,
                              color: palette.primary),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );

      case 3:
        final services = _selectedClinic?.services ?? const <ClinicServiceModel>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '3. Pilih Layanan',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
            ),
            const SizedBox(height: 12),
            if (services.isEmpty)
              const Text('Tidak ada layanan aktif pada klinik ini.')
            else
              ...services.map((s) {
                final active = _selectedService?.id == s.id;
                return GestureDetector(
                  onTap: () => setState(() => _selectedService = s),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: active ? palette.sage : palette.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: active ? palette.primary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink)),
                              Text('± ${s.durationMinutes} menit',
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted)),
                            ],
                          ),
                        ),
                        Text(s.formattedPrice,
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: palette.primary)),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );

      case 4:
        final doctors = _selectedClinic?.uniqueDoctors ?? const <DoctorScheduleModel>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '4. Pilih Dokter (Opsional)',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() => _selectedDoctor = null),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _selectedDoctor == null ? palette.sage : palette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedDoctor == null
                        ? palette.primary
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: palette.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pilihkan Dokter Jaga Tercepat',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: palette.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ...doctors.map((d) {
              final active = _selectedDoctor?.clinicUserId == d.clinicUserId;
              return GestureDetector(
                onTap: () => setState(() => _selectedDoctor = d),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: active ? palette.sage : palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? palette.primary : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline_rounded, color: palette.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.doctorName,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink)),
                            Text(d.specialization ?? d.displayWindow,
                                style: TextStyle(
                                    fontSize: 12, color: palette.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );

      case 5:
        final dates = List.generate(7, (i) {
          final dt = DateTime.now().add(Duration(days: i));
          return dt.toIso8601String().substring(0, 10);
        });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '5. Pilih Tanggal & Jam Kunjungan',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: dates.map((d) {
                  final active = _selectedDate == d;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedDate = d);
                      _loadSlots();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: active ? palette.primary : palette.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : palette.ink,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 18),
            if (_loadingSlots)
              const Center(child: CircularProgressIndicator())
            else if (_availability?.isClosed == true)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.pink.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Klinik tutup pada tanggal yang dipilih. Silakan pilih tanggal lain.',
                ),
              )
            else if (_availability == null || _availability!.slots.isEmpty)
              const Text('Tidak ada slot jadwal tersedia pada tanggal ini.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availability!.slots.map((slot) {
                  final active = _selectedTime == slot.time;
                  return ChoiceChip(
                    label: Text('${slot.time} WIB'),
                    selected: active,
                    onSelected: slot.isAvailable
                        ? (_) => setState(() => _selectedTime = slot.time)
                        : null,
                  );
                }).toList(),
              ),
          ],
        );

      case 6:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '6. Keluhan & Catatan Tambahan',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _complaintCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Keluhan Utama *',
                hintText: 'Contoh: Nafsu makan berkurang sejak 2 hari lalu',
                filled: true,
                fillColor: palette.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Catatan Tambahan (Opsional)',
                filled: true,
                fillColor: palette.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _consentMedical,
              onChanged: (v) => setState(() => _consentMedical = v ?? true),
              title: Text(
                'Izinkan dokter melihat ringkasan riwayat medis ${_selectedPet?.name ?? 'hewan'}',
                style: TextStyle(fontSize: 13, color: palette.ink),
              ),
            ),
          ],
        );

      case 7:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '7. Ringkasan Booking',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SummaryRow('Klinik', _selectedClinic?.name ?? '-'),
                  _SummaryRow('Hewan', _selectedPet?.name ?? '-'),
                  _SummaryRow('Layanan', _selectedService?.name ?? '-'),
                  _SummaryRow(
                      'Dokter', _selectedDoctor?.doctorName ?? 'Dokter Jaga'),
                  _SummaryRow('Jadwal', '$_selectedDate • $_selectedTime WIB'),
                  _SummaryRow('Keluhan', _complaintCtrl.text.trim()),
                  if (_selectedService != null)
                    _SummaryRow(
                        'Estimasi Biaya', _selectedService!.formattedPrice),
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _buildSuccessScreen(BuildContext context, Booking booking) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final qrPayload = booking.qrCheckInPayload;
    final ownerDisplay = booking.ownerName ?? app.currentUser?.name;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    CustomBadge(
                        text: booking.statusLabel, tone: 'sage'),
                    const SizedBox(height: 12),
                    Text(
                      booking.bookingCode,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (qrPayload != null)
                      QrImageView(
                        data: qrPayload,
                        version: QrVersions.auto,
                        size: 160,
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: palette.surface2,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'QR Check-In akan tersedia setelah booking dikonfirmasi oleh klinik.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: palette.muted, fontSize: 12.5),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      '${booking.clinicName}\n${booking.petName}${ownerDisplay != null && ownerDisplay.isNotEmpty ? ' • $ownerDisplay' : ''}\n${booking.date} • ${booking.time} WIB',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      booking.queueStatusSummary,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: palette.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: 'Pantau Antrean',
                onPressed: () {
                  app.selectedBooking = booking;
                  widget.onNavigate('queue');
                },
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                text: 'Kembali ke Beranda',
                onPressed: () => widget.onNavigate('home'),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  bool _busy = false;

  Future<void> _handleCancel(Booking booking) async {
    final numId = booking.numericId;
    if (numId == null) return;
    final reasonCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Janji Temu?'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(
            labelText: 'Alasan pembatalan (opsional)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Batalkan',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    final reason = reasonCtrl.text.trim();
    reasonCtrl.dispose();
    if (confirm != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await AppStateScope.of(context)
          .cancelAppointment(numId, reason: reason);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Janji temu berhasil dibatalkan.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleReschedule(Booking booking) async {
    final numId = booking.numericId;
    if (numId == null) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (date == null || !mounted) return;
    final dateStr = date.toIso8601String().substring(0, 10);

    final app = AppStateScope.of(context);
    try {
      final avail = await app.clinicBookingRepo.fetchAvailability(
        clinicId: booking.clinicId,
        date: dateStr,
        doctorClinicUserId: booking.doctorClinicUserId,
      );
      if (!mounted) return;
      final openSlots =
          avail.slots.where((s) => s.isAvailable).toList(growable: false);
      if (openSlots.isEmpty || avail.isClosed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Tidak ada slot tersedia pada tanggal tersebut.')),
        );
        return;
      }

      String chosenTime = openSlots.first.time;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setS) => AlertDialog(
            title: Text('Pilih Jam ($dateStr)'),
            content: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: openSlots.map((slot) {
                return ChoiceChip(
                  label: Text(slot.time),
                  selected: chosenTime == slot.time,
                  onSelected: (_) => setS(() => chosenTime = slot.time),
                );
              }).toList(),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Batal')),
              ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Simpan Jadwal')),
            ],
          ),
        ),
      );
      if (ok != true || !mounted) return;
      setState(() => _busy = true);
      await app.rescheduleAppointment(
        numId,
        appointmentDate: dateStr,
        appointmentTime: chosenTime,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jadwal kunjungan berhasil diubah.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final booking = app.selectedBooking ??
        (app.appointments.isNotEmpty ? app.appointments.first : null);

    if (booking == null) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CustomHeader(title: 'Detail Booking', onBack: widget.onBack),
                const Spacer(),
                const Text('Belum ada data janji temu terpilih.'),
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
              CustomHeader(title: 'Detail Booking', onBack: widget.onBack),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    CustomBadge(
                      text: booking.statusLabel,
                      tone: booking.status == 'cancelled' ? 'yellow' : 'sage',
                    ),
                    const SizedBox(height: 10),
                    Text(
                      booking.bookingCode,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (booking.qrCheckInPayload != null) ...[
                      QrImageView(
                        data: booking.qrCheckInPayload!,
                        version: QrVersions.auto,
                        size: 132,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tunjukkan QR ini ke resepsionis saat tiba di klinik.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5, color: palette.muted),
                      ),
                    ] else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: palette.surface2,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          booking.status == 'pending'
                              ? 'Booking masih menunggu konfirmasi klinik. QR Check-In akan muncul setelah dikonfirmasi.'
                              : 'QR Check-In tidak aktif untuk status ${booking.statusLabel}.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: palette.muted),
                        ),
                      ),
                  ],
                ),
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
                    _SummaryRow('Klinik', booking.clinicName),
                    _SummaryRow('Hewan', booking.petName),
                    _SummaryRow(
                      'Pemilik',
                      booking.ownerName ?? app.currentUser?.name ?? '-',
                    ),
                    _SummaryRow('Layanan', booking.serviceName),
                    _SummaryRow('Dokter', booking.doctorName ?? 'Dokter Jaga'),
                    _SummaryRow('Tanggal & Jam', '${booking.date} • ${booking.time} WIB'),
                    _SummaryRow(
                      'Nomor Antrean',
                      booking.queueNumber ?? booking.queueStatusSummary,
                    ),
                    _SummaryRow('Keluhan', booking.complaint),
                    if (booking.cancellationReason != null)
                      _SummaryRow('Alasan Batal', booking.cancellationReason!),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (booking.isActive) ...[
                SecondaryButton(
                  text: 'Lihat di Halaman Nomor Antrean',
                  onPressed: () => widget.onNavigate('queue'),
                ),
                const SizedBox(height: 10),
              ],
              if (booking.isReschedulable) ...[
                PrimaryButton(
                  text: 'Ubah Jadwal (Reschedule)',
                  isLoading: _busy,
                  onPressed: _busy ? null : () => _handleReschedule(booking),
                ),
                const SizedBox(height: 10),
              ],
              if (booking.isCancellable)
                SecondaryButton(
                  text: 'Batalkan Janji Temu',
                  onPressed: _busy ? null : () => _handleCancel(booking),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: palette.muted)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
