import 'package:flutter/material.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppStateScope.maybeOf(context)?.refreshBilling();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final unpaidTotal = app.invoices
        .where((i) => i.canPay)
        .fold<double>(0, (acc, i) => acc + i.remainingAmount);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: palette.primary,
          onRefresh: () => app.refreshBilling(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomHeader(title: 'Pembayaran & Tagihan', onBack: widget.onBack),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sisa Tagihan Belum Lunas',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rp ${_fmtIdr(unpaidTotal)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (app.loadingBilling && app.invoices.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (app.billingError != null && app.invoices.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(app.billingError!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          text: 'Muat Ulang',
                          onPressed: () => app.refreshBilling(),
                        ),
                      ],
                    ),
                  )
                else if (app.invoices.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Text(
                        'Belum ada tagihan atau riwayat transaksi.',
                        style: TextStyle(color: palette.muted),
                      ),
                    ),
                  )
                else
                  ...app.invoices.map(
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
                        padding: const EdgeInsets.all(16),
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
                                  inv.invoiceNumber,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: palette.primary,
                                  ),
                                ),
                                CustomBadge(
                                  text: inv.statusLabel,
                                  tone: inv.isSettled
                                      ? 'sage'
                                      : (inv.hasPendingPayment
                                          ? 'teal'
                                          : 'yellow'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        inv.petName,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: palette.ink,
                                        ),
                                      ),
                                      Text(
                                        '${inv.clinicName} • ${inv.date}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: palette.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  inv.formattedTotal,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink,
                                  ),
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

class PaymentCheckoutScreen extends StatefulWidget {
  const PaymentCheckoutScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  String _selectedMethodCode = 'qris';
  final _refCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final app = AppStateScope.of(context);
    final inv = app.selectedInvoice;
    final invId = inv?.numericId;
    if (inv == null || invId == null) return;

    if (_selectedMethodCode == 'tunai') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran tunai diselesaikan langsung di meja kasir klinik dengan menyebutkan nomor invoice.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await app.submitPayment(
        invoiceId: invId,
        paymentMethodCode: _selectedMethodCode,
        amount: inv.remainingAmount,
        approvalReference: _refCtrl.text.trim(),
      );
      if (!mounted) return;
      widget.onNavigate('payment-result');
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
    final inv = app.selectedInvoice;

    if (inv == null) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CustomHeader(title: 'Rincian Tagihan', onBack: widget.onBack),
                const Spacer(),
                const Text('Belum ada tagihan terpilih.'),
                const Spacer(),
              ],
            ),
          ),
        ),
      );
    }

    final methods = app.paymentMethods.isNotEmpty
        ? app.paymentMethods
        : const [];

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Rincian & Bayar', onBack: widget.onBack),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(inv.invoiceNumber,
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: palette.primary)),
                        CustomBadge(
                          text: inv.statusLabel,
                          tone: 'yellow',
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${inv.petName} • ${inv.clinicName}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: palette.ink)),
                    const Divider(height: 22),
                    ...inv.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.description} x${item.quantity}',
                                style: TextStyle(
                                    fontSize: 13, color: palette.ink),
                              ),
                            ),
                            Text(
                              'Rp ${_fmtIdr(item.totalPrice)}',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: palette.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 22),
                    _PriceRow('Total Tagihan', inv.formattedTotal),
                    if (inv.paidAmount > 0)
                      _PriceRow('Sudah Dibayar', 'Rp ${_fmtIdr(inv.paidAmount)}'),
                    _PriceRow('Sisa Pembayaran', inv.formattedRemaining,
                        bold: true),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Pilih Metode Pembayaran',
                style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: palette.ink),
              ),
              const SizedBox(height: 10),
              if (methods.isEmpty)
                ...['qris', 'transfer', 'tunai'].map(
                  (code) => _MethodTile(
                    code: code,
                    label: code == 'qris'
                        ? 'QRIS'
                        : (code == 'transfer'
                            ? 'Transfer Bank'
                            : 'Tunai di Kasir Klinik'),
                    selected: _selectedMethodCode == code,
                    onTap: () => setState(() => _selectedMethodCode = code),
                  ),
                )
              else
                ...methods.map(
                  (m) => _MethodTile(
                    code: m.code,
                    label: m.name,
                    selected: _selectedMethodCode == m.code,
                    onTap: () => setState(() => _selectedMethodCode = m.code),
                  ),
                ),
              if (_selectedMethodCode == 'qris' ||
                  _selectedMethodCode == 'transfer') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _refCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nomor Referensi / Bukti Transfer (Opsional)',
                    filled: true,
                    fillColor: palette.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.sage,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Pembayaran QRIS/Transfer melalui aplikasi berstatus menunggu verifikasi kasir klinik hingga dikonfirmasi petugas.',
                    style: TextStyle(fontSize: 12, color: palette.ink),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                text: _selectedMethodCode == 'tunai'
                    ? 'Instruksi Pembayaran Tunai'
                    : (_submitting
                        ? 'Mengirim Konfirmasi...'
                        : 'Ajukan Konfirmasi Pembayaran'),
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

