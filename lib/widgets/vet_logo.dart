import 'package:flutter/material.dart';
import '../core/theme/theme_provider.dart';

class VetLogo extends StatelessWidget {
  final bool compact;
  final String? tagline;

  const VetLogo({
    super.key,
    this.compact = false,
    this.tagline,
  });

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: compact ? 32 : 38,
          height: compact ? 32 : 38,
          decoration: BoxDecoration(
            color: palette.primary,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: palette.primary.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.pets_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 18,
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
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: palette.muted,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
