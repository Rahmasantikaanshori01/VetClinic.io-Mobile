import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';

class CustomBottomNav extends StatelessWidget {
  final String currentScreen;
  final Function(String screen) onNavigate;

  const CustomBottomNav({
    super.key,
    required this.currentScreen,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        boxShadow: [
          BoxShadow(
            color: palette.ink.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 16, left: 8, right: 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _buildNavItem(
                context: context,
                icon: VetIconName.home,
                label: 'Beranda',
                target: 'home',
                isActive: currentScreen == 'home',
              ),
            ),
            Expanded(
              child: _buildNavItem(
                context: context,
                icon: VetIconName.history,
                label: 'Riwayat',
                target: 'history',
                isActive: currentScreen == 'history',
              ),
            ),
            // Floating Center QR/Queue button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => onNavigate('queue'),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: palette.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: VetIcon(
                      name: VetIconName.qr,
                      size: 22,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _buildNavItem(
                context: context,
                icon: VetIconName.spark,
                label: 'Tanya AI',
                target: 'ai',
                isActive: currentScreen == 'ai',
              ),
            ),
            Expanded(
              child: _buildNavItem(
                context: context,
                icon: VetIconName.user,
                label: 'Profil',
                target: 'profile',
                isActive: currentScreen == 'profile',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required VetIconName icon,
    required String label,
    required String target,
    required bool isActive,
  }) {
    final palette = ThemeScope.of(context);
    final color = isActive ? palette.primary : palette.muted;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onNavigate(target),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VetIcon(
            name: icon,
            size: 22,
            color: color,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