class PaymentResultScreen extends StatelessWidget {
  const PaymentResultScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final payment = app.latestSubmittedPayment;
    final inv = app.selectedInvoice;
    final isVerifiedPaid =
        payment?.status == 'completed' || inv?.isSettled == true;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: isVerifiedPaid ? palette.sage : palette.yellow.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isVerifiedPaid
                        ? Icons.check_circle_rounded
                        : Icons.hourglass_top_rounded,
                    size: 42,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isVerifiedPaid
                      ? 'Pembayaran Terverifikasi'
                      : 'Menunggu Verifikasi Kasir',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isVerifiedPaid
                      ? 'Invoice ${inv?.invoiceNumber ?? ''} telah lunas.'
                      : 'Pengajuan pembayaran ${payment?.paymentNumber ?? ''} via ${payment?.paymentMethodCode.toUpperCase() ?? ''} sudah tercatat dengan status pending dan akan dikonfirmasi oleh kasir klinik.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: palette.muted),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: 'Lihat Detail Invoice',
                  onPressed: () => onNavigate('receipt'),
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  text: 'Kembali ke Daftar Tagihan',
                  onPressed: () => onNavigate('payments'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final inv = AppStateScope.of(context).selectedInvoice;

    if (inv == null) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CustomHeader(title: 'Ringkasan Invoice', onBack: onBack),
                const Spacer(),
                const Text('Tidak ada data invoice.'),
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
              CustomHeader(title: 'Detail & Bukti Invoice', onBack: onBack),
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
                        Text(inv.invoiceNumber,
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: palette.primary)),
                        CustomBadge(
                          text: inv.statusLabel,
                          tone: inv.isSettled
                              ? 'sage'
                              : (inv.hasPendingPayment ? 'teal' : 'yellow'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('${inv.petName} • ${inv.clinicName}',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: palette.ink)),
                    Text('Tanggal: ${inv.date}',
                        style: TextStyle(fontSize: 12, color: palette.muted)),
                    const Divider(height: 22),
                    ...inv.items.map(
                      (i) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                                child: Text('${i.description} x${i.quantity}')),
                            Text('Rp ${_fmtIdr(i.totalPrice)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 22),
                    _PriceRow('Total', inv.formattedTotal, bold: true),
                    _PriceRow('Dibayar', 'Rp ${_fmtIdr(inv.paidAmount)}'),
                    _PriceRow('Sisa', inv.formattedRemaining),
                  ],
                ),
              ),
              if (inv.payments.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'Riwayat Transaksi Pembayaran',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: palette.ink),
                ),
                const SizedBox(height: 8),
                ...inv.payments.map(
                  (p) => Container(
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
                                '${p.paymentNumber} (${p.paymentMethodCode.toUpperCase()})',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: palette.ink),
                              ),
                              Text(
                                p.statusLabel,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 12, color: palette.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rp ${_fmtIdr(p.amount)}',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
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

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.code,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? palette.sage : palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? palette.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              code == 'qris'
                  ? Icons.qr_code_2_rounded
                  : (code == 'transfer'
                      ? Icons.account_balance_rounded
                      : Icons.payments_outlined),
              color: palette.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: palette.primary),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.value, {this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: palette.muted, fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              color: palette.ink,
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtIdr(double amount) {
  final intVal = amount.round();
  final digits = intVal.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buf.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) buf.write('.');
  }
  return intVal < 0 ? '-${buf.toString()}' : buf.toString();
}
