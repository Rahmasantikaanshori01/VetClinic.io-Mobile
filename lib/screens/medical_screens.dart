import 'package:flutter/material.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class MedicalScreen extends StatefulWidget {
  const MedicalScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<MedicalScreen> createState() => _MedicalScreenState();
}

class _MedicalScreenState extends State<MedicalScreen> {
  String _tab = 'Riwayat';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppStateScope.maybeOf(context);
      if (app == null) return;
      final filterId = app.medicalFilterPetId;
      app.medicalFilterPetId = null;
      app.refreshMedicalAll(petId: filterId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshMedicalAll(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(
                  title: 'Buku Medis & Vaksin',
                  onBack: widget.onBack,
                  action: GestureDetector(
                    onTap: () => widget.onNavigate('followups'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Kontrol (${app.followUps.length})',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: ['Riwayat', 'Vaksinasi', 'Resep'].map((t) {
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
                                fontSize: 12.5,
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
                const SizedBox(height: 18),
                if (app.loadingMedical &&
                    app.medicalRecords.isEmpty &&
                    app.vaccines.isEmpty &&
                    app.prescriptions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (app.medicalError != null &&
                    app.medicalRecords.isEmpty)
                  _MedicalErrorCard(
                    message: app.medicalError!,
                    onRetry: () => app.refreshMedicalAll(),
                  )
                else if (_tab == 'Riwayat') ...[
                  if (app.medicalRecords.isEmpty)
                    _EmptyBox('Belum ada rekam medis tersedia.')
                  else
                    ...app.medicalRecords.map(
                      (r) => GestureDetector(
                        onTap: () {
                          app.selectedRecord = r;
                          if (r.numericId != null) {
                            app.loadMedicalRecordDetail(r.numericId!);
                          }
                          widget.onNavigate('medical-detail');
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    r.date,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: palette.primary,
                                    ),
                                  ),
                                  CustomBadge(
                                    text: r.status,
                                    tone: 'teal',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${r.petName} — ${r.diagnosis}',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${r.doctorName} • ${r.clinicName}',
                                style: TextStyle(
                                    fontSize: 12, color: palette.muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ] else if (_tab == 'Vaksinasi') ...[
                  if (app.vaccines.isEmpty)
                    _EmptyBox('Belum ada catatan vaksinasi.')
                  else
                    ...app.vaccines.map(
                      (v) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    v.name,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink,
                                    ),
                                  ),
                                  Text(
                                    '${v.petName} • Diberikan: ${v.date}',
                                    style: TextStyle(
                                        fontSize: 12, color: palette.muted),
                                  ),
                                  Text(
                                    'Jadwal Berikutnya: ${v.nextDue}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            CustomBadge(
                              text: v.status,
                              tone: v.status == 'Terlewat' ? 'yellow' : 'sage',
                            ),
                          ],
                        ),
                      ),
                    ),
                ] else ...[
                  if (app.prescriptions.isEmpty)
                    _EmptyBox('Belum ada resep digital dari dokter.')
                  else
                    ...app.prescriptions.map(
                      (rx) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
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
                                Text(
                                  rx.prescriptionNumber.isNotEmpty
                                      ? rx.prescriptionNumber
                                      : rx.issuedDate,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.primary,
                                  ),
                                ),
                                CustomBadge(
                                  text: rx.statusLabel,
                                  tone: rx.status == 'completed' ||
                                          rx.status == 'dispensed'
                                      ? 'sage'
                                      : 'yellow',
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${rx.petName} — ${rx.drugName}',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: palette.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              rx.dosage,
                              style: TextStyle(
                                  fontSize: 12.5, color: palette.muted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${rx.doctorName} • ${rx.clinicName}',
                              style: TextStyle(
                                  fontSize: 11.5, color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MedicalDetailScreen extends StatefulWidget {
  const MedicalDetailScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<MedicalDetailScreen> createState() => _MedicalDetailScreenState();
}

class _MedicalDetailScreenState extends State<MedicalDetailScreen> {
  int? _downloadingId;

  Future<void> _openAttachment(
      AppController app, MedicalAttachment attachment) async {
    setState(() => _downloadingId = attachment.id);
    try {
      final bytes = await app.downloadAttachment(attachment);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(attachment.fileName),
          content: attachment.isImage
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(bytes, fit: BoxFit.contain),
                )
              : Text(
                  'Lampiran berhasil diunduh secara terautentikasi (${bytes.length} byte, tipe ${attachment.mimeType ?? 'dokumen'}).',
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final record = app.selectedRecord;

    if (record == null) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CustomHeader(title: 'Detail Rekam Medis', onBack: widget.onBack),
                const Spacer(),
                const Text('Belum ada rekam medis dipilih.'),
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
              CustomHeader(title: 'Detail Rekam Medis', onBack: widget.onBack),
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
                        Text(
                          record.date,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: palette.primary,
                          ),
                        ),
                        CustomBadge(text: record.status, tone: 'sage'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      record.diagnosis,
                      style: TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${record.petName} • ${record.doctorName} • ${record.clinicName}',
                      style: TextStyle(fontSize: 12.5, color: palette.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (record.weightKg != null ||
                  record.temperatureC != null ||
                  record.heartRateBpm != null ||
                  record.respiratoryRateRpm != null) ...[
                Text(
                  'Tanda Vital Pemeriksaan',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: palette.ink),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (record.weightKg != null)
                      _VitalPill('Berat', '${record.weightKg} kg'),
                    if (record.temperatureC != null)
                      _VitalPill('Suhu', '${record.temperatureC} °C'),
                    if (record.heartRateBpm != null)
                      _VitalPill('Nadi', '${record.heartRateBpm} bpm'),
                    if (record.respiratoryRateRpm != null)
                      _VitalPill('Napas', '${record.respiratoryRateRpm} rpm'),
                  ],
                ),
                const SizedBox(height: 14),
              ],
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
                    _SectionText('Keluhan Utama', record.complaint),
                    if (record.physicalExamNotes != null)
                      _SectionText(
                          'Pemeriksaan Fisik', record.physicalExamNotes!),
                    if (record.differentialDiagnosis != null)
                      _SectionText(
                          'Diagnosis Banding', record.differentialDiagnosis!),
                    _SectionText('Rencana & Instruksi Perawatan', record.treatment),
                    if (record.nursingNotes != null)
                      _SectionText('Catatan Keperawatan', record.nursingNotes!),
                    if (record.procedures.isNotEmpty)
                      _SectionText('Tindakan Medis', record.procedures.join(', ')),
                  ],
                ),
              ),
              if (record.attachments.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Lampiran Medis (${record.attachments.length})',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: palette.ink),
                ),
                const SizedBox(height: 8),
                ...record.attachments.map(
                  (att) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          att.isImage
                              ? Icons.image_outlined
                              : Icons.description_outlined,
                          color: palette.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(att.fileName,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: palette.ink)),
                              if (att.formattedSize.isNotEmpty)
                                Text(att.formattedSize,
                                    style: TextStyle(
                                        fontSize: 11.5, color: palette.muted)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _downloadingId == att.id
                              ? null
                              : () => _openAttachment(app, att),
                          icon: _downloadingId == att.id
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(Icons.download_rounded,
                                  color: palette.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class VaccinesScreen extends StatefulWidget {
  const VaccinesScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<VaccinesScreen> createState() => _VaccinesScreenState();
}

class _VaccinesScreenState extends State<VaccinesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStateScope.maybeOf(context)?.refreshMedicalAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshMedicalAll(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(title: 'Jadwal Vaksinasi', onBack: widget.onBack),
                const SizedBox(height: 16),
                if (app.loadingMedical && app.vaccines.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (app.vaccines.isEmpty)
                  _EmptyBox('Belum ada riwayat vaksinasi tercatat.')
                else
                  ...app.vaccines.map(
                    (v) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: palette.lavender,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: Text('💉', style: TextStyle(fontSize: 20)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(v.name,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: palette.ink)),
                                Text(
                                    '${v.petName} • Berikutnya: ${v.nextDue}',
                                    style: TextStyle(
                                        fontSize: 12, color: palette.muted)),
                              ],
                            ),
                          ),
                          CustomBadge(
                            text: v.status,
                            tone: v.status == 'Terlewat' ? 'yellow' : 'sage',
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                PrimaryButton(
                  text: 'Booking Vaksinasi di Klinik',
                  onPressed: () {
                    app.bookingPreselectedVaccination = true;
                    widget.onNavigate('booking');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PrescriptionsScreen extends StatefulWidget {
  const PrescriptionsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStateScope.maybeOf(context)?.refreshMedicalAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshMedicalAll(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(title: 'Resep Digital', onBack: widget.onBack),
                const SizedBox(height: 16),
                if (app.loadingMedical && app.prescriptions.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (app.prescriptions.isEmpty)
                  _EmptyBox('Belum ada resep obat yang diterbitkan.')
                else
                  ...app.prescriptions.map(
                    (rx) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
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
                                child: Text(rx.prescriptionNumber,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: palette.primary)),
                              ),
                              const SizedBox(width: 8),
                              CustomBadge(
                                text: rx.statusLabel,
                                tone: rx.status == 'completed' ||
                                        rx.status == 'dispensed'
                                    ? 'sage'
                                    : 'teal',
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('${rx.petName} — ${rx.drugName}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: palette.ink)),
                          const SizedBox(height: 3),
                          Text(rx.dosage,
                              style: TextStyle(
                                  fontSize: 12, color: palette.muted)),
                        ],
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

class FollowUpsScreen extends StatefulWidget {
  const FollowUpsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<FollowUpsScreen> createState() => _FollowUpsScreenState();
}

class _FollowUpsScreenState extends State<FollowUpsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStateScope.maybeOf(context)?.refreshMedicalAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshMedicalAll(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(title: 'Jadwal Kontrol Ulang', onBack: widget.onBack),
                const SizedBox(height: 16),
                if (app.loadingMedical && app.followUps.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (app.followUps.isEmpty)
                  _EmptyBox('Belum ada jadwal kontrol ulang dari dokter.')
                else
                  ...app.followUps.map(
                    (f) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.title,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: palette.ink)),
                                Text('${f.petName} • ${f.date}',
                                    style: TextStyle(
                                        fontSize: 12, color: palette.muted)),
                                if (f.notes != null)
                                  Text(f.notes!,
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          color: palette.muted)),
                              ],
                            ),
                          ),
                          CustomBadge(
                            text: f.statusLabel,
                            tone: f.status == 'completed' ? 'sage' : 'teal',
                          ),
                        ],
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

class _MedicalErrorCard extends StatelessWidget {
  const _MedicalErrorCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          SecondaryButton(text: 'Muat Ulang', onPressed: onRetry),
        ],
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: palette.muted),
        ),
      ),
    );
  }
}

class _VitalPill extends StatelessWidget {
  const _VitalPill(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.sage,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: palette.ink,
        ),
      ),
    );
  }
}

class _SectionText extends StatelessWidget {
  const _SectionText(this.title, this.body);
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 11.5, color: palette.muted)),
          const SizedBox(height: 3),
          Text(
            body,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
