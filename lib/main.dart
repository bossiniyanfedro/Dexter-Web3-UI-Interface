import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:fluuter_front_ui/widgets/trading_view.dart';
import 'package:fluuter_front_ui/data/symbols.dart';
import 'package:fluuter_front_ui/widgets/price_list.dart';

void main() { runApp(const Web3LandingApp()); }

class Web3LandingApp extends StatelessWidget {
  const Web3LandingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dexter Web3',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        textTheme: GoogleFonts.interTextTheme(),
        useMaterial3: true,
      ),
      builder: (context, child) => ResponsiveBreakpoints.builder(
        child: child!,
        breakpoints: const [
          Breakpoint(start: 0, end: 450, name: MOBILE),
          Breakpoint(start: 451, end: 800, name: TABLET), 
          Breakpoint(start: 801, end: 1200, name: DESKTOP),
          Breakpoint(start: 1201, end: double.infinity, name: '4K'),
        ],
      ),
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    _initSectionKeys();
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF0B0B14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: _NeonGradientText(
          'DEXTER',
          gradient: const LinearGradient(colors: [
            Color(0xFF7C3AED), // violet
            Color(0xFF06B6D4), // cyan
          ]),
        ),
        actions: isMobile
            ? null
            : [
                _NavButton('Features', onTap: () => _scrollTo(context, _Section.features)),
                _NavButton('Protocol', onTap: () => _scrollTo(context, _Section.protocol)),
                _NavButton('Ecosystem', onTap: () => _scrollTo(context, _Section.ecosystem)),
                _NavButton('Pricing', onTap: () => _scrollTo(context, _Section.pricing)),
                _NavButton('Roadmap', onTap: () => _scrollTo(context, _Section.roadmap)),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: _PrimaryButton(label: 'Launch App', onPressed: () => _showLaunchDialog(context)),
                ),
              ],
      ),
      drawer: isMobile
          ? Drawer(
              backgroundColor: const Color(0xEE0B0B14),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    _NavTile('Features', onTap: () => _scrollTo(context, _Section.features, closeDrawer: true)),
                    _NavTile('Protocol', onTap: () => _scrollTo(context, _Section.protocol, closeDrawer: true)),
                    _NavTile('Ecosystem', onTap: () => _scrollTo(context, _Section.ecosystem, closeDrawer: true)),
                    _NavTile('Pricing', onTap: () => _scrollTo(context, _Section.pricing, closeDrawer: true)),
                    _NavTile('Roadmap', onTap: () => _scrollTo(context, _Section.roadmap, closeDrawer: true)),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _PrimaryButton(label: 'Launch App', onPressed: () => _showLaunchDialog(context)),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: Stack(
        children: [
          const _AnimatedBackground(),
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: const [
                _HeroSection(),
                _Anchor(child: _FeaturesSection(), section: _Section.features),
                _Anchor(child: _ProtocolSection(), section: _Section.protocol),
                _Anchor(child: _EcosystemSection(), section: _Section.ecosystem),
                _Anchor(child: PricesSection(), section: _Section.showcase),
                _Anchor(child: _PricingSection(), section: _Section.pricing),
                _Anchor(child: _FAQSection(), section: _Section.roadmap),
                _CTASection(),
                _FooterSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBackground extends StatelessWidget {
  const _AnimatedBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient glow blobs
        Positioned(
          top: -120,
          left: -60,
          child: _GlowBlob(
            size: 320,
            colors: const [Color(0xFF7C3AED), Color(0xFF06B6D4)],
            blurSigma: 160,
          ),
        ),
        Positioned(
          bottom: -140,
          right: -80,
          child: _GlowBlob(
            size: 380,
            colors: const [Color(0xFF06B6D4), Color(0xFF10B981)],
            blurSigma: 180,
          ),
        ),
        // Subtle grid overlay
        Positioned.fill(
          child: IgnorePointer(
            ignoring: true,
            child: CustomPaint(painter: _GridPainter())
                .animate()
                .fadeIn(duration: 900.ms),
          ),
        ),
      ],
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({
    required this.size,
    required this.colors,
    this.blurSigma = 120,
  });

  final double size;
  final List<Color> colors;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: colors),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1.05, 1.05), duration: 6.seconds)
        .blurXY(begin: 0, end: blurSigma, duration: 2.2.seconds);
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1;
    const double gap = 40;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    return Container(
      padding: EdgeInsets.only(
        top: isMobile ? 120 : 160,
        left: 24,
        right: 24,
        bottom: 80,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 18),

              // Title
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFFFFF), Color(0xFFB5E7F0)],
                ).createShader(bounds),
                child: Text(
                  'Build, Ship and Scale on-chain UIs',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.orbitron(
                    fontSize: isMobile ? 36 : 56,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(.98, .98)),

              const SizedBox(height: 14),

              Text(
                'Beautiful, performant, and responsive Flutter web templates for crypto, dApps, and protocols.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: isMobile ? 14 : 18,
                ),
              ).animate().fadeIn(duration: 900.ms, delay: 200.ms),

              const SizedBox(height: 28),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  _PrimaryButton(label: 'Get Started', onPressed: () => _showGetStarted(context)),
                  _SecondaryButton(label: 'View Docs', onPressed: () => _showDocs(context)),
                ],
              ).animate().fadeIn(duration: 900.ms, delay: 250.ms),

              const SizedBox(height: 42),

              // Glass preview card with live chart
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isMobile ? 720 : 980),
                child: _GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: const _LiveChartHeroCard(),
                  ),
                ),
              ).animate().fadeIn(duration: 1000.ms, delay: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isMobile ? 48 : 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Text(
                'Why Dexter',
                style: GoogleFonts.orbitron(color: Colors.white, fontSize: isMobile ? 22 : 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 900;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    alignment: WrapAlignment.center,
                    children: [
                      _FeatureTile(
                        icon: Icons.flash_on,
                        title: 'Blazing Fast',
                        subtitle: 'Optimized for Flutter web with snappy performance.',
                      ),
                      _FeatureTile(
                        icon: Icons.security,
                        title: 'Secure by Default',
                        subtitle: 'Modern best practices and hardened UI elements.',
                      ),
                      _FeatureTile(
                        icon: Icons.grid_view_rounded,
                        title: 'Composable',
                        subtitle: 'Modular components for dApps and dashboards.',
                      ),
                      if (isWide)
                        _FeatureTile(
                          icon: Icons.wallpaper_rounded,
                          title: 'Web3 Aesthetic',
                          subtitle: 'Glass, neon, gradients — clean and futuristic.',
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveChartHeroCard extends StatefulWidget {
  const _LiveChartHeroCard();
  @override
  State<_LiveChartHeroCard> createState() => _LiveChartHeroCardState();
}

class _LiveChartHeroCardState extends State<_LiveChartHeroCard> {
  String selectedSymbol = kDefaultSymbols.first;
  String selectedInterval = '60';
  final TextEditingController _symbolController = TextEditingController();
  bool _mountChart = false;

  @override
  void initState() {
    super.initState();
    // Defer heavy iframe mount slightly to improve initial TTI
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _mountChart = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          // Live TradingView Chart (deferred mount)
          Positioned.fill(
            child: _mountChart
                ? RepaintBoundary(child: TradingViewChart(symbol: selectedSymbol, interval: selectedInterval))
                : const SizedBox.shrink(),
          ),
          // Floating highlight dot
          Align(
            alignment: Alignment.topRight,
            child: Container(
              margin: const EdgeInsets.all(16),
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0xAA06B6D4), blurRadius: 18, spreadRadius: 4)],
                color: Color(0xFF06B6D4),
              ),
            ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: 12, duration: 2.seconds),
          ),
          // Hapus chips custom: gunakan symbol picker bawaan TradingView di toolbar
        ],
      ),
    );
  }
}

