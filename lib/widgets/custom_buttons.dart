import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool fullWidth;

  const PrimaryButton({
    super.key,
    String? label,
    String? text,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  }) : label = label ?? text ?? '';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    Widget btn = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: palette.primary.withValues(alpha: 0.3),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 8),
            icon!,
          ],
        ],
      ),
    );

    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: btn,
      );
    }
    return btn;
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool fullWidth;

  const SecondaryButton({
    super.key,
    String? label,
    String? text,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  }) : label = label ?? text ?? '';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    Widget btn = OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: palette.surface,
        foregroundColor: palette.ink,
        elevation: 0,
        side: BorderSide(
          color: palette.muted.withValues(alpha: 0.22),
          width: 1.2,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 8),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: palette.ink,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );

    if (fullWidth) {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: btn,
      );
    }
    return btn;
  }
}

class GoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const GoogleButton({
    super.key,
    this.onPressed,
    this.label = 'Lanjutkan dengan Google',
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: palette.surface,
          foregroundColor: palette.ink,
          side: BorderSide(
            color: palette.muted.withValues(alpha: 0.25),
            width: 1.2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF4285F4),
              ),
              child: const Text(
                'G',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
