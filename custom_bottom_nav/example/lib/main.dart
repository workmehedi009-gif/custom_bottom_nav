import 'package:flutter/material.dart';

import 'package:glide_nav_bar/glide_nav_bar.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: const DemoPage(),
    );
  }
}

const _items = [
  NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
  NavItem(icon: Icons.favorite_border_rounded, activeIcon: Icons.favorite_rounded, label: 'Likes'),
  NavItem(icon: Icons.add_circle_outline_rounded, label: 'Create'),
  NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  NavItem(icon: Icons.notifications_none_rounded, activeIcon: Icons.notifications_rounded, label: 'Alerts', badge: 3),
];

const _accents = [
  Color(0xFF2A9D8F),
  Color(0xFF0984E3),
  Color(0xFF6C5CE7),
  Color(0xFFE84393),
  Color(0xFFFF9F43),
  Color(0xFF00D2A0),
];

const _bars = [
  Color(0xE60E2F33),
  Color(0xE6101828),
  Color(0xE62A1238),
  Color(0xE6000000),
  Color(0xE6FFFFFF),
];

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _index = 0;
  int _count = 5;
  bool _useGradient = false;
  NavConfig _cfg = const NavConfig();

  void _set(NavConfig c) => setState(() => _cfg = c);

  @override
  Widget build(BuildContext context) {
    final items = _items.sublist(0, _count);
    final index = _index.clamp(0, _count - 1);

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF0B2A2E),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.6, -0.7),
            radius: 1.4,
            colors: [Color(0xFF16595C), Color(0xFF0A2428)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 170),
            children: [
              const Text('One widget · six styles',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Tap any bar. Scroll down to customize the real bottom bar.',
                  style: TextStyle(color: Colors.white54)),
              const SizedBox(height: 12),
              // Gallery: every style, each with its own selection.
              MediaQuery.removePadding(
                context: context,
                removeBottom: true,
                child: Column(
                  children: [
                    for (final s in NavStyle.values) _GalleryBar(style: s, base: _cfg),
                  ],
                ),
              ),
              const Divider(height: 40),
              Text('Customize the bottom bar  ·  ${items[index].label}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              _section('Style'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final s in NavStyle.values)
                    ChoiceChip(
                      label: Text(s.title),
                      selected: s == _cfg.style,
                      onSelected: (_) => _set(_cfg.copyWith(style: s)),
                    ),
                ],
              ),
              _section('Labels'),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in LabelMode.values)
                    ChoiceChip(
                      label: Text(m.name),
                      selected: m == _cfg.labelMode,
                      onSelected: (_) => _set(_cfg.copyWith(labelMode: m)),
                    ),
                ],
              ),
              _section('Accent'),
              _swatches(_accents, _cfg.indicatorColor,
                  (c) => _set(_cfg.copyWith(indicatorColor: c))),
              _section('Bar background'),
              _swatches(_bars, _cfg.backgroundColor,
                  (c) => _set(_cfg.copyWith(backgroundColor: c))),
              _slider('Items', _count.toDouble(), 3, 5,
                  (v) => setState(() => _count = v.round()), divisions: 2),
              _slider('Height', _cfg.height, 52, 96,
                  (v) => _set(_cfg.copyWith(height: v))),
              _slider('Corner radius', _cfg.borderRadius, 0, 48,
                  (v) => _set(_cfg.copyWith(borderRadius: v))),
              _slider('Side margin', _cfg.margin.left, 0, 40, (v) {
                _set(_cfg.copyWith(
                    margin: EdgeInsets.fromLTRB(v, 0, v, _cfg.margin.bottom)));
              }),
              _slider('Icon size', _cfg.iconSize, 16, 32,
                  (v) => _set(_cfg.copyWith(iconSize: v))),
              _slider('Animation (ms)', _cfg.duration.inMilliseconds.toDouble(), 200,
                  1200, (v) {
                _set(_cfg.copyWith(duration: Duration(milliseconds: v.round())));
              }),
              _section('Curve (non-liquid styles)'),
              _curveChips(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Gradient background'),
                value: _useGradient,
                onChanged: (v) {
                  setState(() => _useGradient = v);
                  _set(_cfg.copyWith(
                    gradient: v
                        ? LinearGradient(colors: [
                            _cfg.indicatorColor.withValues(alpha: 0.6),
                            const Color(0xFF0E2F33),
                          ])
                        : null,
                  ));
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Shadow'),
                value: _cfg.shadow,
                onChanged: (v) => _set(_cfg.copyWith(shadow: v)),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GlideNavBar(
        items: items,
        currentIndex: index,
        config: _cfg,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                fontSize: 11, letterSpacing: 1.2, color: Colors.white54)),
      );

  Widget _swatches(List<Color> colors, Color selected, ValueChanged<Color> onSel) {
    return Wrap(
      spacing: 10,
      children: [
        for (final c in colors)
          GestureDetector(
            onTap: () => onSel(c),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: c == selected ? Colors.white : Colors.white24,
                  width: c == selected ? 3 : 1,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _slider(String label, double v, double min, double max,
      ValueChanged<double> on,
      {int? divisions}) {
    return Row(
      children: [
        SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.white70))),
        Expanded(
          child: Slider(
              value: v.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: on),
        ),
        SizedBox(
            width: 36,
            child: Text(v.round().toString(),
                textAlign: TextAlign.end,
                style: const TextStyle(color: Colors.white54))),
      ],
    );
  }

  Widget _curveChips() {
    final curves = <String, Curve>{
      'easeOutCubic': Curves.easeOutCubic,
      'elasticOut': Curves.elasticOut,
      'bounceOut': Curves.bounceOut,
      'easeInOutBack': Curves.easeInOutBack,
      'linear': Curves.linear,
    };
    return Wrap(
      spacing: 8,
      children: [
        for (final e in curves.entries)
          ChoiceChip(
            label: Text(e.key),
            selected: _cfg.curve == e.value,
            onSelected: (_) => _set(_cfg.copyWith(curve: e.value)),
          ),
      ],
    );
  }
}

/// One showcase row: a label + the nav bar in a given style.
class _GalleryBar extends StatefulWidget {
  const _GalleryBar({required this.style, required this.base});

  final NavStyle style;
  final NavConfig base;

  @override
  State<_GalleryBar> createState() => _GalleryBarState();
}

class _GalleryBarState extends State<_GalleryBar> {
  late int _i = switch (widget.style) {
    NavStyle.liquidGlass => 0,
    NavStyle.bounce => 1,
    _ => 2,
  };

  @override
  Widget build(BuildContext context) {
    final b = widget.base;
    final headroom = widget.style == NavStyle.bounce
        ? 96.0
        : (widget.style == NavStyle.neonWave || widget.style == NavStyle.floatingButton)
            ? 36.0
            : 14.0;
    return Padding(
      padding: EdgeInsets.only(top: headroom, bottom: 6),
      child: Column(
        children: [
          Text(
            '${NavStyle.values.indexOf(widget.style) + 1} · ${widget.style.title.toUpperCase()}',
            style: const TextStyle(
                fontSize: 11, letterSpacing: 2.2, color: Colors.white60),
          ),
          SizedBox(height: widget.style == NavStyle.bounce ? 0 : 14),
          Align(
            alignment: Alignment.bottomCenter,
            child: GlideNavBar(
              items: _items,
              currentIndex: _i,
              onTap: (i) => setState(() => _i = i),
              config: b.copyWith(
                style: widget.style,
                margin: EdgeInsets.fromLTRB(b.margin.left, 0, b.margin.right, 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
