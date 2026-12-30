import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';

class CustomBadge extends StatelessWidget {
  final String text;
  final String tone; // 'sage', 'peach', 'lavender', 'yellow', 'pink', 'teal', 'gray', 'red', 'orange'
  final Widget? icon;

  const CustomBadge({
    super.key,
    required this.text,
    this.tone = 'teal',
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    Color bg;
    Color fg;

    switch (tone) {
      case 'sage':
        bg = palette.sage;
        fg = palette.primary;
        break;
      case 'peach':
        bg = palette.peach;
        fg = const Color(0xFF75453A);
        break;
      case 'lavender':
        bg = palette.lavender;
        fg = const Color(0xFF4A456B);
        break;
      case 'yellow':
        bg = palette.yellow.withValues(alpha: 0.3);
        fg = const Color(0xFF7A5900);
        break;
      case 'pink':
        bg = palette.pink;
        fg = const Color(0xFF733C57);
        break;
      case 'gray':
        bg = palette.muted.withValues(alpha: 0.15);
        fg = palette.muted;
        break;
      case 'red':
      case 'orange':
        bg = const Color(0xFFFFE8E3);
        fg = const Color(0xFFBA3821);
        break;
      case 'teal':
      default:
        bg = palette.primary.withValues(alpha: 0.14);
        fg = palette.primary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
