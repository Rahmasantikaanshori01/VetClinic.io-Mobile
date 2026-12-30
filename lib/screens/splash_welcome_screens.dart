import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/vet_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinish,
  });

  final ValueChanged<bool> onFinish;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _progress = 0.0;
  bool _restoringStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_restoringStarted) {
      _restoringStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _boot();
        }
      });
    }
  }

  Future<void> _boot() async {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _progress = 0.45);
    });
    final app = AppStateScope.of(context);
    final restoreFuture = app.restoreSession();
    final delayFuture = Future<void>.delayed(const Duration(milliseconds: 900));
    final authenticated = await restoreFuture;
    await delayFuture;
    if (!mounted) return;
    setState(() => _progress = 1.0);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    widget.onFinish(authenticated);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: palette.bg,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VetLogo(tagline: AppConstants.appTagline),
                const SizedBox(height: 28),
                Container(
                  width: 148,
                  height: 5,
                  decoration: BoxDecoration(
                    color: palette.surface2,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      width: 148 * _progress,
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 36,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                AppConstants.appVersion,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: palette.muted,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 134,
                        height: 134,
                        decoration: BoxDecoration(
                          color: palette.sage,
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: ClipOval(
                            child: Image.asset(
                              AppConstants.mascotPath,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  const VetLogo(compact: true),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'Rawat hewan kesayangan\ntanpa ribet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                          height: 1.2,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Pantau jadwal vaksinasi, booking klinik hewan, dan akses catatan medis kapan saja.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: palette.muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _FeatureItem(
                        icon: Icons.event_available_rounded,
                        iconBg: palette.sage,
                        title: 'Booking & antrean langsung',
                        subtitle:
                            'Pilih klinik terdekat & pantau giliran dari rumah',
                      ),
                      const SizedBox(height: 12),
                      _FeatureItem(
                        icon: Icons.folder_shared_rounded,
                        iconBg: palette.peach,
                        title: 'Rekam medis digital aman',
                        subtitle:
                            'Riwayat vaksin, resep dokter, & kontrol ulang rapi',
                      ),
                      const SizedBox(height: 12),
                      _FeatureItem(
                        icon: Icons.auto_awesome_rounded,
                        iconBg: palette.lavender,
                        title: 'Konsultasi asisten Tanya AI',
                        subtitle:
                            'Jawaban cepat 24/7 terkait perawatan harian hewan',
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                  Column(
                    children: [
                      PrimaryButton(
                        text: 'Mulai Sekarang',
                        onPressed: () => onNavigate('register'),
                      ),
                      const SizedBox(height: 10),
                      SecondaryButton(
                        text: 'Masuk ke Akun',
                        onPressed: () => onNavigate('login'),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Dengan masuk, kamu menyetujui Syarat & Ketentuan serta Kebijakan Privasi VetClinic.io.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: palette.muted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Container(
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: palette.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