class _ShowcaseSection extends StatelessWidget {
  const _ShowcaseSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 72),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: const [
              _ShowcaseRow(),
              SizedBox(height: 24),
              _LiveChartSection(),
              SizedBox(height: 24),
              _ShowcaseRow(reversed: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _CTASection extends StatelessWidget {
  const _CTASection();

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Ready to build beautiful on‑chain experiences?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.orbitron(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: isMobile ? 20 : 26,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _PrimaryButton(label: 'Launch App'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('© 2025 Dexter Labs', style: TextStyle(color: Colors.white60)),
              Text('Built with Flutter', style: TextStyle(color: Colors.white38)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShowcaseRow extends StatelessWidget {
  const _ShowcaseRow({this.reversed = false});

  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      Expanded(
        child: _GlassCard(
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CustomPaint(painter: _TerminalLikePainter()),
            ),
          ),
        ).animate().fadeIn(duration: 700.ms).slide(begin: Offset(reversed ? .1 : -.1, 0)),
      ),
      const SizedBox(width: 18),
      Expanded(
        child: _GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _NeonGradientText('Protocol‑first UI'),
                SizedBox(height: 8),
                Text(
                  'Composable primitives, responsive layout, and delightful animations to impress any review team.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 700.ms).slide(begin: Offset(reversed ? -.1 : .1, 0)),
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: reversed ? children.reversed.toList() : children,
    );
  }
}
// ===== Additional Sections & Utilities =====

enum _Section { features, protocol, ecosystem, showcase, pricing, roadmap }

final ScrollController _scrollController = ScrollController();
final Map<_Section, GlobalKey> _sectionKeys = {};

void _initSectionKeys() {
  for (final s in _Section.values) {
    _sectionKeys.putIfAbsent(s, () => GlobalKey());
  }
}

void _scrollTo(BuildContext context, _Section section, {bool closeDrawer = false}) {
  final key = _sectionKeys[section];
  if (key?.currentContext != null) {
    Scrollable.ensureVisible(
      key!.currentContext!,
      duration: 500.ms,
      curve: Curves.easeInOut,
      alignment: 0.1,
    );
  }
  if (closeDrawer) Navigator.of(context).maybePop();
}

class _Anchor extends StatelessWidget {
  const _Anchor({required this.child, required this.section});
  final Widget child;
  final _Section section;
  @override
  Widget build(BuildContext context) {
    return Container(key: _sectionKeys[section], child: child);
  }
}

class _ProtocolSection extends StatelessWidget {
  const _ProtocolSection();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _NeonGradientText('Protocol'),
                  SizedBox(height: 12),
                  Text('Modular, upgradeable, and secure primitives ready for your dApp.', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EcosystemSection extends StatelessWidget {
  const _EcosystemSection();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: const [
              _GlassCard(child: Padding(padding: EdgeInsets.all(18), child: Text('Dexter Wallet Kit', style: TextStyle(color: Colors.white70)))),
              _GlassCard(child: Padding(padding: EdgeInsets.all(18), child: Text('Dexter Analytics', style: TextStyle(color: Colors.white70)))),
              _GlassCard(child: Padding(padding: EdgeInsets.all(18), child: Text('Dexter Governance', style: TextStyle(color: Colors.white70)))),
            ],
          ),
        ),
      ),
    );
  }
}

class _PricingSection extends StatelessWidget {
  const _PricingSection();
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: isMobile ? 48 : 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: const [
              _PricingCard(title: 'Starter', price: 'Free', features: ['Open source', 'MIT License', 'Community'] ),
              _PricingCard(title: 'Pro', price: '24/month', features: ['Templates+', 'Priority support', 'Components'] ),
              _PricingCard(title: 'Enterprise', price: 'Contact', features: ['Design tokens', 'Custom components', 'Support SLA'] ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({required this.title, required this.price, required this.features});
  final String title;
  final String price;
  final List<String> features;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: _GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 8),
              Text(price, style: GoogleFonts.orbitron(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22)),
              const SizedBox(height: 12),
              for (final f in features) ...[
                Row(children: [const Icon(Icons.check, size: 16, color: Color(0xFF10B981)), const SizedBox(width: 8), Expanded(child: Text(f, style: const TextStyle(color: Colors.white70)))]),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FAQSection extends StatelessWidget {
  const _FAQSection();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: _GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _NeonGradientText('FAQ'),
                  SizedBox(height: 12),
                  _FAQItem(q: 'How do I view cryptocurrency prices?', a: 'Navigate to the Pricing section to see real-time cryptocurrency prices from CoinGecko. You can view top coins by market cap and load more results as needed.'),
                  _FAQItem(q: 'What data sources are used?', a: 'We use CoinGecko API for cryptocurrency price data and TradingView for live trading charts. All data is updated in real-time to provide accurate market information.'),
                  _FAQItem(q: 'Can I customize the trading view?', a: 'The TradingView charts support various customization options including different time intervals and trading pairs. Use the chart controls to adjust your view.'),
                  _FAQItem(q: 'Is this application free to use?', a: 'Yes, this is a free web application. You can access all features including price tracking and trading charts without any subscription or payment required.'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FAQItem extends StatelessWidget {
  const _FAQItem({required this.q, required this.a});
  final String q;
  final String a;
  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      collapsedIconColor: Colors.white54,
      iconColor: Colors.white70,
      title: Text(q, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(a, style: const TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }
}

class _LiveChartSection extends StatelessWidget {
  const _LiveChartSection();
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1200),
      child: AspectRatio(
        aspectRatio: 16/9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x22FFFFFF)),
              color: const Color(0x0AFFFFFF),
            ),
            child: kIsWeb
                ? const HtmlElementView(viewType: 'tradingview-embed')
                : const Center(child: Text('Live chart available on web', style: TextStyle(color: Colors.white60))),
          ),
        ),
      ),
    );
  }
}

