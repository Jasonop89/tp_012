import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/cv_data.dart';

class _ProjectsPalette {
  // Rich warm obsidian-charcoal gradient shades (not plain #000000).
  static const bgTop = Color(0xFF1A130F);
  static const bgMid = Color(0xFF11100F);
  static const bgBottom = Color(0xFF0C0B0A);
  static const surface = Color(0xFF181614);
  static const surfaceHover = Color(0xFF211E1B);
  static const footerBg = Color(0xFF141210);
  static const inputBg = Color(0xFF1B1917);
  static const border = Color(0xFF2B2724);
  static const borderStrong = Color(0xFF433D37);
  static const orange = Color(0xFFFF6B1A);
  static const white = Color(0xFFFFFFFF);
  static const inkSoft = Color(0xFFE5E1DC);
  static const inkMuted = Color(0xFFA39E97);
}

TextStyle _sans({
  required double size,
  FontWeight weight = FontWeight.w400,
  Color color = _ProjectsPalette.white,
  double height = 1.45,
  double letterSpacing = -0.2,
}) {
  return TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: const ['Segoe UI', 'Roboto', 'sans-serif'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

TextStyle _mono({
  required double size,
  FontWeight weight = FontWeight.w500,
  Color color = _ProjectsPalette.inkMuted,
  double height = 1.35,
  double letterSpacing = 0.6,
}) {
  return TextStyle(
    fontFamily: 'IBM Plex Mono',
    fontFamilyFallback: const ['Cascadia Code', 'Consolas', 'monospace'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key, this.onNavigateToSection});

  final ValueChanged<String>? onNavigateToSection;

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey _contactKey = GlobalKey();
  bool _scrolled = false;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final next = _scrollController.offset > 30;
    if (next != _scrolled) setState(() => _scrolled = next);
  }

  void _goToLandingSection(String sectionId) {
    Navigator.of(context).pop();
    widget.onNavigateToSection?.call(sectionId);
  }

  void _scrollToContact() {
    final ctx = _contactKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
      alignment: 0.1,
    );
  }

  Future<void> _copy(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _ProjectsPalette.surface,
          content: Text(
            'Copied $label: $value',
            style: _mono(size: 12, color: _ProjectsPalette.white),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _ProjectsPalette.orange, width: 0.8),
          ),
        ),
      );
  }

  Future<void> _submitQuickContact() async {
    final entered = _emailController.text.trim();
    if (entered.isEmpty) {
      await _copy(ProfileData.links.first.label, ProfileData.links.first.value);
      return;
    }
    await Clipboard.setData(ClipboardData(text: entered));
    if (!mounted) return;
    _emailController.clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _ProjectsPalette.surface,
          content: Text(
            'Saved contact note: $entered (placeholder email: ${ProfileData.links.first.value})',
            style: _mono(size: 11.8, color: _ProjectsPalette.white),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _ProjectsPalette.orange, width: 0.8),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width >= 1120 ? 24.0 : (width >= 700 ? 18.0 : 12.0);

    return Scaffold(
      backgroundColor: _ProjectsPalette.bgBottom,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _ProjectsPalette.bgTop,
              _ProjectsPalette.bgMid,
              _ProjectsPalette.bgBottom,
            ],
            stops: [0.0, 0.36, 1.0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderSection(context, hPad),
                  const SizedBox(height: 60),
                  _buildAllProjectsSection(context, hPad),
                  const SizedBox(height: 80),
                  _buildProcessSection(hPad),
                  const SizedBox(height: 80),
                  _buildSpotlightSection(context, hPad),
                  const SizedBox(height: 84),
                  _buildFooter(hPad),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopNav(context, hPad),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopNav(BuildContext context, double hPad) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;
    const navLinks = [
      ('home', 'Home'),
      ('about', 'About'),
      ('projects', 'Projects'),
      ('skills', 'Skills'),
      ('education', 'Education'),
      ('showcase', 'Showcase'),
    ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _scrolled ? const Color(0xF012100E) : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: _scrolled ? _ProjectsPalette.border : Colors.transparent,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1640),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => _goToLandingSection('home'),
                      borderRadius: BorderRadius.circular(8),
                      child: Text(
                        MediaQuery.sizeOf(context).width < 480
                            ? 'TNE Portfolio'
                            : ProfileData.name,
                        overflow: TextOverflow.ellipsis,
                        style: _sans(
                          size: 17,
                          weight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ),
                  ),
                ),
                if (isDesktop) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: navLinks.map((link) {
                      final active = link.$1 == 'projects';
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: InkWell(
                          onTap: () {
                            if (active) {
                              _scrollController.animateTo(
                                0,
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutCubic,
                              );
                            } else {
                              _goToLandingSection(link.$1);
                            }
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                link.$2,
                                style: _sans(
                                  size: 13.5,
                                  weight: active
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: active
                                      ? _ProjectsPalette.white
                                      : _ProjectsPalette.inkMuted,
                                ),
                              ),
                              if (active)
                                Container(
                                  margin: const EdgeInsets.only(top: 3),
                                  width: 18,
                                  height: 2,
                                  color: _ProjectsPalette.orange,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(width: 14),
                  _PillButton(
                    label: 'Get in touch',
                    whiteBackground: true,
                    onTap: _scrollToContact,
                  ),
                ] else
                  PopupMenuButton<String>(
                    tooltip: 'Navigate',
                    color: _ProjectsPalette.surface,
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: _ProjectsPalette.white,
                    ),
                    onSelected: (id) {
                      if (id == 'projects') {
                        _scrollController.animateTo(
                          0,
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                        );
                      } else if (id == 'contact') {
                        _scrollToContact();
                      } else {
                        _goToLandingSection(id);
                      }
                    },
                    itemBuilder: (_) => [
                      ...navLinks.map(
                        (l) => PopupMenuItem(
                          value: l.$1,
                          child: Text(
                            l.$2,
                            style: _sans(
                              size: 14,
                              weight: l.$1 == 'projects'
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: l.$1 == 'projects'
                                  ? _ProjectsPalette.orange
                                  : _ProjectsPalette.white,
                            ),
                          ),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'contact',
                        child: Text(
                          'Get in touch',
                          style: _sans(
                            size: 14,
                            weight: FontWeight.w700,
                            color: _ProjectsPalette.orange,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Section 1: Page Title, Subtext & quick summary strip.
  Widget _buildHeaderSection(BuildContext context, double hPad) {
    final width = MediaQuery.sizeOf(context).width;
    final headlineSize = width >= 1100 ? 64.0 : (width >= 680 ? 48.0 : 36.0);
    const metrics = [
      ('06', 'Featured Engineering Builds'),
      ('04', 'Core Domains Covered'),
      ('2026', 'Active Build & Lab Year'),
      ('100%', 'Hands-On Prototyping'),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, width >= 900 ? 132 : 104, hPad, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => _goToLandingSection('home'),
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.arrow_back_rounded,
                        size: 15,
                        color: _ProjectsPalette.orange,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Back to Home',
                        style: _mono(
                          size: 11.4,
                          color: _ProjectsPalette.orange,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Selected Engineering Archive',
                style: _sans(
                  size: 14,
                  weight: FontWeight.w600,
                  color: _ProjectsPalette.orange,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Projects & Builds',
                style: _sans(
                  size: headlineSize,
                  weight: FontWeight.w800,
                  height: 1.02,
                  letterSpacing: -1.8,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  'A complete index of embedded IoT devices, RF and signal '
                  'processing simulations, low-level C memory labs, Linux '
                  'systemd services, biosignal R&D, and cross-platform Flutter '
                  'builds.',
                  style: _sans(
                    size: width >= 680 ? 17 : 15,
                    color: _ProjectsPalette.inkSoft,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Divider(color: _ProjectsPalette.border, height: 1),
              const SizedBox(height: 26),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 780
                      ? 4
                      : (constraints.maxWidth >= 420 ? 2 : 1);
                  const gap = 20.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: 18,
                    children: metrics.map((m) {
                      return SizedBox(
                        width: w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.$1,
                              style: _mono(
                                size: 22,
                                weight: FontWeight.w700,
                                color: _ProjectsPalette.orange,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.$2,
                              style: _sans(
                                size: 13.5,
                                color: _ProjectsPalette.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section 2: Filterable Showcase of All Projects.
  Widget _buildAllProjectsSection(BuildContext context, double hPad) {
    final categories = <String>[
      'All',
      ...{for (final p in ProfileData.projects) p.category},
    ];
    final filtered = _selectedCategory == 'All'
        ? ProfileData.projects
        : ProfileData.projects
              .where((p) => p.category == _selectedCategory)
              .toList();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                eyebrow: 'Full Catalog',
                title: 'All Engineering Projects',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final active = _selectedCategory == cat;
                  return InkWell(
                    onTap: () => setState(() => _selectedCategory = cat),
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? _ProjectsPalette.orange
                            : _ProjectsPalette.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active
                              ? _ProjectsPalette.orange
                              : _ProjectsPalette.border,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: _sans(
                          size: 12.2,
                          weight: FontWeight.w600,
                          color: active
                              ? _ProjectsPalette.white
                              : _ProjectsPalette.inkSoft,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: LayoutBuilder(
                  key: ValueKey(_selectedCategory),
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 980
                        ? 3
                        : (constraints.maxWidth >= 600 ? 2 : 1);
                    const gap = 18.0;
                    final cardW =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: filtered
                          .map(
                            (p) => SizedBox(
                              width: cardW,
                              child: _ProjectGalleryCard(
                                project: p,
                                onTap: () => _openProjectModal(context, p),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section 3: Engineering Process & Methodology (#01 - #04).
  Widget _buildProcessSection(double hPad) {
    const steps = [
      (
        '#01',
        'Research & Model',
        'Start from datasheets, RF/DSP theory, and MATLAB simulations to validate behavior before building.',
      ),
      (
        '#02',
        'Prototype & Wire',
        'Bring concepts onto ESP32-C6/S3 hardware, Wokwi, Fritzing schematics, and hands-on SMD soldering.',
      ),
      (
        '#03',
        'Build & Verify',
        'Implement cleanly in C (ASan/UBSan), Python/FastAPI, MQTT, systemd, and Flutter with reproducible checks.',
      ),
      (
        '#04',
        'Document & Ship',
        'Package architecture notes, service units, and responsive web builds ready to inspect or deploy.',
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                eyebrow: 'Engineering Workflow',
                title: 'From Signal Theory to Working Systems',
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 960
                      ? 4
                      : (constraints.maxWidth >= 560 ? 2 : 1);
                  const gap = 18.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: steps.map((s) {
                      return SizedBox(
                        width: w,
                        child: Container(
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(
                            color: _ProjectsPalette.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: _ProjectsPalette.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.$1,
                                style: _mono(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  color: _ProjectsPalette.orange,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                s.$2,
                                style: _sans(
                                  size: 19,
                                  weight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                s.$3,
                                style: _sans(
                                  size: 13.5,
                                  color: _ProjectsPalette.inkMuted,
                                  height: 1.55,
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
      ),
    );
  }

  /// Section 4: Hardware & Architecture Spotlight featuring the 3 studio renders.
  Widget _buildSpotlightSection(BuildContext context, double hPad) {
    final spotlights = [
      (
        ProfileData.projects[0],
        'assets/showcase/showcase_embedded.jpg',
        'Local-First IoT Node',
      ),
      (
        ProfileData.projects[4],
        'assets/showcase/showcase_rf_dsp.jpg',
        'Signal Quantization Lab',
      ),
      (
        ProfileData.projects[1],
        'assets/showcase/showcase_systems.jpg',
        'Persistent Linux Service',
      ),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                eyebrow: 'Featured Deep Dives',
                title: 'Hardware, DSP & Systems Highlights',
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 920 ? 3 : 1;
                  const gap = 18.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: spotlights.map((s) {
                      final project = s.$1;
                      return SizedBox(
                        width: w,
                        child: InkWell(
                          onTap: () => _openProjectModal(context, project),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: _ProjectsPalette.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: _ProjectsPalette.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 240,
                                  width: double.infinity,
                                  child: Image.asset(
                                    s.$2,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.center,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(22),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.$3.toUpperCase(),
                                        style: _mono(
                                          size: 10.6,
                                          weight: FontWeight.w700,
                                          color: _ProjectsPalette.orange,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        project.title,
                                        style: _sans(
                                          size: 19,
                                          weight: FontWeight.w700,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        project.architectureNotes,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: _sans(
                                          size: 13.2,
                                          color: _ProjectsPalette.inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        children: [
                                          Text(
                                            'Inspect project',
                                            style: _sans(
                                              size: 12.6,
                                              weight: FontWeight.w700,
                                              color: _ProjectsPalette.orange,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 15,
                                            color: _ProjectsPalette.orange,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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
      ),
    );
  }

  /// Matching 4-column footer band.
  Widget _buildFooter(double hPad) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: _contactKey,
          color: _ProjectsPalette.footerBg,
          padding: EdgeInsets.fromLTRB(hPad, 52, hPad, 34),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 820;
                      final col1 = _footerLinkColumn(
                        'Contact',
                        ProfileData.links
                            .map((l) => (l.label, () => _copy(l.label, l.value)))
                            .toList(),
                      );
                      final col2 = _footerLinkColumn('Explore', [
                        ('Home', () => _goToLandingSection('home')),
                        ('About', () => _goToLandingSection('about')),
                        (
                          'Projects',
                          () => _scrollController.animateTo(
                            0,
                            duration: const Duration(milliseconds: 420),
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                        ('Labs', () => _goToLandingSection('labs')),
                      ]);
                      final col3 = _footerLinkColumn('Background', [
                        ('Skills', () => _goToLandingSection('skills')),
                        ('Education', () => _goToLandingSection('education')),
                        ('Showcase', () => _goToLandingSection('showcase')),
                      ]);
                      final col4 = _buildFooterQuickInput();

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: col1),
                            Expanded(flex: 2, child: col2),
                            Expanded(flex: 2, child: col3),
                            const SizedBox(width: 24),
                            Expanded(flex: 4, child: col4),
                          ],
                        );
                      }

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 40,
                            runSpacing: 28,
                            children: [col1, col2, col3],
                          ),
                          const SizedBox(height: 30),
                          col4,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  Row(
                    children: List.generate(5, (i) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0
                              ? _ProjectsPalette.orange
                              : const Color(0xFF4A4A4A),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          color: _ProjectsPalette.bgBottom,
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
          child: Text(
            '© 2027 ${ProfileData.name}  ·  ${ProfileData.shortLocation} (${ProfileData.timezone})',
            textAlign: TextAlign.center,
            style: _sans(size: 11.8, color: _ProjectsPalette.inkMuted),
          ),
        ),
      ],
    );
  }

  Widget _footerLinkColumn(
    String heading,
    List<(String, VoidCallback)> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: _sans(size: 14, weight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: item.$2,
              borderRadius: BorderRadius.circular(4),
              child: Text(
                item.$1,
                style: _sans(size: 12.8, color: _ProjectsPalette.inkMuted),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterQuickInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reach Out',
          style: _sans(
            size: 13.5,
            weight: FontWeight.w600,
            color: _ProjectsPalette.inkSoft,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: TextField(
                  controller: _emailController,
                  style: _sans(size: 13, color: _ProjectsPalette.white),
                  onSubmitted: (_) => _submitQuickContact(),
                  decoration: InputDecoration(
                    hintText: 'Your email or note',
                    hintStyle: _sans(
                      size: 12.8,
                      color: _ProjectsPalette.inkMuted,
                    ),
                    filled: true,
                    fillColor: _ProjectsPalette.inputBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: _ProjectsPalette.border,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: _ProjectsPalette.orange,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: _submitQuickContact,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _ProjectsPalette.orange,
                  foregroundColor: _ProjectsPalette.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Contact',
                  style: _sans(
                    size: 13,
                    weight: FontWeight.w700,
                    color: _ProjectsPalette.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _sectionTitle({required String eyebrow, required String title}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: _sans(
            size: 13.5,
            weight: FontWeight.w600,
            color: _ProjectsPalette.orange,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: _sans(
            size: 32,
            weight: FontWeight.w700,
            height: 1.12,
            letterSpacing: -0.9,
          ),
        ),
      ],
    );
  }

  Future<void> _openProjectModal(
    BuildContext context,
    EngineeringProject project,
  ) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: Colors.black.withValues(alpha: 0.78),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, _, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 680),
          child: Material(
            color: _ProjectsPalette.surface,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _ProjectsPalette.borderStrong),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${project.indexLabel} · ${project.period}',
                                style: _mono(
                                  size: 11.2,
                                  weight: FontWeight.w700,
                                  color: _ProjectsPalette.orange,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                project.title,
                                style: _sans(
                                  size: 26,
                                  weight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: _ProjectsPalette.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      project.architectureNotes,
                      style: _sans(
                        size: 14.8,
                        color: _ProjectsPalette.inkSoft,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...project.highlights.map(
                      (h) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: _ProjectsPalette.orange,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                h,
                                style: _sans(
                                  size: 14,
                                  color: _ProjectsPalette.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: project.tags
                          .map(
                            (t) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF23201D),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _ProjectsPalette.border,
                                ),
                              ),
                              child: Text(
                                t,
                                style: _sans(
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: _ProjectsPalette.inkSoft,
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
        ),
      ),
      transitionBuilder: (context, anim, _, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.whiteBackground,
    required this.onTap,
  });

  final String label;
  final bool whiteBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = whiteBackground
        ? _ProjectsPalette.white
        : _ProjectsPalette.orange;
    final fg = whiteBackground
        ? const Color(0xFF141312)
        : _ProjectsPalette.white;
    final circleBg = whiteBackground
        ? _ProjectsPalette.orange
        : _ProjectsPalette.white;
    final circleFg = whiteBackground
        ? _ProjectsPalette.white
        : _ProjectsPalette.orange;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 6, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: _sans(size: 13, weight: FontWeight.w700, color: fg),
              ),
              const SizedBox(width: 12),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: circleBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: circleFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectGalleryCard extends StatefulWidget {
  const _ProjectGalleryCard({required this.project, required this.onTap});

  final EngineeringProject project;
  final VoidCallback onTap;

  @override
  State<_ProjectGalleryCard> createState() => _ProjectGalleryCardState();
}

class _ProjectGalleryCardState extends State<_ProjectGalleryCard> {
  bool _hovered = false;

  IconData _iconFor(ProjectVisualType type) => switch (type) {
    ProjectVisualType.espHomeIr => Icons.settings_remote_outlined,
    ProjectVisualType.fastApiLinux => Icons.dns_outlined,
    ProjectVisualType.systemsC => Icons.memory_rounded,
    ProjectVisualType.neuroDaqBci => Icons.graphic_eq_rounded,
    ProjectVisualType.matlabAdc => Icons.show_chart_rounded,
    ProjectVisualType.flutterGameCv => Icons.devices_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        transform: Matrix4.translationValues(0, _hovered ? -5 : 0, 0),
        decoration: BoxDecoration(
          color: _hovered
              ? _ProjectsPalette.surfaceHover
              : _ProjectsPalette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovered
                ? _ProjectsPalette.orange.withValues(alpha: 0.7)
                : _ProjectsPalette.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F2EF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          child: Text(
                            p.indexLabel,
                            style: _mono(
                              size: 11,
                              weight: FontWeight.w700,
                              color: const Color(0xFF141312),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Text(
                            p.period,
                            style: _mono(
                              size: 10.2,
                              color: const Color(0xFF5C5852),
                            ),
                          ),
                        ),
                        Center(
                          child: AnimatedScale(
                            scale: _hovered ? 1.08 : 1.0,
                            duration: const Duration(milliseconds: 220),
                            child: Icon(
                              _iconFor(p.visualType),
                              size: 56,
                              color: const Color(0xFF141312),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Text(
                            p.category,
                            style: _mono(
                              size: 10,
                              weight: FontWeight.w600,
                              color: _ProjectsPalette.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    p.title,
                    style: _sans(
                      size: 19,
                      weight: FontWeight.w700,
                      height: 1.2,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.shortSummary,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: _sans(size: 13.4, color: _ProjectsPalette.inkMuted),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: p.tags
                        .take(3)
                        .map(
                          (t) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF23201D),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: _ProjectsPalette.border,
                              ),
                            ),
                            child: Text(
                              t,
                              style: _sans(
                                size: 11,
                                color: _ProjectsPalette.inkSoft,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        'View details',
                        style: _sans(
                          size: 12.6,
                          weight: FontWeight.w700,
                          color: _ProjectsPalette.orange,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: _ProjectsPalette.orange,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
