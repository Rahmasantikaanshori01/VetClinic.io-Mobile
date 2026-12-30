import 'package:flutter/material.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class ClinicsScreen extends StatefulWidget {
  const ClinicsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<ClinicsScreen> createState() => _ClinicsScreenState();
}

class _ClinicsScreenState extends State<ClinicsScreen> {
  String _search = '';
  String _filter = 'Semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStateScope.maybeOf(context)?.refreshClinics();
    });
  }

  void _applyFilter(String filter) {
    setState(() => _filter = filter);
    AppStateScope.of(context).refreshClinics(
      search: _search,
      vaccinationOnly: filter == 'Vaksinasi',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final list = app.clinics.where((c) {
      if (_filter == 'Buka Sekarang' && !c.isOpenNow) return false;
      if (_filter == 'Vaksinasi' && !c.hasVaccination) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.trim().toLowerCase();
        return c.name.toLowerCase().contains(q) ||
            c.address.toLowerCase().contains(q) ||
            c.city.toLowerCase().contains(q);
      }
      return true;
    }).toList(growable: false);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshClinics(
            search: _search,
            vaccinationOnly: _filter == 'Vaksinasi',
          ),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(title: 'Klinik Hewan', onBack: widget.onBack),
                const SizedBox(height: 16),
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
                          onChanged: (v) => setState(() => _search = v),
                          onSubmitted: (v) => app.refreshClinics(
                            search: v,
                            vaccinationOnly: _filter == 'Vaksinasi',
                          ),
                          decoration: InputDecoration(
                            hintText: 'Cari klinik atau kota...',
                            hintStyle: TextStyle(color: palette.muted, fontSize: 13),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['Semua', 'Buka Sekarang', 'Vaksinasi'].map((f) {
                      final active = _filter == f;
                      return GestureDetector(
                        onTap: () => _applyFilter(f),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: active ? palette.primary : palette.surface,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            f,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: active ? Colors.white : palette.muted,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 18),
                if (app.loadingClinics && app.clinics.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (app.clinicsError != null && app.clinics.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(app.clinicsError!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          text: 'Coba Lagi',
                          onPressed: () => app.refreshClinics(),
                        ),
                      ],
                    ),
                  )
                else if (list.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        'Belum ada klinik operasional yang cocok.',
                        style: TextStyle(color: palette.muted),
                      ),
                    ),
                  )
                else
                  ...list.map(
                    (c) => GestureDetector(
                      onTap: () {
                        app.selectedClinic = c;
                        widget.onNavigate('clinic-detail');
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: palette.ink.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: palette.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.local_hospital_rounded,
                                    color: palette.primary,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.displayName,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w800,
                                          color: palette.ink,
                                        ),
                                      ),
                                      if (c.city.isNotEmpty)
                                        Text(
                                          c.city,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: palette.primary,
                                          ),
                                        ),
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
                            const SizedBox(height: 8),
                            Text(
                              c.address,
                              style:
                                  TextStyle(fontSize: 12.5, color: palette.muted),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (c.doctorsCount > 0)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.medical_services_outlined,
                                          size: 14, color: palette.primary),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${c.doctorsCount} Dokter',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: palette.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (c.hasVaccination)
                                  const CustomBadge(
                                    text: 'Tersedia Vaksinasi',
                                    tone: 'teal',
                                  ),
                              ],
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
}

class ClinicDetailScreen extends StatefulWidget {
  const ClinicDetailScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<ClinicDetailScreen> createState() => _ClinicDetailScreenState();
}

class _ClinicDetailScreenState extends State<ClinicDetailScreen> {
  String _tab = 'Layanan';
  bool _loadingDetail = false;
  String? _detailError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchDetail());
  }

  Future<void> _fetchDetail() async {
    final app = AppStateScope.maybeOf(context);
    final clinicId = app?.selectedClinic?.numericId;
    if (app == null || clinicId == null) return;
    setState(() {
      _loadingDetail = true;
      _detailError = null;
    });
    try {
      await app.loadClinicDetail(clinicId);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _detailError = e.statusCode == 404
              ? 'Klinik ini sudah tidak aktif atau tidak lagi menerima pendaftaran.'
              : e.displayMessage;
        });
      }
      if (e.statusCode == 404) {
        await app.refreshClinics();
      }
    } finally {
      if (mounted) setState(() => _loadingDetail = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final clinic = app.selectedClinic;

    if (clinic == null) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CustomHeader(title: 'Detail Klinik', onBack: widget.onBack),
                const Spacer(),
                const Text('Belum ada klinik dipilih.'),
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
              CustomHeader(title: 'Detail Klinik', onBack: widget.onBack),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            clinic.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                        ),
                        CustomBadge(
                          text: clinic.statusLabel,
                          tone: clinic.isOpenNow ? 'sage' : 'gray',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      clinic.address,
                      style: TextStyle(fontSize: 13, color: palette.muted),
                    ),
                    if (clinic.phone.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Telp: ${clinic.phone}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: palette.primary,
                        ),
                      ),
                    ],
                    if (clinic.description != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        clinic.description!,
                        style: TextStyle(fontSize: 12.5, color: palette.muted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: ['Layanan', 'Jadwal'].map((t) {
                  final active = _tab == t;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _tab = t),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? palette.primary : palette.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            t,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: active ? Colors.white : palette.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              if (_detailError != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.pink.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _detailError!,
                        style: TextStyle(fontSize: 12.5, color: Colors.red.shade900),
                      ),
                      const SizedBox(height: 8),
                      SecondaryButton(
                        text: 'Coba Muat Ulang',
                        onPressed: _fetchDetail,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_tab == 'Layanan')
                if (_loadingDetail && clinic.services.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (clinic.services.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Klinik ini belum menambahkan daftar layanan aktif.',
                      style: TextStyle(color: palette.muted),
                    ),
                  )
                else
                  ...clinic.services.map(
                    (s) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surface,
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
                                  s.name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                Text(
                                  'Durasi ± ${s.durationMinutes} menit',
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            s.formattedPrice,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
              else ...[
                if (clinic.operatingHours.isNotEmpty) ...[
                  Text(
                    'Jam Operasional',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: clinic.operatingHours
                          .map(
                            (oh) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(oh.dayLabel,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: palette.ink)),
                                  Text(oh.displayHours,
                                      style: TextStyle(color: palette.muted)),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (clinic.uniqueDoctors.isNotEmpty) ...[
                  Text(
                    'Dokter Bertugas',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...clinic.uniqueDoctors.map(
                    (d) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: palette.sage,
                            child: Icon(Icons.medical_services_rounded,
                                color: palette.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.doctorName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                Text(
                                  d.specialization ?? d.displayWindow,
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 22),
              PrimaryButton(
                text: _detailError != null
                    ? 'Klinik Tidak Tersedia'
                    : 'Booking Klinik Ini',
                onPressed: _detailError != null
                    ? null
                    : () {
                        app.bookingPreselectedClinicId = clinic.id;
                        app.bookingPreselectedVaccination = false;
                        widget.onNavigate('booking');
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
