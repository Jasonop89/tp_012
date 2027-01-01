import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/cv_data.dart';
import '../widgets/scroll_frame_background.dart';

class _Palette {
  static const bg = Color(0xFF000000);
  static const surface = Colors.transparent;
  static const footerBg = Colors.transparent;
  static const cardHover = Colors.transparent;
  static const inputBg = Colors.transparent;
  static const border = Color(0xFF262626);
  static const borderStrong = Color(0xFF3A3A3A);
  static const orange = Color(0xFFFF6B1A);
  static const white = Color(0xFFFFFFFF);
  static const inkSoft = Color(0xFFE0DDD8);
  static const inkMuted = Color(0xFF9A9690);
}

const _textShadow = [
  Shadow(color: Color(0xB8000000), blurRadius: 10, offset: Offset(0, 1)),
];

TextStyle _sans({
  required double size,
  FontWeight weight = FontWeight.w400,
  Color color = _Palette.white,
  double height = 1.45,
  double letterSpacing = -0.2,
  bool shadow = true,
}) {
  return TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: const ['Segoe UI', 'Roboto', 'sans-serif'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    shadows: shadow ? _textShadow : null,
  );
}

TextStyle _mono({
  required double size,
  FontWeight weight = FontWeight.w500,
  Color color = _Palette.inkMuted,
  double height = 1.35,
  double letterSpacing = 0.6,
  bool shadow = true,
}) {
  return TextStyle(
    fontFamily: 'IBM Plex Mono',
    fontFamilyFallback: const ['Cascadia Code', 'Consolas', 'monospace'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    shadows: shadow ? _textShadow : null,
  );
}

class FoliobloxPortfolioScreen extends StatefulWidget {
  const FoliobloxPortfolioScreen({super.key});

  @override
  State<FoliobloxPortfolioScreen> createState() =>
      _FoliobloxPortfolioScreenState();
}

class _FoliobloxPortfolioScreenState extends State<FoliobloxPortfolioScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _emailController = TextEditingController();

  bool _scrolled = false;
  String _activeNav = 'home';
  String _skillFilter = 'all';
  int _courseTab = 0;
  int _activeShowcase =
      1; // Center card active by default (matching screenshot)

  final Map<String, GlobalKey> _keys = {
    'home': GlobalKey(),
    'about': GlobalKey(),
    'projects': GlobalKey(),
    'labs': GlobalKey(),
    'skills': GlobalKey(),
    'education': GlobalKey(),
    'showcase': GlobalKey(),
    'contact': GlobalKey(),
  };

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
    final isScrolled = _scrollController.offset > 36;

    String active = _activeNav;
    for (final entry in _keys.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final ro = ctx.findRenderObject();
      if (ro is RenderBox &&
          ro.hasSize &&
          ro.localToGlobal(Offset.zero).dy <= 180) {
        active = entry.key;
      }
    }

    if (isScrolled != _scrolled || active != _activeNav) {
      setState(() {
        _scrolled = isScrolled;
        _activeNav = active;
      });
    }
  }

  void _scrollTo(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeInOutCubic,
      alignment: id == 'home' ? 0.0 : 0.06,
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
          backgroundColor: _Palette.bg,
          content: Text(
            'Copied $label: $value',
            style: _mono(size: 12, color: _Palette.white),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _Palette.orange, width: 0.8),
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
          backgroundColor: _Palette.bg,
          content: Text(
            'Saved contact note: $entered (placeholder email: ${ProfileData.links.first.value})',
            style: _mono(size: 11.8, color: _Palette.white),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: _Palette.orange, width: 0.8),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width >= 1120 ? 24.0 : (width >= 700 ? 18.0 : 12.0);

    return Scaffold(
      backgroundColor: _Palette.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live 96-frame smooth scroll animation directly behind all content.
          ScrollFrameBackground(scrollController: _scrollController),
          SingleChildScrollView(
            controller: _scrollController,
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHero(context, hPad),
                _buildStackBand(hPad),
                const SizedBox(height: 64),
                _buildAboutAndProjects(context, hPad),
                const SizedBox(height: 80),
                _buildLabsSection(hPad),
                const SizedBox(height: 80),
                _buildSkillsSection(hPad),
                const SizedBox(height: 80),
                _buildEducationAndLanguages(context, hPad),
                const SizedBox(height: 88),
                _buildHardwareShowcaseSection(hPad),
                const SizedBox(height: 76),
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
        color: Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: _scrolled ? _Palette.border : Colors.transparent,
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
                      onTap: () => _scrollTo('home'),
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
                      final active = _activeNav == link.$1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: InkWell(
                          onTap: () => _scrollTo(link.$1),
                          borderRadius: BorderRadius.circular(6),
                          child: Text(
                            link.$2,
                            style: _sans(
                              size: 13.5,
                              weight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: active
                                  ? _Palette.white
                                  : _Palette.inkMuted,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(width: 14),
                  _PillCtaButton(
                    label: 'Get in touch',
                    whiteBackground: true,
                    onTap: () => _scrollTo('contact'),
                  ),
                ] else
                  PopupMenuButton<String>(
                    tooltip: 'Navigate',
                    color: _Palette.bg,
                    icon: const Icon(Icons.menu_rounded, color: _Palette.white),
                    onSelected: _scrollTo,
                    itemBuilder: (_) => [
                      ...navLinks.map(
                        (l) => PopupMenuItem(
                          value: l.$1,
                          child: Text(
                            l.$2,
                            style: _sans(
                              size: 14,
                              weight: _activeNav == l.$1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: _activeNav == l.$1
                                  ? _Palette.orange
                                  : _Palette.white,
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
                            color: _Palette.orange,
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

  Widget _buildHero(BuildContext context, double hPad) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 900;
    const pillars = [
      ('#01', 'RF, DSP & Telecom'),
      ('#02', 'Embedded & IoT'),
      ('#03', 'Systems & C'),
      ('#04', 'Linux & Software'),
    ];

    return Container(
      key: _keys['home'],
      color: Colors.transparent,
      padding: EdgeInsets.fromLTRB(hPad, isWide ? 148 : 112, hPad, 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(flex: 7, child: _buildHeroLeft(size.width)),
                    const SizedBox(width: 40),
                    Expanded(flex: 4, child: _buildHeroRight()),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroLeft(size.width),
                    const SizedBox(height: 28),
                    _buildHeroRight(),
                  ],
                ),
              SizedBox(height: isWide ? 72 : 44),
              const Divider(color: _Palette.border, height: 1),
              const SizedBox(height: 28),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 780
                      ? 4
                      : (constraints.maxWidth >= 420 ? 2 : 1);
                  const gap = 22.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: 18,
                    children: pillars.map((p) {
                      return SizedBox(
                        width: w,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.$1,
                              style: _mono(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: _Palette.orange,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              p.$2,
                              style: _sans(size: 15, weight: FontWeight.w600),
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

  Widget _buildHeroLeft(double width) {
    final headlineSize = width >= 1100 ? 74.0 : (width >= 680 ? 58.0 : 42.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Hey, I'm a",
          style: _sans(
            size: width >= 680 ? 21 : 17,
            weight: FontWeight.w500,
            color: _Palette.inkSoft,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Telecom &\nNetwork Eng.',
          style: _sans(
            size: headlineSize,
            weight: FontWeight.w800,
            height: 0.98,
            letterSpacing: -2.2,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${ProfileData.shortLocation} · ${ProfileData.timezone}',
          style: _mono(size: 11.8, color: _Palette.inkMuted),
        ),
      ],
    );
  }

  Widget _buildHeroRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Great systems should\nfeel effortless.',
          style: _sans(
            size: 23,
            weight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'From RF fundamentals to C systems, ESP32 IoT, Linux infrastructure, '
          'Flutter & FastAPI.',
          style: _sans(size: 14, color: _Palette.inkMuted, height: 1.55),
        ),
      ],
    );
  }

  Widget _buildStackBand(double hPad) {
    const items = [
      (Icons.memory_rounded, 'ESP32 / IoT'),
      (Icons.terminal_rounded, 'C / GCC'),
      (Icons.dns_outlined, 'Linux / systemd'),
      (Icons.show_chart_rounded, 'MATLAB / DSP'),
      (Icons.devices_rounded, 'Flutter / Dart'),
      (Icons.bolt_rounded, 'FastAPI'),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: _Palette.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _Palette.border),
            ),
            child: Wrap(
              spacing: 20,
              runSpacing: 14,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Core Stack I\nBuild With Daily',
                  style: _sans(
                    size: 12.5,
                    weight: FontWeight.w500,
                    color: _Palette.inkMuted,
                    height: 1.35,
                  ),
                ),
                ...items.map(
                  (item) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.$1, size: 19, color: _Palette.white),
                      const SizedBox(width: 8),
                      Text(
                        item.$2,
                        style: _sans(
                          size: 14.5,
                          weight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAboutAndProjects(BuildContext context, double hPad) {
    final isWide = MediaQuery.sizeOf(context).width >= 880;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: _keys['about'],
                padding: EdgeInsets.all(isWide ? 36 : 24),
                decoration: BoxDecoration(
                  color: _Palette.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _Palette.border),
                ),
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: _buildStatementLeft()),
                          const SizedBox(width: 44),
                          Expanded(flex: 6, child: _buildStatementRight()),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatementLeft(),
                          const SizedBox(height: 24),
                          _buildStatementRight(),
                        ],
                      ),
              ),
              const SizedBox(height: 28),
              Container(
                key: _keys['projects'],
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 900
                        ? 3
                        : (constraints.maxWidth >= 580 ? 2 : 1);
                    const gap = 18.0;
                    final cardW =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: ProfileData.projects
                          .map(
                            (p) => SizedBox(
                              width: cardW,
                              child: _EditorialProjectCard(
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

  Widget _buildStatementLeft() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Behind the Builds',
          style: _sans(
            size: 13.5,
            weight: FontWeight.w600,
            color: _Palette.orange,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Shaping Systems\nThat Solve Real\nProblems',
          style: _sans(
            size: 36,
            weight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildStatementRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ProfileData.summary,
          style: _sans(
            size: 16,
            weight: FontWeight.w500,
            color: _Palette.inkSoft,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 16,
          runSpacing: 14,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Open to local internships &\nremote junior engineering roles',
              style: _sans(size: 12.5, color: _Palette.inkMuted, height: 1.4),
            ),
            _PillCtaButton(
              label: 'Get in touch',
              whiteBackground: false,
              onTap: () => _scrollTo('contact'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLabsSection(double hPad) {
    return Padding(
      key: _keys['labs'],
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                eyebrow: 'Independent Work & Labs',
                title: 'Experiments, Security & Tooling',
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 900
                      ? 3
                      : (constraints.maxWidth >= 580 ? 2 : 1);
                  const gap = 18.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: ProfileData.labs.map((lab) {
                      return SizedBox(
                        width: w,
                        child: _SurfaceCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      lab.category,
                                      style: _mono(
                                        size: 10.5,
                                        weight: FontWeight.w700,
                                        color: _Palette.orange,
                                      ),
                                    ),
                                  ),
                                  Text(lab.period, style: _mono(size: 10.5)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                lab.title,
                                style: _sans(
                                  size: 19,
                                  weight: FontWeight.w700,
                                  height: 1.25,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                lab.summary,
                                style: _sans(
                                  size: 13.8,
                                  color: _Palette.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 7,
                                runSpacing: 7,
                                children: lab.tags
                                    .map((t) => _DarkTag(label: t))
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
      ),
    );
  }

  Widget _buildSkillsSection(double hPad) {
    final categories = _skillFilter == 'all'
        ? ProfileData.skillCategories
        : ProfileData.skillCategories
              .where((c) => c.id == _skillFilter)
              .toList();

    return Padding(
      key: _keys['skills'],
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                eyebrow: 'Technical Toolkit',
                title: 'Languages, Hardware & Infrastructure',
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filterChip('all', 'All'),
                  ...ProfileData.skillCategories.map(
                    (c) => _filterChip(c.id, c.label),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: LayoutBuilder(
                  key: ValueKey(_skillFilter),
                  builder: (context, constraints) {
                    final cols = categories.length == 1
                        ? 1
                        : (constraints.maxWidth >= 820 ? 2 : 1);
                    const gap = 16.0;
                    final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: categories.map((cat) {
                        return SizedBox(
                          width: w,
                          child: _SurfaceCard(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      cat.icon,
                                      size: 18,
                                      color: _Palette.orange,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        cat.label,
                                        style: _sans(
                                          size: 16.5,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: cat.items
                                      .map((item) => _DarkTag(label: item))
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String id, String label) {
    final active = _skillFilter == id;
    return InkWell(
      onTap: () => setState(() => _skillFilter = id),
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: active ? _Palette.orange : _Palette.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? _Palette.orange : _Palette.border),
        ),
        child: Text(
          label,
          style: _sans(
            size: 12.5,
            weight: FontWeight.w600,
            color: active ? _Palette.white : _Palette.inkSoft,
          ),
        ),
      ),
    );
  }

  Widget _buildEducationAndLanguages(BuildContext context, double hPad) {
    final isWide = MediaQuery.sizeOf(context).width >= 820;
    final courses = _courseTab == 0
        ? ProfileData.currentCoursework
        : ProfileData.completedCoursework;

    return Padding(
      key: _keys['education'],
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(
                eyebrow: 'Academic Foundation',
                title: 'Education & Languages',
              ),
              const SizedBox(height: 22),
              _SurfaceCard(
                padding: EdgeInsets.all(isWide ? 32 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: _buildEduLeft()),
                          const SizedBox(width: 36),
                          Expanded(flex: 5, child: _buildEduRight()),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildEduLeft(),
                          const SizedBox(height: 18),
                          _buildEduRight(),
                        ],
                      ),
                    const SizedBox(height: 24),
                    const Divider(color: _Palette.border, height: 1),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _courseTabChip(0, 'Current Coursework (Y4 S1)'),
                        _courseTabChip(1, 'Completed Core Coursework (Y3)'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Wrap(
                        key: ValueKey(_courseTab),
                        spacing: 8,
                        runSpacing: 8,
                        children: courses
                            .map((c) => _DarkTag(label: c))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 780 ? 3 : 1;
                  const gap = 16.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: ProfileData.languages.map((lang) {
                      return SizedBox(
                        width: w,
                        child: _SurfaceCard(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.level.toUpperCase(),
                                style: _mono(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: _Palette.orange,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                lang.name,
                                style: _sans(size: 22, weight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                lang.detail,
                                style: _sans(
                                  size: 13,
                                  color: _Palette.inkMuted,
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

  Widget _buildEduLeft() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${ProfileData.currentYear} · ${ProfileData.universityLocation}',
          style: _mono(
            size: 11.2,
            color: _Palette.orange,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ProfileData.university,
          style: _sans(
            size: 24,
            weight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          ProfileData.degree,
          style: _sans(size: 14.5, color: _Palette.inkSoft),
        ),
      ],
    );
  }

  Widget _buildEduRight() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Academic Goal', style: _mono(size: 11, color: _Palette.inkMuted)),
        const SizedBox(height: 6),
        Text(
          ProfileData.gpaGoal,
          style: _sans(size: 14.2, color: _Palette.inkSoft),
        ),
        const SizedBox(height: 14),
        Text(
          'Language Program',
          style: _mono(size: 11, color: _Palette.inkMuted),
        ),
        const SizedBox(height: 6),
        Text(
          ProfileData.languageProgram,
          style: _sans(size: 14.2, color: _Palette.inkSoft),
        ),
      ],
    );
  }

  Widget _courseTabChip(int index, String label) {
    final active = _courseTab == index;
    return InkWell(
      onTap: () => setState(() => _courseTab = index),
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _Palette.orange : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? _Palette.orange : _Palette.borderStrong,
          ),
        ),
        child: Text(
          label,
          style: _sans(
            size: 12.2,
            weight: FontWeight.w600,
            color: active ? _Palette.white : _Palette.inkSoft,
          ),
        ),
      ),
    );
  }

  /// New section matching the uploaded dark-studio reference screenshot:
  /// 3 centered feature cards (orange line icons) + 3 dark hardware renders + carousel dots.
  Widget _buildHardwareShowcaseSection(double hPad) {
    const features = [
      (
        Icons.view_in_ar_outlined,
        'Embedded Hardware',
        'ESP32-C6, ESPHome & Mosquitto MQTT for deterministic zero-cloud appliance control.',
        'assets/showcase/showcase_embedded.jpg',
        'ESP32-C6 IR Node',
      ),
      (
        Icons.tune_rounded,
        'RF & Signal Labs',
        'Analog/digital communications, MATLAB ADC quantization & low-level DSP modeling.',
        'assets/showcase/showcase_rf_dsp.jpg',
        'RF & DSP Module',
      ),
      (
        Icons.dns_outlined,
        'Linux & Systems',
        'C with ASan/UBSan in WSL Ubuntu and persistent FastAPI systemd deployments.',
        'assets/showcase/showcase_systems.jpg',
        'Linux Lab Host',
      ),
    ];

    return Padding(
      key: _keys['showcase'],
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hardware, signals, and software — built end-to-end.',
                textAlign: TextAlign.center,
                style: _sans(
                  size: 14,
                  weight: FontWeight.w500,
                  color: _Palette.inkMuted,
                ),
              ),
              const SizedBox(height: 28),
              // Row 1: 3 centered dark-charcoal cards with orange line icons
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 820 ? 3 : 1;
                  const gap = 18.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: List.generate(features.length, (i) {
                      final f = features[i];
                      final selected = _activeShowcase == i;
                      return SizedBox(
                        width: w,
                        child: InkWell(
                          onTap: () => setState(() => _activeShowcase = i),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 26,
                              vertical: 34,
                            ),
                            decoration: BoxDecoration(
                              color: _Palette.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? _Palette.orange.withValues(alpha: 0.55)
                                    : _Palette.border,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(f.$1, size: 34, color: _Palette.orange),
                                const SizedBox(height: 18),
                                Text(
                                  f.$2,
                                  textAlign: TextAlign.center,
                                  style: _sans(
                                    size: 20,
                                    weight: FontWeight.w700,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  f.$3,
                                  textAlign: TextAlign.center,
                                  style: _sans(
                                    size: 13,
                                    color: _Palette.inkMuted,
                                    height: 1.55,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              const SizedBox(height: 22),
              // Row 2: 3 tall dark-studio monochrome hardware renders
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 760 ? 3 : 1;
                  const gap = 18.0;
                  final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: List.generate(features.length, (i) {
                      final f = features[i];
                      final selected = _activeShowcase == i;
                      return SizedBox(
                        width: w,
                        child: GestureDetector(
                          onTap: () => setState(() => _activeShowcase = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            height: cols == 3 ? 340 : 300,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: _Palette.bg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? _Palette.orange.withValues(alpha: 0.6)
                                    : const Color(0xFF1A1A1A),
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                AnimatedScale(
                                  scale: selected ? 1.04 : 1.0,
                                  duration: const Duration(milliseconds: 360),
                                  curve: Curves.easeOutCubic,
                                  child: Image.asset(
                                    f.$4,
                                    fit: BoxFit.cover,
                                    alignment: Alignment.center,
                                  ),
                                ),
                                Positioned(
                                  left: 14,
                                  right: 14,
                                  bottom: 12,
                                  child: Text(
                                    f.$5,
                                    style: _mono(
                                      size: 10.6,
                                      color: selected
                                          ? _Palette.orange
                                          : _Palette.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              const SizedBox(height: 22),
              // Interactive 3-dot pagination indicator matching the screenshot
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final active = _activeShowcase == i;
                  return InkWell(
                    onTap: () => setState(() => _activeShowcase = i),
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: active ? 10 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? _Palette.orange
                              : const Color(0xFF4A4A4A),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Multi-column dark footer band matching the bottom of the uploaded screenshot.
  Widget _buildFooter(double hPad) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: _keys['contact'],
          color: _Palette.footerBg,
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
                            .map(
                              (l) => (l.label, () => _copy(l.label, l.value)),
                            )
                            .toList(),
                      );
                      final col2 = _footerLinkColumn('Explore', [
                        ('Home', () => _scrollTo('home')),
                        ('About', () => _scrollTo('about')),
                        ('Projects', () => _scrollTo('projects')),
                        ('Labs', () => _scrollTo('labs')),
                      ]);
                      final col3 = _footerLinkColumn('Background', [
                        ('Skills', () => _scrollTo('skills')),
                        ('Education', () => _scrollTo('education')),
                        ('Showcase', () => _scrollTo('showcase')),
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
                  // Bottom-left mini indicator dots (1 orange + 4 subtle gray)
                  Row(
                    children: List.generate(5, (i) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 0
                              ? _Palette.orange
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
        // Bottom copyright bar directly on scroll background
        Container(
          color: Colors.transparent,
          padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 20),
          child: Text(
            '© 2027 ${ProfileData.name}  ·  ${ProfileData.shortLocation} (${ProfileData.timezone})',
            textAlign: TextAlign.center,
            style: _sans(size: 11.8, color: _Palette.inkMuted),
          ),
        ),
      ],
    );
  }

  Widget _footerLinkColumn(String heading, List<(String, VoidCallback)> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: _sans(
            size: 14,
            weight: FontWeight.w700,
            color: _Palette.white,
          ),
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
                style: _sans(size: 12.8, color: _Palette.inkMuted),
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
            color: _Palette.inkSoft,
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
                  style: _sans(size: 13, color: _Palette.white),
                  onSubmitted: (_) => _submitQuickContact(),
                  decoration: InputDecoration(
                    hintText: 'Your email or note',
                    hintStyle: _sans(size: 12.8, color: _Palette.inkMuted),
                    filled: true,
                    fillColor: _Palette.inputBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _Palette.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: _Palette.orange),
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
                  backgroundColor: _Palette.orange,
                  foregroundColor: _Palette.white,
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
                    color: _Palette.white,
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
            color: _Palette.orange,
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
      barrierColor: Colors.black.withValues(alpha: 0.8),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, _, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 680),
          child: Material(
            color: _Palette.bg,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _Palette.borderStrong),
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
                                  color: _Palette.orange,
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
                            color: _Palette.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      project.architectureNotes,
                      style: _sans(
                        size: 14.8,
                        color: _Palette.inkSoft,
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
                              color: _Palette.orange,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                h,
                                style: _sans(size: 14, color: _Palette.white),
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
                          .map((t) => _DarkTag(label: t))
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
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
        );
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

class _PillCtaButton extends StatelessWidget {
  const _PillCtaButton({
    required this.label,
    required this.whiteBackground,
    required this.onTap,
  });

  final String label;
  final bool whiteBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = whiteBackground ? _Palette.white : _Palette.orange;
    final fg = whiteBackground ? const Color(0xFF141312) : _Palette.white;
    final circleBg = whiteBackground ? _Palette.orange : _Palette.white;
    final circleFg = whiteBackground ? _Palette.white : _Palette.orange;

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
                style: _sans(
                  size: 13,
                  weight: FontWeight.w700,
                  color: fg,
                  shadow: false,
                ),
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

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _Palette.border),
      ),
      child: child,
    );
  }
}

class _EditorialProjectCard extends StatefulWidget {
  const _EditorialProjectCard({required this.project, required this.onTap});

  final EngineeringProject project;
  final VoidCallback onTap;

  @override
  State<_EditorialProjectCard> createState() => _EditorialProjectCardState();
}

class _EditorialProjectCardState extends State<_EditorialProjectCard> {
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
          color: _hovered ? _Palette.cardHover : _Palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _hovered
                ? _Palette.orange.withValues(alpha: 0.7)
                : _Palette.border,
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
                              shadow: false,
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
                              shadow: false,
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
                              color: _Palette.orange,
                              shadow: false,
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
                    style: _sans(size: 13.4, color: _Palette.inkMuted),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        'View details',
                        style: _sans(
                          size: 12.6,
                          weight: FontWeight.w700,
                          color: _Palette.orange,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: _Palette.orange,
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

class _DarkTag extends StatelessWidget {
  const _DarkTag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _Palette.border),
      ),
      child: Text(
        label,
        style: _sans(
          size: 12,
          weight: FontWeight.w500,
          color: _Palette.inkSoft,
        ),
      ),
    );
  }
}
