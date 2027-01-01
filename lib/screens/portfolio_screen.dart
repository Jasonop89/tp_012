import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/cv_data.dart';
import '../theme/app_theme.dart';
import '../widgets/hero_signal_canvas.dart';
import '../widgets/lab_diagrams.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/project_detail_dialog.dart';
import '../widgets/project_diagrams.dart';
import '../widgets/section_header.dart';
import '../widgets/top_nav_bar.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0;
  double _scrollProgress = 0;
  String _activeSection = 'hero';
  String _selectedSkillFilter = 'all';
  int _courseworkTab = 0; // 0 = Y4 S1 Current, 1 = Y3 Completed
  String _clockText = _formatPhnomPenhTime();
  Timer? _clockTimer;

  final Map<String, GlobalKey> _sectionKeys = {
    'hero': GlobalKey(),
    'summary': GlobalKey(),
    'projects': GlobalKey(),
    'labs': GlobalKey(),
    'skills': GlobalKey(),
    'education': GlobalKey(),
    'languages': GlobalKey(),
  };

  static const List<NavItem> _navItems = [
    NavItem(id: 'summary', label: 'ABOUT'),
    NavItem(id: 'projects', label: 'PROJECTS'),
    NavItem(id: 'labs', label: 'LABS'),
    NavItem(id: 'skills', label: 'SKILLS'),
    NavItem(id: 'education', label: 'EDUCATION'),
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() => _clockText = _formatPhnomPenhTime());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  static String _formatPhnomPenhTime() {
    final ict = DateTime.now().toUtc().add(const Duration(hours: 7));
    final hh = ict.hour.toString().padLeft(2, '0');
    final mm = ict.minute.toString().padLeft(2, '0');
    return '$hh:$mm UTC+7';
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final max = _scrollController.position.maxScrollExtent;
    final progress = max > 0 ? (offset / max).clamp(0.0, 1.0) : 0.0;

    String active = _activeSection;
    for (final entry in _sectionKeys.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        final dy = box.localToGlobal(Offset.zero).dy;
        if (dy <= 190) {
          active = entry.key;
        }
      }
    }

    if ((offset - _scrollOffset).abs() > 2 ||
        active != _activeSection ||
        (progress - _scrollProgress).abs() > 0.002) {
      setState(() {
        _scrollOffset = offset;
        _scrollProgress = progress;
        _activeSection = active;
      });
    }
  }

  void _scrollToSection(String id) {
    final ctx = _sectionKeys[id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeInOutCubic,
      alignment: id == 'hero' ? 0.0 : 0.05,
    );
  }

  Future<void> _copyText(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied $label: $value'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width >= 1100 ? 40.0 : (width >= 680 ? 28.0 : 18.0);

    return Scaffold(
      backgroundColor: palette.bg,
      body: Stack(
        children: [
          // Persistent animated blueprint grid backdrop
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: BlueprintGridPainter(
                  gridColor: palette.gridLine,
                  accentColor: palette.accent,
                  scrollOffset: _scrollOffset,
                  isDark: context.isDark,
                ),
              ),
            ),
          ),
          // Scrollable content
          SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.only(top: 74),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHero(context),
                      const SizedBox(height: 28),
                      _buildTelemetryStrip(context),
                      const SizedBox(height: 84),
                      _buildSummarySection(context),
                      const SizedBox(height: 88),
                      _buildProjectsSection(context),
                      const SizedBox(height: 88),
                      _buildLabsSection(context),
                      const SizedBox(height: 88),
                      _buildSkillsSection(context),
                      const SizedBox(height: 88),
                      _buildEducationSection(context),
                      const SizedBox(height: 88),
                      _buildLanguagesSection(context),
                      const SizedBox(height: 84),
                      _buildFooter(context),
                      const SizedBox(height: 44),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Floating sticky glassmorphic top nav bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: TopNavBar(
              items: _navItems,
              activeId: _activeSection,
              scrollProgress: _scrollProgress,
              isDark: widget.isDark,
              onSelect: _scrollToSection,
              onToggleTheme: widget.onToggleTheme,
              onCopyEmail: () =>
                  _copyText('Email', ProfileData.links.first.value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live availability + clock pill
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: palette.accentSecondary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: palette.accentSecondary.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PulseStatusDot(color: palette.accentSecondary, size: 7),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      ProfileData.availability,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.monoStyle(
                        size: 10.2,
                        weight: FontWeight.w700,
                        color: palette.accentSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.border),
              ),
              child: Text(
                '${ProfileData.shortLocation.toUpperCase()} · $_clockText',
                style: AppFonts.monoStyle(size: 10.4, color: palette.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        // Name (placeholder)
        Text(
          ProfileData.name,
          style: AppFonts.displayStyle(
            size: width >= 680 ? 50 : 36,
            color: palette.textPrimary,
            letterSpacing: -1.4,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 14),
        // Target Title
        Text(
          ProfileData.targetTitle,
          style: AppFonts.displayStyle(
            size: width >= 680 ? 20 : 17,
            weight: FontWeight.w500,
            color: palette.accent,
            height: 1.35,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 16),
        // Location line
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 17,
              color: palette.accentAmber,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                ProfileData.location,
                style: AppFonts.bodyStyle(
                  size: 14,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Primary action CTAs
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: () => _scrollToSection('projects'),
              style: FilledButton.styleFrom(
                backgroundColor: palette.accent,
                foregroundColor: context.isDark
                    ? const Color(0xFF041016)
                    : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.radar_rounded, size: 18),
              label: Text(
                'EXPLORE PROJECTS',
                style: AppFonts.monoStyle(
                  size: 11.8,
                  weight: FontWeight.w700,
                  color: context.isDark
                      ? const Color(0xFF041016)
                      : Colors.white,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _scrollToSection('education'),
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.textPrimary,
                side: BorderSide(color: palette.borderStrong),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.school_outlined, size: 18),
              label: Text(
                'ACADEMIC TRACK',
                style: AppFonts.monoStyle(
                  size: 11.8,
                  weight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Contact Links bar (Email · Phone · GitHub · LinkedIn)
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ProfileData.links.map((link) {
            return InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _copyText(link.label, link.value),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: link.isPlaceholder
                        ? palette.border
                        : palette.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      link.icon,
                      size: 15,
                      color: link.isPlaceholder
                          ? palette.textMuted
                          : palette.accent,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      link.label,
                      style: AppFonts.monoStyle(
                        size: 11.2,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.copy_rounded,
                      size: 12,
                      color: palette.textMuted,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );

    return Container(
      key: _sectionKeys['hero'],
      padding: EdgeInsets.only(top: isWide ? 44 : 24, bottom: 16),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: RevealOnScroll(child: leftColumn)),
                const SizedBox(width: 36),
                const Expanded(
                  flex: 5,
                  child: RevealOnScroll(
                    delay: Duration(milliseconds: 140),
                    child: HeroOscilloscopePanel(),
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RevealOnScroll(child: leftColumn),
                const SizedBox(height: 28),
                const RevealOnScroll(
                  delay: Duration(milliseconds: 140),
                  child: HeroOscilloscopePanel(),
                ),
              ],
            ),
    );
  }

  Widget _buildTelemetryStrip(BuildContext context) {
    final palette = context.palette;
    final items = [
      ('Y4 S1', 'ITC Telecom & Network Eng.', palette.accent, null as double?),
      ('> 3.5', 'Cumulative GPA Target / 4.0', palette.accentSecondary, 3.5),
      ('6', 'Featured Engineering Builds', palette.accentAmber, 6.0),
      ('3', 'Languages (KM · EN 6.5 · FR A2)', const Color(0xFFA78BFA), 3.0),
    ];

    return RevealOnScroll(
      delay: const Duration(milliseconds: 180),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 820
              ? 4
              : (constraints.maxWidth >= 460 ? 2 : 1);
          final gap = 14.0;
          final tileW = (constraints.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: items.map((item) {
              return SizedBox(
                width: tileW,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.$4 != null && item.$1.startsWith('>'))
                        AnimatedMetricValue(
                          target: item.$4!,
                          formatter: (v) => '> ${v.toStringAsFixed(1)}',
                          style: AppFonts.displayStyle(
                            size: 28,
                            color: item.$3,
                          ),
                        )
                      else if (item.$4 != null)
                        AnimatedMetricValue(
                          target: item.$4!,
                          formatter: (v) => v.round().toString(),
                          style: AppFonts.displayStyle(
                            size: 28,
                            color: item.$3,
                          ),
                        )
                      else
                        Text(
                          item.$1,
                          style: AppFonts.displayStyle(
                            size: 28,
                            color: item.$3,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        item.$2,
                        style: AppFonts.bodyStyle(
                          size: 12.6,
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 880;

    return Container(
      key: _sectionKeys['summary'],
      child: RevealOnScroll(
        scrollController: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              index: '01',
              tag: 'ENGINEERING PROFILE',
              title: 'Summary',
            ),
            const SizedBox(height: 22),
            HoverLiftCard(
              padding: const EdgeInsets.all(24),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: Text(
                            ProfileData.summary,
                            style: AppFonts.bodyStyle(
                              size: 15.8,
                              color: palette.textSecondary,
                              height: 1.65,
                            ),
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(flex: 4, child: _buildFocusPillars(palette)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ProfileData.summary,
                          style: AppFonts.bodyStyle(
                            size: 15,
                            color: palette.textSecondary,
                            height: 1.62,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildFocusPillars(palette),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusPillars(AppPalette palette) {
    final pillars = [
      ('RF & Signal Processing', Icons.waves_rounded, palette.accent),
      ('Embedded / IoT Hardware', Icons.memory_rounded, palette.accentAmber),
      (
        'C Systems & Linux Ops',
        Icons.terminal_rounded,
        palette.accentSecondary,
      ),
      (
        'Flutter & FastAPI Apps',
        Icons.devices_rounded,
        const Color(0xFFA78BFA),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: pillars.map((p) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.$3.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(p.$2, size: 15, color: p.$3),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  p.$1,
                  style: AppFonts.monoStyle(
                    size: 11.6,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProjectsSection(BuildContext context) {
    final palette = context.palette;

    return Container(
      key: _sectionKeys['projects'],
      child: RevealOnScroll(
        scrollController: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              index: '02',
              tag: 'VISUAL SYSTEM ARCHIVE',
              title: 'Selected Engineering Projects',
              subtitle:
                  'Live animated architecture diagrams and simulations. '
                  'Click any card to inspect the full system breakdown — '
                  'and drag the ADC slider directly on PRJ-05.',
            ),
            const SizedBox(height: 26),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 960 ? 2 : 1;
                const gap = 20.0;
                final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;

                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: ProfileData.projects.map((project) {
                    final accent = Color(project.accentHex);
                    return SizedBox(
                      width: cardW,
                      child: HoverLiftCard(
                        accentColor: accent,
                        padding: const EdgeInsets.all(18),
                        onTap: () => showProjectDetailDialog(context, project),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Card top metadata row
                            Row(
                              children: [
                                TechTag(
                                  label: project.indexLabel,
                                  accentColor: accent,
                                  highlighted: true,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    project.category,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppFonts.monoStyle(
                                      size: 10.6,
                                      color: palette.textMuted,
                                      letterSpacing: 0.9,
                                    ),
                                  ),
                                ),
                                Text(
                                  project.period,
                                  style: AppFonts.monoStyle(
                                    size: 10.5,
                                    color: palette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Animated CustomPainter visual diagram
                            ProjectVisualDiagram(
                              type: project.visualType,
                              accent: accent,
                              height: 174,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              project.title,
                              style: AppFonts.displayStyle(
                                size: 20,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              project.shortSummary,
                              style: AppFonts.bodyStyle(
                                size: 13.8,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: project.tags
                                  .take(4)
                                  .map(
                                    (t) =>
                                        TechTag(label: t, accentColor: accent),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: accent,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  project.status,
                                  style: AppFonts.monoStyle(
                                    size: 10.2,
                                    weight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'INSPECT',
                                  style: AppFonts.monoStyle(
                                    size: 10.6,
                                    color: palette.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_outward_rounded,
                                  size: 14,
                                  color: accent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabsSection(BuildContext context) {
    final palette = context.palette;

    return Container(
      key: _sectionKeys['labs'],
      child: RevealOnScroll(
        scrollController: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              index: '03',
              tag: 'EXPERIMENTS & TOOLING',
              title: 'Independent Work & Labs',
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 900
                    ? 3
                    : (constraints.maxWidth >= 600 ? 2 : 1);
                const gap = 16.0;
                final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: ProfileData.labs.map((lab) {
                    final accent = Color(lab.accentHex);
                    return SizedBox(
                      width: w,
                      child: HoverLiftCard(
                        accentColor: accent,
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LabMiniVisual(type: lab.visualType, accent: accent),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    lab.category,
                                    style: AppFonts.monoStyle(
                                      size: 10.2,
                                      weight: FontWeight.w700,
                                      color: accent,
                                    ),
                                  ),
                                ),
                                Text(
                                  lab.period,
                                  style: AppFonts.monoStyle(
                                    size: 10.2,
                                    color: palette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              lab.title,
                              style: AppFonts.displayStyle(
                                size: 17.5,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              lab.summary,
                              style: AppFonts.bodyStyle(
                                size: 13.4,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: lab.tags
                                  .map(
                                    (t) =>
                                        TechTag(label: t, accentColor: accent),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsSection(BuildContext context) {
    final palette = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    final filteredCategories = _selectedSkillFilter == 'all'
        ? ProfileData.skillCategories
        : ProfileData.skillCategories
              .where((c) => c.id == _selectedSkillFilter)
              .toList();

    final filterBar = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _skillFilterPill(palette, 'all', 'All Domains'),
        ...ProfileData.skillCategories.map(
          (c) => _skillFilterPill(palette, c.id, c.label),
        ),
      ],
    );

    final categoryCards = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: Column(
        key: ValueKey(_selectedSkillFilter),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: filteredCategories.map((cat) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(cat.icon, size: 17, color: palette.accent),
                      const SizedBox(width: 9),
                      Text(
                        cat.label.toUpperCase(),
                        style: AppFonts.monoStyle(
                          size: 11.4,
                          weight: FontWeight.w700,
                          color: palette.textPrimary,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${cat.items.length}',
                        style: AppFonts.monoStyle(
                          size: 11,
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: cat.items
                        .map(
                          (item) => TechTag(
                            label: item,
                            highlighted: _selectedSkillFilter != 'all',
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );

    final radarPanel = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.borderStrong.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DOMAIN PROFILE // VISUAL MAP',
            style: AppFonts.monoStyle(
              size: 11,
              weight: FontWeight.w700,
              color: palette.accent,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          const EngineeringRadarChart(),
          const SizedBox(height: 6),
          Text(
            'Self-mapped across current Y4 S1 coursework, embedded lab builds, '
            'and systems tooling.',
            style: AppFonts.bodyStyle(size: 12.2, color: palette.textMuted),
          ),
        ],
      ),
    );

    return Container(
      key: _sectionKeys['skills'],
      child: RevealOnScroll(
        scrollController: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              index: '04',
              tag: 'TOOLCHAIN & HARDWARE',
              title: 'Technical Skills',
            ),
            const SizedBox(height: 20),
            filterBar,
            const SizedBox(height: 20),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: categoryCards),
                  const SizedBox(width: 22),
                  Expanded(flex: 4, child: radarPanel),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  radarPanel,
                  const SizedBox(height: 18),
                  categoryCards,
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _skillFilterPill(AppPalette palette, String id, String label) {
    final selected = _selectedSkillFilter == id;
    return InkWell(
      onTap: () => setState(() => _selectedSkillFilter = id),
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: 0.16)
              : palette.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? palette.accent : palette.border),
        ),
        child: Text(
          label,
          style: AppFonts.monoStyle(
            size: 11.2,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.accent : palette.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEducationSection(BuildContext context) {
    final palette = context.palette;
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    final courses = _courseworkTab == 0
        ? ProfileData.currentCoursework
        : ProfileData.completedCoursework;

    return Container(
      key: _sectionKeys['education'],
      child: RevealOnScroll(
        scrollController: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              index: '05',
              tag: 'ACADEMIC FOUNDATION',
              title: 'Education',
            ),
            const SizedBox(height: 24),
            HoverLiftCard(
              padding: const EdgeInsets.all(24),
              accentColor: palette.accentSecondary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildUniversityHeader(palette)),
                        const SizedBox(width: 24),
                        const GpaArcGauge(ratio: ProfileData.gpaTargetRatio),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildUniversityHeader(palette),
                        const SizedBox(height: 18),
                        const GpaArcGauge(ratio: ProfileData.gpaTargetRatio),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Divider(color: palette.border),
                  const SizedBox(height: 18),
                  // Interactive coursework switcher
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _courseTabButton(
                        palette,
                        index: 0,
                        label: 'Current Coursework (Y4 S1)',
                      ),
                      _courseTabButton(
                        palette,
                        index: 1,
                        label: 'Completed Core Coursework (Y3)',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    child: Wrap(
                      key: ValueKey(_courseworkTab),
                      spacing: 8,
                      runSpacing: 8,
                      children: courses
                          .map(
                            (course) => TechTag(
                              label: course,
                              accentColor: _courseworkTab == 0
                                  ? palette.accent
                                  : palette.accentSecondary,
                              highlighted: true,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Language Program Highlight
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.accentAmber.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: palette.accentAmber.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.translate_rounded,
                          size: 18,
                          color: palette.accentAmber,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Language Program: ${ProfileData.languageProgram}',
                            style: AppFonts.bodyStyle(
                              size: 13.5,
                              weight: FontWeight.w500,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUniversityHeader(AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            TechTag(
              label: ProfileData.currentYear,
              accentColor: palette.accentSecondary,
              highlighted: true,
            ),
            TechTag(label: ProfileData.universityLocation),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          ProfileData.university,
          style: AppFonts.displayStyle(size: 24, color: palette.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          ProfileData.degree,
          style: AppFonts.bodyStyle(
            size: 15,
            weight: FontWeight.w500,
            color: palette.accent,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Academic Goal: ${ProfileData.gpaGoal}',
          style: AppFonts.bodyStyle(size: 13.8, color: palette.textSecondary),
        ),
      ],
    );
  }

  Widget _courseTabButton(
    AppPalette palette, {
    required int index,
    required String label,
  }) {
    final selected = _courseworkTab == index;
    return InkWell(
      onTap: () => setState(() => _courseworkTab = index),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: 0.14)
              : palette.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? palette.accent : palette.border),
        ),
        child: Text(
          label,
          style: AppFonts.monoStyle(
            size: 11.2,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.accent : palette.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildLanguagesSection(BuildContext context) {
    final palette = context.palette;

    return Container(
      key: _sectionKeys['languages'],
      child: RevealOnScroll(
        scrollController: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              index: '06',
              tag: 'COMMUNICATION',
              title: 'Languages',
            ),
            const SizedBox(height: 22),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 820 ? 3 : 1;
                const gap = 16.0;
                final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: ProfileData.languages.map((lang) {
                    final color = Color(lang.accentHex);
                    final ringLabel = lang.name == 'Khmer'
                        ? 'C2'
                        : lang.name == 'English'
                        ? '6.5'
                        : 'A2';
                    return SizedBox(
                      width: w,
                      child: HoverLiftCard(
                        accentColor: color,
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            LanguageRing(
                              progress: lang.progress,
                              color: color,
                              label: ringLabel,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lang.name,
                                    style: AppFonts.displayStyle(
                                      size: 20,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    lang.level,
                                    style: AppFonts.monoStyle(
                                      size: 11.4,
                                      weight: FontWeight.w700,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    lang.detail,
                                    style: AppFonts.bodyStyle(
                                      size: 12.6,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ready to collaborate or discuss internships?',
                    style: AppFonts.displayStyle(
                      size: 22,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ProfileData.location,
                    style: AppFonts.bodyStyle(
                      size: 13.6,
                      color: palette.textMuted,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ProfileData.links.map((link) {
                  return OutlinedButton.icon(
                    onPressed: () => _copyText(link.label, link.value),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.textPrimary,
                      side: BorderSide(color: palette.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: Icon(link.icon, size: 15, color: palette.accent),
                    label: Text(
                      link.label,
                      style: AppFonts.monoStyle(
                        size: 11,
                        color: palette.textPrimary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: palette.border),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                '${ProfileData.name} · ITC Telecom & Network Engineering',
                style: AppFonts.monoStyle(size: 10.8, color: palette.textMuted),
              ),
              Text(
                'BUILT WITH FLUTTER WEB · CUSTOMPAINTER VISUALS',
                style: AppFonts.monoStyle(size: 10.8, color: palette.accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
