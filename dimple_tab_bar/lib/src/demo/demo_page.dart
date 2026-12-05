import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../dimple/dimple_style.dart';
import '../dimple/dimple_tab_bar.dart';
import 'tune_panel.dart';

class _Page {
  const _Page(this.item, this.subtitle);
  final DimpleItem item;
  final String subtitle;
}

const _pages = [
  _Page(
    DimpleItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      tint: Color(0xFFFFB238),
    ),
    'Everything new since yesterday',
  ),
  _Page(
    DimpleItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Explore',
      tint: Color(0xFF3DDC97),
    ),
    'Trails, cafés and quiet corners',
  ),
  _Page(
    DimpleItem(
      icon: Icons.inbox_outlined,
      activeIcon: Icons.inbox_rounded,
      label: 'Inbox',
      tint: Color(0xFFFF6B57),
    ),
    'Two replies are waiting',
  ),
  _Page(
    DimpleItem(
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
      label: 'Saved',
      tint: Color(0xFFB18CFF),
    ),
    'Places you want to come back to',
  ),
  _Page(
    DimpleItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
      tint: Color(0xFF4DB8FF),
    ),
    'Your trips and plan',
  ),
  _Page(
    DimpleItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Settings',
      tint: Color(0xFFFF7EB6),
    ),
    'Make it yours',
  ),
];

class DemoPage extends StatefulWidget {
  const DemoPage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _index = 0;
  bool? _reduceMotion; // null = follow the OS setting
  double _dragDx = 0;
  bool _tuning = false;
  TuneSettings _tune = const TuneSettings();

  List<_Page> get _visible => _pages.sublist(0, _tune.itemCount);

  void _go(int i) => setState(() => _index = i.clamp(0, _visible.length - 1));

  void _setTune(TuneSettings t) => setState(() {
    _tune = t;
    _index = _index.clamp(0, t.itemCount - 1);
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pages = _visible;
    final page = pages[_index];
    final base = DimpleStyle.of(context);
    final style = _tune.applyTo(base);
    final physics = _tune.physics;
    final osReduce = MediaQuery.disableAnimationsOf(context);
    final reduce = _reduceMotion ?? osReduce;
    final ms = reduce ? 0 : 380;

    return Scaffold(
      body: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: page.item.tint),
        duration: Duration(milliseconds: ms),
        curve: Curves.ease,
        builder: (context, tint, child) {
          final t = tint ?? page.item.tint;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, .62),
                radius: 1.0,
                colors: [
                  t.withValues(alpha: widget.isDark ? .16 : .14),
                  t.withValues(alpha: 0),
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(
                isDark: widget.isDark,
                reduceMotion: reduce,
                tuning: _tuning,
                onToggleTune: () => setState(() => _tuning = !_tuning),
                onToggleTheme: widget.onToggleTheme,
                onToggleMotion: () => setState(() => _reduceMotion = !reduce),
              ),
              Expanded(
                child: _tuning
                    ? TunePanel(
                        value: _tune,
                        onChanged: _setTune,
                        accent: page.item.tint,
                      )
                    : GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: (_) => _dragDx = 0,
                        onHorizontalDragUpdate: (d) => _dragDx += d.delta.dx,
                        onHorizontalDragEnd: (_) {
                          if (_dragDx < -60) _go(_index + 1);
                          if (_dragDx > 60) _go(_index - 1);
                        },
                        child: Center(
                          child: _Hero(
                            index: _index,
                            count: pages.length,
                            title: page.item.label,
                            subtitle: page.subtitle,
                            tint: page.item.tint,
                            duration: Duration(milliseconds: reduce ? 0 : 420),
                          ),
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: DimpleTabBar(
                    // Tab count is picked at runtime here, so use fromList.
                    // With a fixed set write DimpleTabItems(home, explore,
                    // ...) and the compiler enforces 2–6 items.
                    items: DimpleTabItems.fromList([
                      for (final (i, p) in pages.indexed)
                        _tune.badges && i == 2
                            ? p.item.copyWith(badge: _Badge(color: p.item.tint))
                            : p.item,
                    ]),
                    currentIndex: _index,
                    onChanged: _go,
                    reduceMotion: reduce,
                    style: style,
                    physics: physics,
                    haptics: _tune.haptics,
                    wrapAround: _tune.wrapAround,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Tap a tab, swipe, or use ← → on a keyboard',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: .38),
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.isDark,
    required this.reduceMotion,
    required this.tuning,
    required this.onToggleTune,
    required this.onToggleTheme,
    required this.onToggleMotion,
  });

  final bool isDark;
  final bool reduceMotion;
  final bool tuning;
  final VoidCallback onToggleTune;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleMotion;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: Row(
        children: [
          Text(
            'DIMPLE',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              fontSize: 14,
              color: on,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: tuning ? 'Close customizer' : 'Customize',
            onPressed: onToggleTune,
            icon: Icon(
              tuning ? Icons.close_rounded : Icons.tune_rounded,
              color: on.withValues(alpha: .7),
            ),
          ),
          IconButton(
            tooltip: reduceMotion ? 'Enable motion' : 'Reduce motion',
            onPressed: onToggleMotion,
            icon: Icon(
              reduceMotion
                  ? Icons.motion_photos_off_outlined
                  : Icons.motion_photos_on_outlined,
              color: on.withValues(alpha: .7),
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Light theme' : 'Dark theme',
            onPressed: onToggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: on.withValues(alpha: .7),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.index,
    required this.count,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.duration,
  });

  final int index;
  final int count;
  final String title;
  final String subtitle;
  final Color tint;
  final Duration duration;

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSurface;
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, anim) => AnimatedBuilder(
        animation: anim,
        child: child,
        builder: (context, child) {
          final v = anim.value;
          final blur = (1 - v) * 8;
          return Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, (1 - v) * 10),
              child: Transform.scale(
                scale: .96 + .04 * v,
                child: blur < .05
                    ? child
                    : ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: blur,
                          sigmaY: blur,
                        ),
                        child: child,
                      ),
              ),
            ),
          );
        },
      ),
      child: Padding(
        key: ValueKey(index),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: tint,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: tint.withValues(alpha: .6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_two(index + 1)} / ${_two(count)}',
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                    color: on.withValues(alpha: .55),
                    fontFeatures: const [ui.FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 56,
                height: 1.05,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.5,
                color: on.withValues(alpha: .92),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: on.withValues(alpha: .55)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: const Text(
      '2',
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    ),
  );
}