void _showGetStarted(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF0E1525),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _NeonGradientText('Get Started with Dexter'),
            SizedBox(height: 12),
            Text('1) flutter pub get\n2) flutter run -d chrome\n3) Edit lib/main.dart to customize', style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ),
  );
}

void _showDocs(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF0E1525),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _NeonGradientText('Dexter Docs'),
              SizedBox(height: 12),
              Text('- Components: GlassCard, FeatureTile, Sections\n- Theming: Orbitron/Inter, neon gradients\n- Responsive: responsive_framework\n- Animations: flutter_animate', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ),
  );
}

void _showLaunchDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF0E1525),
      content: const Text('Dexter App Launcher coming soon…', style: TextStyle(color: Colors.white70)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ),
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: _GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF06B6D4)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x22FFFFFF)),
        gradient: const LinearGradient(
          colors: [Color(0x14FFFFFF), Color(0x0AFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x80000000), blurRadius: 20, spreadRadius: -8, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      ),
    );
    return MouseRegion(cursor: SystemMouseCursors.click, child: content.animate().scale(begin: const Offset(0.995, 0.995), end: const Offset(1, 1), duration: 180.ms));
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_rounded, size: 18),
        ],
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        foregroundColor: Colors.white,
        side: const BorderSide(color: Color(0x33FFFFFF)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.description_outlined, size: 18),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton(this.label, {this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(label, style: const TextStyle(color: Colors.white70)),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile(this.label, {this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white70)),
      onTap: onTap,
    );
  }
}

