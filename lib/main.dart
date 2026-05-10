import 'dart:math' as math;

import 'package:flutter/material.dart';

const _tau = math.pi * 2;
const _momPhoto = 'assets/images/mom.jpeg';
const _floralBackground = 'assets/images/floral_background.png';
const _generatedMomSunroom = 'assets/images/generated_mom_sunroom.png';
const _generatedMomGarden = 'assets/images/generated_mom_garden.png';
const _generatedMomBouquet = 'assets/images/generated_mom_bouquet.png';

const _ink = Color(0xFF352428);
const _rose = Color(0xFFB84567);
const _leaf = Color(0xFF637B58);
const _lavender = Color(0xFF8B6CAD);
const _sun = Color(0xFFF2B94F);
const _paper = Color(0xFFFFF8F1);
const _surface = Color(0xFFFFFBF6);

Color _fade(Color color, double opacity) {
  return color.withAlpha((opacity.clamp(0, 1) * 255).round());
}

void main() {
  runApp(const MothersDayApp());
}

class MothersDayApp extends StatelessWidget {
  const MothersDayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Happy Mother\'s Day',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _rose,
          primary: _rose,
          secondary: _leaf,
          tertiary: _lavender,
          surface: _surface,
        ),
        textTheme: Typography.material2021().black.apply(
          fontFamily: 'Avenir',
          fontFamilyFallback: const ['Inter', 'Helvetica', 'Arial'],
          bodyColor: _ink,
          displayColor: _ink,
        ),
      ),
      home: const MothersDayHome(),
    );
  }
}

class MothersDayHome extends StatefulWidget {
  const MothersDayHome({super.key});

  @override
  State<MothersDayHome> createState() => _MothersDayHomeState();
}

