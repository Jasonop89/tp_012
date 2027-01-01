import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.index,
    required this.tag,
    required this.title,
    this.subtitle,
  });

  final String index;
  final String tag;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final compact = MediaQuery.sizeOf(context).width < 680;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: palette.accent.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                index,
                style: AppFonts.monoStyle(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: palette.accent,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                '// $tag',
                overflow: TextOverflow.ellipsis,
                style: AppFonts.monoStyle(
                  size: 11.5,
                  color: palette.textMuted,
                  letterSpacing: 1.4,
                ),
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 14),
              Container(width: 64, height: 1, color: palette.borderStrong),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: AppFonts.displayStyle(
            size: compact ? 28 : 36,
            color: palette.textPrimary,
            letterSpacing: -0.9,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              subtitle!,
              style: AppFonts.bodyStyle(size: 15, color: palette.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}