class _NeonGradientText extends StatelessWidget {
  const _NeonGradientText(this.text, {this.gradient});
  final String text;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final grad = gradient ?? const LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF7C3AED)]);
    return ShaderMask(
      shaderCallback: (bounds) => grad.createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
      child: Text(
        text,
        style: GoogleFonts.orbitron(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          fontSize: 18,
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final axis = Paint()..color = const Color(0x22FFFFFF);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), axis);

    final path = Path();
    final stroke = Paint()
      ..color = const Color(0xFF06B6D4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;

    for (int i = 0; i <= 20; i++) {
      final x = i / 20 * size.width;
      final y = size.height * (0.6 + 0.25 * (0.5 - (i % 5) / 10));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TerminalLikePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF0E1525);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)), bg);

    final headerPaint = Paint()..color = const Color(0x11FFFFFF);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, 36), headerPaint);

    final dot = Paint()..color = const Color(0x33FFFFFF);
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(16 + i * 16, 18), 4, dot);
    }

    final linePaint = Paint()..color = const Color(0x22FFFFFF);
    for (int i = 0; i < 10; i++) {
      final y = 52 + i * 18.0;
      canvas.drawLine(Offset(16, y), Offset(size.width - 16, y), linePaint);
    }

    final accent = Paint()..color = const Color(0xFF7C3AED);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(16, size.height - 60, size.width - 32, 32), const Radius.circular(8)),
      accent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


