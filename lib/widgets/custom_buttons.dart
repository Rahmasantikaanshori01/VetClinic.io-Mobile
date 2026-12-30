import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool fullWidth;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    String? label,
    String? text,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.isLoading = false,
  }) : label = label ?? text ?? '';

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final isLightPrimary =
        ThemeData.estimateBrightnessForColor(palette.primary) == Brightness.light;
    final foregroundColor =
        isLightPrimary ? const Color(0xFF152F2E) : Colors.white;

    Widget btn = ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: foregroundColor,
        elevation: 0,
        shadowColor: palette.primary.withValues(alpha: 0.3),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: isLoading ? null : onPressed,
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading) ...[
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foregroundColor,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: foregroundColor,
              ),
            ),
          ),
          if (!isLoading && icon != null) ...[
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
