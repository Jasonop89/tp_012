import 'package:flutter/material.dart';

import '../data/cv_data.dart';
import '../theme/app_theme.dart';
import 'motion_widgets.dart';
import 'project_diagrams.dart';

/// Animated modal showcasing an expanded interactive diagram and engineering notes.
Future<void> showProjectDetailDialog(
  BuildContext context,
  EngineeringProject project,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close project details',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, _, _) => _ProjectDetailModal(project: project),
    transitionBuilder: (context, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _ProjectDetailModal extends StatelessWidget {
  const _ProjectDetailModal({required this.project});

  final EngineeringProject project;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = Color(project.accentHex);
    final compact = MediaQuery.sizeOf(context).width < 680;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 740, maxHeight: 720),
        child: Material(
          color: palette.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.55)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Modal Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 14, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                TechTag(
                                  label: project.indexLabel,
                                  accentColor: accent,
                                  highlighted: true,
                                ),
                                TechTag(
                                  label: project.category,
                                  accentColor: accent,
                                ),
                                TechTag(label: project.period),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              project.title,
                              style: AppFonts.displayStyle(
                                size: compact ? 22 : 26,
                                color: palette.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                        icon: Icon(
                          Icons.close_rounded,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                // Scrollable Body
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProjectVisualDiagram(
                          type: project.visualType,
                          accent: accent,
                          height: compact ? 185 : 220,
                          interactive: true,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'SYSTEM ARCHITECTURE',
                          style: AppFonts.monoStyle(
                            size: 11,
                            weight: FontWeight.w700,
                            color: accent,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          project.architectureNotes,
                          style: AppFonts.bodyStyle(
                            size: 14.5,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'KEY ENGINEERING HIGHLIGHTS',
                          style: AppFonts.monoStyle(
                            size: 11,
                            weight: FontWeight.w700,
                            color: accent,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...project.highlights.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: accent,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: AppFonts.bodyStyle(
                                      size: 14,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: project.tags
                              .map(
                                (tag) => TechTag(
                                  label: tag,
                                  accentColor: accent,
                                  highlighted: true,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