class _MothersDayHomeState extends State<MothersDayHome>
    with TickerProviderStateMixin {
  final _heroKey = GlobalKey();
  final _memoriesKey = GlobalKey();
  final _photosKey = GlobalKey();
  final _bouquetKey = GlobalKey();
  final _letterKey = GlobalKey();
  late final AnimationController _floatController;
  late final AnimationController _burstController;

  var _selectedMemory = 0;
  var _selectedPhoto = 0;
  var _selectedFlower = 0;
  var _letterOpen = false;
  List<_Particle> _particles = const [];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 9000),
    )..repeat();
    _burstController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1800),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && mounted) {
            setState(() => _particles = const []);
          }
        });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  void _sendFlowers() {
    final random = math.Random(DateTime.now().millisecondsSinceEpoch);
    setState(() {
      _particles = List.generate(58, (index) {
        return _Particle(
          angle: -math.pi + random.nextDouble() * math.pi,
          distance: 130 + random.nextDouble() * 540,
          drift: -90 + random.nextDouble() * 180,
          size: 7 + random.nextDouble() * 18,
          spin: -2.4 + random.nextDouble() * 4.8,
          color: [
            _rose,
            _sun,
            _lavender,
            _leaf,
            const Color(0xFFFFB8CB),
          ][random.nextInt(5)],
        );
      });
    });
    _burstController.forward(from: 0);
  }

  void _openLetter() {
    setState(() => _letterOpen = true);
    _scrollTo(_letterKey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                _Hero(
                  key: _heroKey,
                  floatController: _floatController,
                  onOpenLetter: _openLetter,
                  onSendFlowers: _sendFlowers,
                ),
                _Memories(
                  key: _memoriesKey,
                  selected: _selectedMemory,
                  onSelect: (index) => setState(() => _selectedMemory = index),
                  onCelebrate: _sendFlowers,
                ),
                _PhotoStory(
                  key: _photosKey,
                  selected: _selectedPhoto,
                  onSelect: (index) => setState(() => _selectedPhoto = index),
                  onCelebrate: _sendFlowers,
                ),
                _Bouquet(
                  key: _bouquetKey,
                  selected: _selectedFlower,
                  onSelect: (index) {
                    setState(() => _selectedFlower = index);
                    _sendFlowers();
                  },
                ),
                _Letter(
                  key: _letterKey,
                  isOpen: _letterOpen,
                  onToggle: () => setState(() => _letterOpen = !_letterOpen),
                ),
                _Footer(
                  onTop: () => _scrollTo(_heroKey),
                  onSendFlowers: _sendFlowers,
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: _Nav(
                onHome: () => _scrollTo(_heroKey),
                onMemories: () => _scrollTo(_memoriesKey),
                onPhotos: () => _scrollTo(_photosKey),
                onBouquet: () => _scrollTo(_bouquetKey),
                onLetter: () => _scrollTo(_letterKey),
              ),
            ),
          ),
          if (_particles.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _burstController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _BurstPainter(
                        progress: _burstController.value,
                        particles: _particles,
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav({
    required this.onHome,
    required this.onMemories,
    required this.onPhotos,
    required this.onBouquet,
    required this.onLetter,
  });

  final VoidCallback onHome;
  final VoidCallback onMemories;
  final VoidCallback onPhotos;
  final VoidCallback onBouquet;
  final VoidCallback onLetter;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _fade(_surface, 0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFEBD8CE)),
          boxShadow: [
            BoxShadow(
              color: _fade(Colors.black, 0.08),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Wrap(
            spacing: 5,
            runSpacing: 5,
            alignment: WrapAlignment.center,
            children: [
              _NavButton(
                icon: Icons.home_rounded,
                label: 'Home',
                onTap: onHome,
              ),
              _NavButton(
                icon: Icons.auto_stories_rounded,
                label: 'Memories',
                onTap: onMemories,
              ),
              _NavButton(
                icon: Icons.photo_library_rounded,
                label: 'Photos',
                onTap: onPhotos,
              ),
              _NavButton(
                icon: Icons.local_florist_rounded,
                label: 'Bouquet',
                onTap: onBouquet,
              ),
              _NavButton(
                icon: Icons.mail_rounded,
                label: 'Letter',
                onTap: onLetter,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: IconButton.filledTonal(
        onPressed: onTap,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: _fade(Colors.white, 0.75),
          foregroundColor: const Color(0xFF704451),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    super.key,
    required this.floatController,
    required this.onOpenLetter,
    required this.onSendFlowers,
  });

  final Animation<double> floatController;
  final VoidCallback onOpenLetter;
  final VoidCallback onSendFlowers;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final headlineSize = constraints.maxWidth >= 1100
            ? 74.0
            : isWide
            ? 56.0
            : 42.0;
        final heroHeight = math.max(
          MediaQuery.sizeOf(context).height * 0.9,
          isWide ? 690.0 : 1020.0,
        );

        return SizedBox(
          height: heroHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(_floralBackground, fit: BoxFit.cover),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      _fade(_paper, 0.99),
                      _fade(_paper, isWide ? 0.76 : 0.93),
                      _fade(const Color(0xFFFFE3E9), 0.45),
                    ],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: floatController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _AmbientPainter(progress: floatController.value),
                  );
                },
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isWide ? 72 : 22,
                    112,
                    isWide ? 72 : 22,
                    30,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: isWide
                          ? Row(
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: _HeroCopy(
                                    centered: false,
                                    headlineSize: headlineSize,
                                    onOpenLetter: onOpenLetter,
                                    onSendFlowers: onSendFlowers,
                                  ),
                                ),
                                const SizedBox(width: 48),
                                Expanded(
                                  flex: 9,
                                  child: _PhotoFrame(
                                    animation: floatController,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _HeroCopy(
                                  centered: true,
                                  headlineSize: headlineSize,
                                  onOpenLetter: onOpenLetter,
                                  onSendFlowers: onSendFlowers,
                                ),
                                const SizedBox(height: 34),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 280,
                                  ),
                                  child: _PhotoFrame(
                                    animation: floatController,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.centered,
    required this.headlineSize,
    required this.onOpenLetter,
    required this.onSendFlowers,
  });

  final bool centered;
  final double headlineSize;
  final VoidCallback onOpenLetter;
  final VoidCallback onSendFlowers;

  @override
  Widget build(BuildContext context) {
    final alignment = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.left;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        const _Pill(icon: Icons.favorite_rounded, text: 'May 10, 2026'),
        const SizedBox(height: 20),
        Text(
          'Happy Mother\'s Day, Mom',
          textAlign: textAlign,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontFamily: 'Georgia',
            fontFamilyFallback: const ['Times New Roman', 'serif'],
            fontSize: headlineSize,
            height: 0.98,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF3B2029),
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'This little website is made just for you, with your smile, your flowers, and a lot of love in every tap.',
          textAlign: textAlign,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            height: 1.45,
            color: const Color(0xFF60494B),
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          children: [
            FilledButton.icon(
              onPressed: onOpenLetter,
              icon: const Icon(Icons.mark_email_read_rounded),
              label: const Text('Open your letter'),
              style: _filledButton(_rose),
            ),
            OutlinedButton.icon(
              onPressed: onSendFlowers,
              icon: const Icon(Icons.local_florist_rounded),
              label: const Text('Send flowers'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B3E50),
                side: const BorderSide(color: Color(0xFFD79AAF)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          children: const [
            _SmallBadge(
              icon: Icons.wb_sunny_rounded,
              text: 'Your smile lights up the day',
            ),
            _SmallBadge(
              icon: Icons.home_rounded,
              text: 'Your love feels like home',
            ),
            _SmallBadge(
              icon: Icons.celebration_rounded,
              text: 'Today is all yours',
            ),
          ],
        ),
      ],
    );
  }
}

class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, math.sin(animation.value * _tau) * 8),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 24,
            top: 24,
            right: 24,
            bottom: 24,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _fade(const Color(0xFFF4C7D6), 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: _fade(const Color(0xFF6E364A), 0.18),
                  blurRadius: 42,
                  offset: const Offset(0, 24),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: AspectRatio(
                  aspectRatio: 0.78,
                  child: Image.asset(_momPhoto, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
          Positioned(
            left: -12,
            bottom: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _fade(Colors.white, 0.95),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEFD6C9)),
                boxShadow: [
                  BoxShadow(
                    color: _fade(Colors.black, 0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_florist_rounded, color: _rose),
                    SizedBox(width: 10),
                    Text(
                      'Best smile',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Memories extends StatelessWidget {
  const _Memories({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onCelebrate,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCelebrate;

  static const items = [
    _Memory(
      Icons.sentiment_satisfied_alt_rounded,
      'Smile',
      'The smile that turns a normal day into something worth remembering.',
      _rose,
    ),
    _Memory(
      Icons.local_florist_rounded,
      'Flowers',
      'A small bouquet for someone who deserves the whole garden.',
      _sun,
    ),
    _Memory(
      Icons.favorite_rounded,
      'Love',
      'Soft, steady, patient, and always there when it matters most.',
      _lavender,
    ),
    _Memory(
      Icons.home_rounded,
      'Home',
      'Every little thing you do becomes part of what home feels like.',
      _leaf,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final current = items[selected];

    return _Section(
      color: _ink,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final board = _MemoryBoard(item: current, selected: selected);
          final controls = _MemoryControls(
            items: items,
            selected: selected,
            onSelect: onSelect,
            onCelebrate: onCelebrate,
          );

          if (!isWide) {
            return Column(
              children: [board, const SizedBox(height: 18), controls],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 7, child: board),
              const SizedBox(width: 28),
              Expanded(flex: 6, child: controls),
            ],
          );
        },
      ),
    );
  }
}

class _MemoryBoard extends StatelessWidget {
  const _MemoryBoard({required this.item, required this.selected});

  final _Memory item;
  final int selected;

  static const _images = [
    _generatedMomSunroom,
    _generatedMomGarden,
    _generatedMomBouquet,
    _generatedMomSunroom,
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 360),
      switchInCurve: Curves.easeOutCubic,
      child: DecoratedBox(
        key: ValueKey(item.title),
        decoration: BoxDecoration(
          color: const Color(0xFF24191D),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _fade(Colors.white, 0.12)),
          boxShadow: [
            BoxShadow(
              color: _fade(Colors.black, 0.32),
              blurRadius: 36,
              offset: const Offset(0, 22),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 520,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(_images[selected], fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        _fade(Colors.black, 0.12),
                        _fade(Colors.black, 0.76),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  top: 24,
                  child: _DarkPill(icon: item.icon, text: 'Memory mixer'),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.icon, color: item.color, size: 42),
                      const SizedBox(height: 12),
                      Text(
                        item.title,
                        style: Theme.of(context).textTheme.displayMedium
                            ?.copyWith(
                              fontFamily: 'Georgia',
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.note,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: _fade(Colors.white, 0.88),
                          height: 1.35,
                          letterSpacing: 0,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          for (var i = 0; i < 4; i++) ...[
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i == selected
                                      ? item.color
                                      : _fade(Colors.white, 0.28),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                            if (i != 3) const SizedBox(width: 8),
                          ],
                        ],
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
}

class _MemoryControls extends StatelessWidget {
  const _MemoryControls({
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.onCelebrate,
  });

  final List<_Memory> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCelebrate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _DarkPill(
          icon: Icons.auto_awesome_rounded,
          text: 'Choose a feeling',
        ),
        const SizedBox(height: 18),
        Text(
          'A cooler little board for the things she makes brighter.',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontFamily: 'Georgia',
            color: Colors.white,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < items.length; i++) ...[
          _MemoryChoice(
            item: items[i],
            selected: selected == i,
            index: i + 1,
            onTap: () => onSelect(i),
          ),
          if (i != items.length - 1) const SizedBox(height: 10),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onCelebrate,
          icon: const Icon(Icons.local_florist_rounded),
          label: const Text('Celebrate this one'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _ink,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}

class _MemoryChoice extends StatelessWidget {
  const _MemoryChoice({
    required this.item,
    required this.selected,
    required this.index,
    required this.onTap,
  });

  final _Memory item;
  final bool selected;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? _fade(item.color, 0.20) : _fade(Colors.white, 0.07),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? item.color : _fade(Colors.white, 0.13),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                index.toString().padLeft(2, '0'),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: _fade(Colors.white, 0.58),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
            Icon(item.icon, color: item.color, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _fade(Colors.white, 0.68),
                      height: 1.25,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: selected ? 1 : 0.35,
              duration: const Duration(milliseconds: 180),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoStory extends StatelessWidget {
  const _PhotoStory({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onCelebrate,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCelebrate;

  static const photos = [
    _StoryPhoto(
      _generatedMomSunroom,
      'Sunroom Smile',
      'Generated warm-window scene',
      Icons.sentiment_satisfied_alt_rounded,
      _rose,
      -0.018,
    ),
    _StoryPhoto(
      _generatedMomGarden,
      'Garden Moment',
      'Generated flower-garden scene',
      Icons.camera_alt_rounded,
      _lavender,
      0.012,
    ),
    _StoryPhoto(
      _generatedMomBouquet,
      'Bouquet Joy',
      'Generated bouquet portrait',
      Icons.local_florist_rounded,
      _leaf,
      -0.01,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      color: const Color(0xFFEFF4EA),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 920;
          final intro = Column(
            crossAxisAlignment: isWide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              const _Eyebrow('Gallery mode'),
              const SizedBox(height: 12),
              Text(
                'A better photo wall, with one big moment in focus.',
                textAlign: isWide ? TextAlign.left : TextAlign.center,
                style: _sectionTitle(context),
              ),
              const SizedBox(height: 14),
              Text(
                'The images are still grounded in her real picture, but the interaction feels more like flipping through a keepsake gallery.',
                textAlign: isWide ? TextAlign.left : TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF655154),
                  height: 1.5,
                  letterSpacing: 0,
                ),
              ),
            ],
          );

          final gallery = _PhotoGallery(
            photos: photos,
            selected: selected,
            onSelect: onSelect,
            onCelebrate: onCelebrate,
          );

          if (!isWide) {
            return Column(
              children: [intro, const SizedBox(height: 28), gallery],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 4, child: intro),
              const SizedBox(width: 36),
              Expanded(flex: 8, child: gallery),
            ],
          );
        },
      ),
    );
  }
}

class _PhotoGallery extends StatelessWidget {
  const _PhotoGallery({
    required this.photos,
    required this.selected,
    required this.onSelect,
    required this.onCelebrate,
  });

  final List<_StoryPhoto> photos;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCelebrate;

  @override
  Widget build(BuildContext context) {
    final photo = photos[selected];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD8E2D0)),
        boxShadow: [
          BoxShadow(
            color: _fade(const Color(0xFF405437), 0.16),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              switchInCurve: Curves.easeOutCubic,
              child: ClipRRect(
                key: ValueKey(photo.asset),
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 430,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(photo.asset, fit: BoxFit.cover),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              _fade(Colors.black, 0.56),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 18,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    photo.icon,
                                    color: photo.color,
                                    size: 30,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    photo.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          fontFamily: 'Georgia',
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0,
                                        ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    photo.caption,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: _fade(Colors.white, 0.84),
                                          letterSpacing: 0,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton.filled(
                              onPressed: () =>
                                  onSelect((selected + 1) % photos.length),
                              icon: const Icon(Icons.skip_next_rounded),
                              tooltip: 'Next photo',
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _ink,
                                fixedSize: const Size.square(54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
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
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 560;
                final thumbs = [
                  for (var i = 0; i < photos.length; i++)
                    _PhotoThumb(
                      photo: photos[i],
                      selected: selected == i,
                      onTap: () => onSelect(i),
                    ),
                ];
                if (narrow) {
                  return Column(
                    children: [
                      ...thumbs.expand(
                        (thumb) => [thumb, const SizedBox(height: 10)],
                      ),
                      _GalleryAction(onPressed: onCelebrate),
                    ],
                  );
                }
                return Row(
                  children: [
                    for (var i = 0; i < thumbs.length; i++) ...[
                      Expanded(child: thumbs[i]),
                      if (i != thumbs.length - 1) const SizedBox(width: 10),
                    ],
                    const SizedBox(width: 10),
                    _GalleryAction(onPressed: onCelebrate),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({
    required this.photo,
    required this.selected,
    required this.onTap,
  });

  final _StoryPhoto photo;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: selected ? _fade(photo.color, 0.18) : const Color(0xFFF7FAF3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? photo.color : const Color(0xFFDCE6D4),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                photo.asset,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                photo.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: _ink,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GalleryAction extends StatelessWidget {
  const _GalleryAction({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.auto_awesome_rounded),
      label: const Text('Sparkle'),
      style: FilledButton.styleFrom(
        backgroundColor: _leaf,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _Bouquet extends StatelessWidget {
  const _Bouquet({super.key, required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  static const notes = [
    _Flower(
      Icons.spa_rounded,
      'Gentle',
      'For the calm you bring when everything feels too loud.',
      _rose,
    ),
    _Flower(
      Icons.light_mode_rounded,
      'Bright',
      'For the way your happiness makes the whole room warmer.',
      _sun,
    ),
    _Flower(
      Icons.volunteer_activism_rounded,
      'Strong',
      'For all the quiet strength you give without asking for anything back.',
      _leaf,
    ),
    _Flower(
      Icons.auto_awesome_rounded,
      'Beautiful',
      'For your beautiful heart, your laugh, and every little kindness.',
      _lavender,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final selectedNote = notes[selected];
    return _Section(
      color: const Color(0xFFF7EFE8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final bouquet = _BouquetPicker(
            selected: selected,
            flowers: notes,
            onSelect: onSelect,
          );
          final message = Column(
            crossAxisAlignment: isWide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              const _Eyebrow('Build her bouquet'),
              const SizedBox(height: 12),
              Text(
                'Each flower opens a different thank you.',
                textAlign: isWide ? TextAlign.left : TextAlign.center,
                style: _sectionTitle(context),
              ),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _FlowerMessage(
                  key: ValueKey(selectedNote.title),
                  flower: selectedNote,
                ),
              ),
            ],
          );

          if (!isWide) {
            return Column(
              children: [bouquet, const SizedBox(height: 28), message],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 9, child: bouquet),
              const SizedBox(width: 42),
              Expanded(flex: 8, child: message),
            ],
          );
        },
      ),
    );
  }
}

class _BouquetPicker extends StatelessWidget {
  const _BouquetPicker({
    required this.selected,
    required this.flowers,
    required this.onSelect,
  });

  final int selected;
  final List<_Flower> flowers;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _fade(Colors.white, 0.64),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFEAD7C8)),
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Opacity(
                opacity: 0.42,
                child: Image.asset(_floralBackground, fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _StemPainter())),
          for (var i = 0; i < flowers.length; i++)
            Align(
              alignment: [
                const Alignment(-0.48, -0.42),
                const Alignment(0.46, -0.48),
                const Alignment(-0.36, 0.42),
                const Alignment(0.42, 0.34),
              ][i],
              child: _FlowerButton(
                flower: flowers[i],
                selected: selected == i,
                onTap: () => onSelect(i),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: _fade(Colors.black, 0.1),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: ClipOval(
                child: SizedBox.square(
                  dimension: 94,
                  child: Image.asset(_momPhoto, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowerButton extends StatelessWidget {
  const _FlowerButton({
    required this.flower,
    required this.selected,
    required this.onTap,
  });

  final _Flower flower;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: flower.title,
      child: AnimatedScale(
        scale: selected ? 1.14 : 1,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        child: IconButton.filled(
          onPressed: onTap,
          icon: Icon(flower.icon, size: 36),
          style: IconButton.styleFrom(
            backgroundColor: flower.color,
            foregroundColor: Colors.white,
            fixedSize: const Size.square(76),
            shape: const CircleBorder(),
            side: BorderSide(
              color: selected ? Colors.white : flower.color,
              width: 4,
            ),
            elevation: selected ? 10 : 3,
          ),
        ),
      ),
    );
  }
}

class _FlowerMessage extends StatelessWidget {
  const _FlowerMessage({super.key, required this.flower});

  final _Flower flower;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _fade(flower.color, 0.42)),
        boxShadow: [
          BoxShadow(
            color: _fade(flower.color, 0.14),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(flower.icon, color: flower.color, size: 36),
            const SizedBox(height: 18),
            Text(
              flower.title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: const Color(0xFF3B2029),
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              flower.body,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF5F4B4E),
                height: 1.48,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({super.key, required this.isOpen, required this.onToggle});

  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return _Section(
      color: _paper,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            children: [
              const _Eyebrow('A letter for you'),
              const SizedBox(height: 12),
              Text(
                'A small note for a very big love.',
                textAlign: TextAlign.center,
                style: _sectionTitle(context),
              ),
              const SizedBox(height: 26),
              FilledButton.icon(
                onPressed: onToggle,
                icon: Icon(isOpen ? Icons.drafts_rounded : Icons.mail_rounded),
                label: Text(isOpen ? 'Close letter' : 'Open letter'),
                style: _filledButton(_leaf),
              ),
              const SizedBox(height: 22),
              AnimatedSize(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                child: isOpen ? const _LetterPaper() : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterPaper extends StatelessWidget {
  const _LetterPaper();

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.titleMedium?.copyWith(
      height: 1.65,
      color: const Color(0xFF4F3E41),
      letterSpacing: 0,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEAD7C8)),
        boxShadow: [
          BoxShadow(
            color: _fade(const Color(0xFF6E364A), 0.1),
            blurRadius: 36,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dear Mom,',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w700,
                color: _rose,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Thank you for every laugh, every lesson, every meal, every ride, every reminder, and every quiet moment where your love made everything feel okay. You make ordinary days softer and special days brighter.',
              style: body,
            ),
            const SizedBox(height: 16),
            Text(
              'Today is just one day, but the gratitude is every day. I hope this little surprise makes you smile the way you always make us smile.',
              style: body,
            ),
            const SizedBox(height: 24),
            Text(
              'Happy Mother\'s Day. I love you.',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w700,
                color: _ink,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.onTop, required this.onSendFlowers});

  final VoidCallback onTop;
  final VoidCallback onSendFlowers;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: _ink),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 46),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 18,
              children: [
                Text(
                  'Made with love for Mother\'s Day.',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onSendFlowers,
                      icon: const Icon(Icons.local_florist_rounded),
                      label: const Text('More flowers'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFFDDA5B8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    IconButton.filled(
                      onPressed: onTop,
                      icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      tooltip: 'Back to top',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: _ink,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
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
}

class _Section extends StatelessWidget {
  const _Section({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 82),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _fade(Colors.white, 0.78),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEFD6C9)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: _rose),
            const SizedBox(width: 8),
            Text(
              text,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF6F4B4E),
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkPill extends StatelessWidget {
  const _DarkPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _fade(Colors.white, 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _fade(Colors.white, 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: const Color(0xFFFFD2DE)),
            const SizedBox(width: 8),
            Text(
              text,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _fade(_surface, 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEFD9CF)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: _leaf),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 190),
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF584648),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: _rose,
        fontWeight: FontWeight.w900,
        letterSpacing: 0,
      ),
    );
  }
}

ButtonStyle _filledButton(Color color) {
  return FilledButton.styleFrom(
    backgroundColor: color,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );
}

TextStyle? _sectionTitle(BuildContext context) {
  return Theme.of(context).textTheme.displaySmall?.copyWith(
    fontFamily: 'Georgia',
    fontWeight: FontWeight.w700,
    color: const Color(0xFF3B2029),
    letterSpacing: 0,
  );
}

class _AmbientPainter extends CustomPainter {
  _AmbientPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [_rose, _sun, _lavender, _leaf];
    for (var i = 0; i < 18; i++) {
      final t = (progress + i * 0.071) % 1;
      final x = size.width * ((i * 0.173 + math.sin(t * _tau) * 0.02) % 1);
      final y = size.height * (0.08 + ((t + i * 0.13) % 1) * 0.82);
      final paint = Paint()..color = _fade(colors[i % colors.length], 0.14);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(t * _tau + i)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 10 + (i % 4) * 3,
            height: 22 + (i % 5) * 4,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _StemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final targets = [
      Offset(size.width * 0.26, size.height * 0.30),
      Offset(size.width * 0.73, size.height * 0.27),
      Offset(size.width * 0.32, size.height * 0.72),
      Offset(size.width * 0.70, size.height * 0.68),
    ];
    final stem = Paint()
      ..color = _fade(_leaf, 0.42)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (final target in targets) {
      final path = Path()
        ..moveTo(center.dx, center.dy + 42)
        ..quadraticBezierTo(
          (center.dx + target.dx) / 2,
          center.dy,
          target.dx,
          target.dy,
        );
      canvas.drawPath(path, stem);
    }

    final ribbon = Paint()
      ..color = _fade(_rose, 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 60),
        width: 170,
        height: 80,
      ),
      0.08,
      math.pi * 0.9,
      false,
      ribbon,
    );
  }

  @override
  bool shouldRepaint(covariant _StemPainter oldDelegate) => false;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.progress, required this.particles});

  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.5, size.height * 0.64);
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = 1 - progress;

    for (final particle in particles) {
      final offset =
          origin +
          Offset(
            math.cos(particle.angle) * particle.distance * eased +
                particle.drift * progress,
            math.sin(particle.angle) * particle.distance * eased -
                80 * math.sin(progress * math.pi),
          );
      final paint = Paint()..color = _fade(particle.color, fade * 0.82);
      canvas
        ..save()
        ..translate(offset.dx, offset.dy)
        ..rotate(progress * particle.spin * _tau)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: particle.size,
            height: particle.size * 1.85,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.particles.length != particles.length;
  }
}

class _StoryPhoto {
  const _StoryPhoto(
    this.asset,
    this.title,
    this.caption,
    this.icon,
    this.color,
    this.tilt,
  );

  final String asset;
  final String title;
  final String caption;
  final IconData icon;
  final Color color;
  final double tilt;
}

class _Memory {
  const _Memory(this.icon, this.title, this.note, this.color);

  final IconData icon;
  final String title;
  final String note;
  final Color color;
}

class _Flower {
  const _Flower(this.icon, this.title, this.body, this.color);

  final IconData icon;
  final String title;
  final String body;
  final Color color;
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.drift,
    required this.size,
    required this.spin,
    required this.color,
  });

  final double angle;
  final double distance;
  final double drift;
  final double size;
  final double spin;
  final Color color;
}
