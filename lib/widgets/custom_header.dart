import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';

class CustomHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final Widget? action;

  const CustomHeader({
    super.key,
    required this.title,
    this.onBack,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (onBack != null)
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: palette.muted.withValues(alpha: 0.18),
                  ),
                ),
                child: Center(
                  child: VetIcon(
                    name: VetIconName.back,
                    size: 16,
                    color: palette.ink,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 4),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: palette.ink,
                letterSpacing: -0.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: palette.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: palette.muted.withValues(alpha: 0.16),
          ),
        ),
        child: Icon(icon, size: 19, color: palette.ink),
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.size,
    required this.initials,
    this.imageUrl,
    this.imageBytes,
    this.fontSize,
  });

  final double size;
  final String initials;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final label = Text(
      initials,
      style: TextStyle(
        fontSize: fontSize ?? (size * 0.32),
        fontWeight: FontWeight.w800,
        color: palette.ink,
      ),
    );

    Widget content = Center(child: label);
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      content = Image.memory(
        imageBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(child: label),
      );
    } else if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      content = Image.network(
        imageUrl!,
        key: ValueKey(imageUrl!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Center(child: label),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: palette.peach,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
