import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../widgets/vet_logo.dart';
import '../widgets/custom_buttons.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();

    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) widget.onFinish();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onFinish,
        child: Stack(
          children: [
            // Blob decorations
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.peach.withValues(alpha: 0.35),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -70,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.sage.withValues(alpha: 0.45),
                ),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const VetLogo(tagline: 'Platform Kesehatan Hewan Terpadu'),
                      const SizedBox(height: 36),
                      // Mascot Image
                      Image.asset(
                        AppConstants.mascotPath,
                        width: 190,
                        height: 190,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: palette.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.pets, size: 70, color: palette.primary),
                        ),
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            backgroundColor: palette.muted.withValues(alpha: 0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Memuat aplikasi...',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  const WelcomeScreen({
    super.key,
    required this.onLogin,
    required this.onRegister,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _slide = 0;

  final List<List<String>> _copy = [
    [
      'Semua Kesehatan Hewan dalam Satu Tempat',
      'Pantau rekam medis, jadwal kunjungan, dan perawatan hewan kesayanganmu.',
    ],
    [
      'Temukan Klinik dan Buat Janji',
      'Temukan klinik terpercaya dan jadwalkan kunjungan dengan mudah.',
    ],
    [
      'Jaga Kesehatan Mereka Bersama',
      'Pengingat vaksin, riwayat kesehatan, dan bantuan informasi perawatan.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const VetLogo(),
                  TextButton(
                    onPressed: widget.onLogin,
                    child: Text(
                      'Lewati',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Hero Mascot
              Image.asset(
                AppConstants.mascotPath,
                width: 220,
                height: 220,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.pets, size: 80, color: palette.primary),
                ),
              ),
              const Spacer(),
              // Eyebrow and Title
              Text(
                'KESEHATAN HEWAN, LEBIH DEKAT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: palette.primary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _copy[_slide][0],
                  key: ValueKey<int>(_slide),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: palette.ink,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _copy[_slide][1],
                  key: ValueKey<int>(_slide + 100),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: palette.muted,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Dots Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _copy.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: index == _slide ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: index == _slide ? palette.primary : palette.muted.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: _slide < 2 ? 'Lanjutkan' : 'Mulai Sekarang',
                icon: const VetIcon(name: VetIconName.arrow, size: 18, color: Colors.white),
                onPressed: () {
                  if (_slide < 2) {
                    setState(() => _slide++);
                  } else {
                    widget.onLogin();
                  }
                },
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Daftar Akun',
                onPressed: widget.onRegister,
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
