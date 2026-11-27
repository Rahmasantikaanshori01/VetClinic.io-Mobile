import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';
import '../widgets/vet_logo.dart';

class PaymentsScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const PaymentsScreen({super.key, required this.onNavigate});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Pembayaran',
              onBack: () => widget.onNavigate('history'),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [palette.surface, palette.surface2]),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total transaksi tahun ini', style: TextStyle(fontSize: 12.5, color: palette.muted)),
                    const SizedBox(height: 4),
                    Text('Rp 1.240.000', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: palette.ink)),
                    const SizedBox(height: 2),
                    Text('8 transaksi selesai', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: palette.primary)),
                  ],
                ),
              ),
            ),
            // Filter Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: ['Semua', 'Belum dibayar', 'Dibayar'].map((item) {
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
                      onSelected: (val) {
                        if (val) setState(() => _filter = item);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_filter == 'Semua' || _filter == 'Belum dibayar')
                    _buildInvoiceCard(
                      palette: palette,
                      clinic: 'Klinik Satwa Sejahtera',
                      date: '12 Nov 2025 · Mochi',
                      amount: 'Rp 285.000',
                      status: 'Belum dibayar',
                      tone: 'orange',
                      onTap: () => widget.onNavigate('payment'),
                    ),
                  if (_filter == 'Semua' || _filter == 'Dibayar')
                    _buildInvoiceCard(
                      palette: palette,
                      clinic: 'Klinik Hewan PawCare',
                      date: '5 Sep 2025 · Mochi',
                      amount: 'Rp 250.000',
                      status: 'Dibayar',
                      tone: 'sage',
                      onTap: () => widget.onNavigate('receipt'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceCard({
    required VetThemePalette palette,
    required String clinic,
    required String date,
    required String amount,
    required String status,
    required String tone,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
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
                name: status == 'Dibayar' ? VetIconName.check : VetIconName.receipt,
                size: 20,
                color: palette.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomBadge(text: status, tone: tone),
                  const SizedBox(height: 4),
                  Text(clinic, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                  Text(date, style: TextStyle(fontSize: 12, color: palette.muted)),
                ],
              ),
            ),
            Text(amount, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: palette.ink)),
          ],
        ),
      ),
    );
  }
}

class PaymentCheckoutScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const PaymentCheckoutScreen({super.key, required this.onNavigate});

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  String _method = 'QRIS';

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
              CustomHeader(
                title: 'Rincian Pembayaran',
                onBack: () => widget.onNavigate('payments'),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tagihan Kunjungan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: palette.muted)),
                    const SizedBox(height: 4),
                    Text('Klinik Satwa Sejahtera', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: palette.ink)),
                    const SizedBox(height: 14),
                    _buildPriceRow('Konsultasi Dokter', 'Rp 100.000', palette),
                    _buildPriceRow('Amoxicillin Drop 15ml', 'Rp 95.000', palette),
                    _buildPriceRow('Tindakan Suportif', 'Rp 70.000', palette),
                    _buildPriceRow('Biaya Administrasi', 'Rp 20.000', palette),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: palette.ink)),
                        Text('Rp 285.000', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.primary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('Pilih Metode Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMethodButton('QRIS', VetIconName.qr, _method == 'QRIS', palette),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMethodButton('Transfer', VetIconName.card, _method == 'Transfer', palette),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildMethodButton('Tunai', VetIconName.receipt, _method == 'Tunai', palette),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_method == 'QRIS') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: QrImageView(
                          data: '00020101021126580014ID.LINKAJA.WWW011893600014000000000052045999530336054062850005802ID5921KLINIK SATWA SEJAHTE6007JAKARTA61051216062070703A016304',
                          version: QrVersions.auto,
                          size: 160.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Pindai QR dengan aplikasi m-Banking atau e-Wallet apa saja.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: palette.muted),
                      ),
                    ],
                  ),
                ),
              ] else if (_method == 'Transfer') ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Transfer Bank BCA', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                      const SizedBox(height: 4),
                      Text('Nomor Rekening: 8820 1928 3810', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: palette.primary)),
                      Text('a.n. Klinik Satwa Sejahtera PT', style: TextStyle(fontSize: 12, color: palette.muted)),
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      VetIcon(name: VetIconName.receipt, size: 28, color: palette.primary),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Tunjukkan nomor tagihan INV/VTC/1125/0089 kepada kasir klinik setelah sesi pemeriksaan.',
                          style: TextStyle(fontSize: 12.5, color: palette.ink, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              PrimaryButton(
                label: _method == 'Tunai' ? 'Pilih Pembayaran Tunai' : 'Konfirmasi Pembayaran',
                onPressed: () => widget.onNavigate('paymentSuccess'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow(String item, String price, VetThemePalette palette) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(item, style: TextStyle(fontSize: 13, color: palette.muted)),
          Text(price, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
        ],
      ),
    );
  }

  Widget _buildMethodButton(String label, VetIconName icon, bool isSel, VetThemePalette palette) {
    return GestureDetector(
      onTap: () => setState(() => _method = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSel ? palette.primary : palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSel ? palette.primary : palette.muted.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            VetIcon(name: icon, size: 20, color: isSel ? Colors.white : palette.ink),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: isSel ? Colors.white : palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentResultScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const PaymentResultScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: VetIcon(name: VetIconName.check, size: 40, color: palette.primary),
                ),
              ),
              const SizedBox(height: 20),
              Image.asset(AppConstants.mascotPath, width: 130, height: 130, fit: BoxFit.contain),
              const SizedBox(height: 20),
              Text(
                'Pembayaran Berhasil!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: palette.ink),
              ),
              const SizedBox(height: 8),
              Text(
                'Pembayaran sebesar Rp 285.000 telah diterima Klinik Satwa Sejahtera.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: palette.muted),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Lihat Bukti Pembayaran',
                onPressed: () => onNavigate('receipt'),
              ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'Kembali ke Beranda',
                onPressed: () => onNavigate('home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReceiptScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const ReceiptScreen({super.key, required this.onNavigate});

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
                title: 'Bukti Pembayaran',
                onBack: () => onNavigate('payments'),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10),
                  ],
                ),
                child: Column(
                  children: [
                    const VetLogo(),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: palette.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
                      child: VetIcon(name: VetIconName.check, size: 24, color: palette.primary),
                    ),
                    const SizedBox(height: 10),
                    Text('Pembayaran Berhasil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: palette.ink)),
                    Text('12 November 2025 · 09.30 WIB', style: TextStyle(fontSize: 12, color: palette.muted)),
                    const Divider(height: 32),
                    _buildReceiptRow('Nomor invoice', 'INV/VTC/1125/0089', palette),
                    _buildReceiptRow('Klinik', 'Klinik Satwa Sejahtera', palette),
                    _buildReceiptRow('Hewan', 'Mochi', palette),
                    _buildReceiptRow('Metode', 'QRIS Dinamis', palette),
                    _buildReceiptRow('Status', 'Lunas', palette),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Bayar', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: palette.ink)),
                        Text('Rp 285.000', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: palette.primary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Unduh Bukti Pembayaran',
                icon: const VetIcon(name: VetIconName.download, size: 18, color: Colors.white),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bukti pembayaran berhasil diunduh (PDF)')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String label, String val, VetThemePalette palette) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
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

