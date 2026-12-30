import 'package:flutter/material.dart';

import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _activeTab = 'Kunjungan';
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppStateScope.maybeOf(context);
      if (app != null) {
        app.refreshAppointments();
        app.refreshMedicalAll();
        app.refreshBilling();
      }
    });
  }

  Future<void> _refreshCurrent() async {
    final app = AppStateScope.of(context);
    await Future.wait([
      app.refreshAppointments(),
      app.refreshMedicalAll(),
      app.refreshBilling(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final query = _search.trim().toLowerCase();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.primary,
        onRefresh: _refreshCurrent,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Riwayat',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: palette.ink,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => widget.onNavigate('queue'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: palette.sage,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Antrean Live',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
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
                        decoration: InputDecoration(
                          hintText: 'Cari hewan, klinik, kode...',
                          hintStyle:
                              TextStyle(color: palette.muted, fontSize: 13),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: ['Kunjungan', 'Kesehatan', 'Pembayaran'].map((t) {
                  final active = _activeTab == t;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = t),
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
              if (_activeTab == 'Kunjungan') ...[
                if (app.loadingDashboard && app.appointments.isEmpty && app.visitHistory.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (app.appointments.isEmpty && app.visitHistory.isEmpty)
                  _EmptyHistoryBox('Belum ada riwayat janji temu atau kunjungan.')
                else ...[
                  if (app.visitHistory.isNotEmpty) ...[
                    Text(
                      'Status Kunjungan Klinik (${app.visitHistory.length})',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...app.visitHistory
                        .where((v) =>
                            query.isEmpty ||
                            v.petName.toLowerCase().contains(query) ||
                            v.clinicName.toLowerCase().contains(query) ||
                            v.visitNumber.toLowerCase().contains(query))
                        .map(
                          (v) => Container(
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
                                      child: Text(
                                        v.visitNumber,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: palette.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    CustomBadge(
                                      text: v.statusLabel,
                                      tone: v.status == 'completed'
                                          ? 'sage'
                                          : (v.status == 'cancelled' ? 'yellow' : 'teal'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${v.petName} — ${v.clinicName}',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                if (v.primaryDiagnosis != null) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    'Diagnosis: ${v.primaryDiagnosis}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 3),
                                Text(
                                  [
                                    v.visitDate,
                                    if (v.queueNumber != null) 'Antrean ${v.queueNumber}',
                                    if (v.invoiceStatus != null)
                                      'Invoice ${v.invoiceStatus == 'paid' ? 'Lunas' : v.invoiceStatus}',
                                  ].join(' • '),
                                  style: TextStyle(fontSize: 12, color: palette.muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                    const SizedBox(height: 8),
                  ],
                  if (app.appointments.isNotEmpty) ...[
                    Text(
                      'Riwayat Booking (${app.appointments.length})',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  ...app.appointments
                      .where((b) =>
                          query.isEmpty ||
                          b.petName.toLowerCase().contains(query) ||
                          b.clinicName.toLowerCase().contains(query) ||
                          b.bookingCode.toLowerCase().contains(query))
                      .map(
                        (b) => GestureDetector(
                          onTap: () {
                            app.selectedBooking = b;
                            widget.onNavigate('booking-detail');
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
                                    Expanded(
                                      child: Text(
                                        b.bookingCode,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: palette.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    CustomBadge(
                                      text: b.statusLabel,
                                      tone: b.status == 'cancelled'
                                          ? 'yellow'
                                          : 'sage',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${b.petName} — ${b.serviceName}',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${b.clinicName} • ${b.date} ${b.time} WIB',
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ] else if (_activeTab == 'Kesehatan') ...[
                if (app.loadingMedical && app.medicalRecords.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (app.medicalError != null && app.medicalRecords.isEmpty)
                  _EmptyHistoryBox(app.medicalError!)
                else if (app.medicalRecords.isEmpty)
                  _EmptyHistoryBox('Belum ada catatan rekam medis final.')
                else
                  ...app.medicalRecords
                      .where((r) =>
                          query.isEmpty ||
                          r.petName.toLowerCase().contains(query) ||
                          r.diagnosis.toLowerCase().contains(query) ||
                          r.clinicName.toLowerCase().contains(query))
                      .map(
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
                                    Expanded(
                                      child: Text(
                                        r.date,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: palette.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    CustomBadge(text: r.status, tone: 'teal'),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${r.petName}: ${r.diagnosis}',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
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
              ] else ...[
                if (app.loadingBilling && app.invoices.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (app.invoices.isEmpty)
                  _EmptyHistoryBox('Belum ada riwayat tagihan pembayaran.')
                else
                  ...app.invoices
                      .where((inv) =>
                          query.isEmpty ||
                          inv.invoiceNumber.toLowerCase().contains(query) ||
                          inv.petName.toLowerCase().contains(query) ||
                          inv.clinicName.toLowerCase().contains(query))
                      .map(
                        (inv) => GestureDetector(
                          onTap: () {
                            app.selectedInvoice = inv;
                            if (inv.numericId != null) {
                              app.loadInvoiceDetail(inv.numericId!);
                            }
                            widget.onNavigate(
                                inv.canPay ? 'payment-checkout' : 'receipt');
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
                                      inv.invoiceNumber,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: palette.primary,
                                      ),
                                    ),
                                    CustomBadge(
                                      text: inv.statusLabel,
                                      tone: inv.isSettled ? 'sage' : 'yellow',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${inv.petName} — ${inv.formattedTotal}',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${inv.clinicName} • ${inv.date}',
                                  style: TextStyle(
                                      fontSize: 12, color: palette.muted),
                                ),
                              ],
                            ),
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

class _EmptyHistoryBox extends StatelessWidget {
  const _EmptyHistoryBox(this.text);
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
          style: TextStyle(fontSize: 13, color: palette.muted),
        ),
      ),
    );
  }
}
