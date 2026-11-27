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
