import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';

class VetLogo extends StatelessWidget {
  final bool compact;
  final String? tagline;
  final double? size;

  const VetLogo({
    super.key,
    this.compact = false,
    this.tagline,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final double logoSize = size ?? (compact ? 36 : 56);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            AppConstants.logoPath,
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
            semanticLabel: 'Logo resmi VetClinic.io',
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                RichText(
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: palette.ink,
                      letterSpacing: -0.5,
                    ),
                    children: [
                      const TextSpan(text: 'VetClinic'),
                      TextSpan(
                        text: '.io',
                        style: TextStyle(
                          color: palette.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                if (tagline != null)
                  Text(
                    tagline!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: palette.muted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
