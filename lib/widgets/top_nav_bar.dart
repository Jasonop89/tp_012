import 'dart:ui';

import 'package:flutter/material.dart';

import '../data/cv_data.dart';
import '../theme/app_theme.dart';
import 'motion_widgets.dart';

class NavItem {
  const NavItem({required this.id, required this.label});
  final String id;
  final String label;
}

class TopNavBar extends StatelessWidget {
  const TopNavBar({
    super.key,
    required this.items,
    required this.activeId,
    required this.scrollProgress,
    required this.isDark,
    required this.onSelect,
    required this.onToggleTheme,
    required this.onCopyEmail,
  });

  final List<NavItem> items;
  final String activeId;
  final double scrollProgress;
  final bool isDark;
  final ValueChanged<String> onSelect;
  final VoidCallback onToggleTheme;
  final VoidCallback onCopyEmail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 940;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: palette.navGlass,
            border: Border(
              bottom: BorderSide(color: palette.border.withValues(alpha: 0.9)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Scroll progress hairline
              Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: scrollProgress.clamp(0.0, 1.0),
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [palette.accent, palette.accentSecondary],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 32 : 16,
                  vertical: 10,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Row(
                      children: [
                        // Brand mark
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: () => onSelect('hero'),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: palette.accent.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(7),
                                        border: Border.all(
                                          color: palette.accent.withValues(
                                            alpha: 0.6,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        ProfileData.initials,
                                        style: AppFonts.monoStyle(
                                          size: 11,
                                          weight: FontWeight.w700,
                                          color: palette.accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        width < 460
                                            ? 'TNE // CV'
                                            : 'TNE // PORTFOLIO',
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.monoStyle(
                                          size: 12,
                                          weight: FontWeight.w700,
                                          color: palette.textPrimary,
                                          letterSpacing: 0.9,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    BlinkingCursor(
                                      color: palette.accent,
                                      height: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (isDesktop)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: items.map((item) {
                              final active = item.id == activeId;
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: InkWell(
                                  onTap: () => onSelect(item.id),
                                  borderRadius: BorderRadius.circular(8),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? palette.accent.withValues(
                                              alpha: 0.14,
                                            )
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: active
                                            ? palette.accent.withValues(
                                                alpha: 0.4,
                                              )
                                            : Colors.transparent,
                                      ),
                                    ),
                                    child: Text(
                                      item.label,
                                      style: AppFonts.monoStyle(
                                        size: 11.4,
                                        weight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: active
                                            ? palette.accent
                                            : palette.textSecondary,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        const SizedBox(width: 8),
                        // Theme toggle with smooth animated icon switch
                        IconButton(
                          tooltip: isDark
                              ? 'Switch to Blueprint Light theme'
                              : 'Switch to Lab Dark theme',
                          onPressed: onToggleTheme,
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            transitionBuilder: (child, anim) =>
                                RotationTransition(
                                  turns: anim,
                                  child: FadeTransition(
                                    opacity: anim,
                                    child: child,
                                  ),
                                ),
                            child: Icon(
                              isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              key: ValueKey(isDark),
                              size: 20,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        if (isDesktop) ...[
                          const SizedBox(width: 6),
                          OutlinedButton.icon(
                            onPressed: onCopyEmail,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: palette.accent,
                              side: BorderSide(
                                color: palette.accent.withValues(alpha: 0.6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(
                              Icons.mail_outline_rounded,
                              size: 16,
                            ),
                            label: Text(
                              'CONTACT',
                              style: AppFonts.monoStyle(
                                size: 11.2,
                                weight: FontWeight.w700,
                                color: palette.accent,
                              ),
                            ),
                          ),
                        ] else
                          PopupMenuButton<String>(
                            tooltip: 'Navigate',
                            color: palette.surfaceElevated,
                            icon: Icon(
                              Icons.menu_rounded,
                              color: palette.textPrimary,
                            ),
                            onSelected: onSelect,
                            itemBuilder: (_) => items
                                .map(
                                  (item) => PopupMenuItem<String>(
                                    value: item.id,
                                    child: Text(
                                      item.label,
                                      style: AppFonts.monoStyle(
                                        size: 12,
                                        color: item.id == activeId
                                            ? palette.accent
                                            : palette.textPrimary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
