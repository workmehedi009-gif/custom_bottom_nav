import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() => runApp(const SidebarApp());

const _accent = Color(0xFF8B3DFF);
const _accentSoft = Color(0xFFB07CFF);

class SidebarApp extends StatelessWidget {
  const SidebarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sidebar UI',
      theme: ThemeData.dark(useMaterial3: true)
          .copyWith(scaffoldBackgroundColor: Colors.black),
      home: const SidebarPage(),
    );
  }
}

class SidebarPage extends StatelessWidget {
  const SidebarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _SilkBackgroundPainter()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedSidebar(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuEntry {
  final IconData icon;
  final String label;
  final int? badge;
  const _MenuEntry(this.icon, this.label, [this.badge]);
}

const _entries = <_MenuEntry>[
  _MenuEntry(Icons.home_rounded, 'Home'),
  _MenuEntry(Icons.delete_outline_rounded, 'Torrents', 3),
  _MenuEntry(Icons.trending_up_rounded, 'Trending Videos'),
  _MenuEntry(Icons.sell_rounded, 'Labels'),
  _MenuEntry(Icons.drag_handle_rounded, 'Feeds'),
  _MenuEntry(Icons.devices_other_rounded, 'Devices'),
  _MenuEntry(Icons.add_rounded, 'BTFS'),
];

class AnimatedSidebar extends StatefulWidget {
  const AnimatedSidebar({super.key});

  @override
  State<AnimatedSidebar> createState() => _AnimatedSidebarState();
}

class _AnimatedSidebarState extends State<AnimatedSidebar>
    with SingleTickerProviderStateMixin {
  static const double _collapsedW = 72;
  static const double _expandedW = 268;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
    value: 0,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Curves.easeInOutCubicEmphasized,
  );

  int _active = 0;
  bool get _open => _c.value > 0.5 || _c.status == AnimationStatus.forward;

  void _toggle() {
    setState(() {});
    _open ? _c.reverse() : _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Fade/slide an element in during a sub-interval of the animation.
  double _stage(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final t = _t.value;
        final w = _collapsedW + (_expandedW - _collapsedW) * t;
        return SizedBox(
          width: w,
          height: 720,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xE61B1B2B), Color(0xF20E0E18)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .08),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withValues(alpha: .10 + .10 * t),
                        blurRadius: 40,
                        spreadRadius: -6,
                      ),
                      const BoxShadow(
                        color: Colors.black54,
                        blurRadius: 30,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: _content(t),
                  ),
                ),
              ),
              // collapse / expand button hugging the top-right edge
              Positioned(
                top: 22,
                right: -9,
                child: GestureDetector(
                  onTap: _toggle,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1F1F2E),
                        border: Border.all(
                          color: _accent.withValues(alpha: .35 + .3 * t),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _accent.withValues(alpha: .35),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Transform.rotate(
                        angle: math.pi * t,
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Colors.white70,
                        ),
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

  Widget _content(double t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // fake window controls
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '–  □  ×',
                maxLines: 1,
                style: TextStyle(fontSize: 8, color: Colors.white54),
              ),
            ),
          ),
          const SizedBox(height: 10),
          // logo + title
          SizedBox(
            height: 44,
            child: Row(
              children: [
                const SizedBox(width: 2),
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.white, Color(0xFFBDBDD6)],
                    ),
                  ),
                  child: const Icon(
                    Icons.blur_on_rounded,
                    color: Colors.black87,
                    size: 24,
                  ),
                ),
                Expanded(
                  child: _fade(
                    t,
                    .35,
                    .75,
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Text(
                        'Sidebar UI',
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _search(t),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'Menu',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: .4),
                letterSpacing: .5,
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _entries.length; i++)
            _NavItem(
              entry: _entries[i],
              active: _active == i,
              t: t,
              // staggered label entrance
              reveal: _stage(t, .25 + i * .05, .65 + i * .05),
              onTap: () => setState(() => _active = i),
            ),
          const Spacer(),
          Divider(color: Colors.white.withValues(alpha: .06), height: 20),
          _footerRow(
            t,
            icon: const Text(
              'Pro',
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800),
            ),
            label: 'Upgrade to Pro',
            trailing: Icons.arrow_forward_rounded,
            circleWhite: true,
          ),
          _footerRow(
            t,
            icon: const Icon(
              Icons.cloud_download_rounded,
              size: 17,
              color: Colors.white70,
            ),
            label: 'Download Torrents Faster',
          ),
        ],
      ),
    );
  }

  Widget _fade(double t, double s, double e, Widget child) {
    final v = _stage(t, s, e);
    return Opacity(
      opacity: v,
      child: Transform.translate(
        offset: Offset(-12 * (1 - v), 0),
        child: child,
      ),
    );
  }

  Widget _search(double t) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 40,
            child: Icon(Icons.search_rounded, size: 17, color: Colors.white70),
          ),
          Expanded(
            child: _fade(
              t,
              .4,
              .8,
              Text(
                'Search',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: .35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _footerRow(
    double t, {
    required Widget icon,
    required String label,
    IconData? trailing,
    bool circleWhite = false,
  }) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Center(
              child: circleWhite
                  ? Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: DefaultTextStyle.merge(
                        style: const TextStyle(color: Colors.black),
                        child: icon,
                      ),
                    )
                  : icon,
            ),
          ),
          Expanded(
            child: _fade(
              t,
              .5,
              .9,
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ),
          ),
          if (trailing != null && t > .85)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(trailing, size: 16, color: Colors.white70),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final _MenuEntry entry;
  final bool active;
  final double t;
  final double reveal;
  final VoidCallback onTap;
  const _NavItem({
    required this.entry,
    required this.active,
    required this.t,
    required this.reveal,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.active;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          height: 40,
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: a
                ? LinearGradient(
                    colors: [
                      _accent.withValues(alpha: .28),
                      _accent.withValues(alpha: .04),
                    ],
                  )
                : null,
            color: !a && _hover ? Colors.white.withValues(alpha: .06) : null,
            boxShadow: a
                ? [
                    BoxShadow(
                      color: _accent.withValues(alpha: .25),
                      blurRadius: 18,
                      spreadRadius: -4,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              // neon indicator bar on the left edge
              Positioned(
                left: 0,
                top: 8,
                bottom: 8,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: 3,
                  decoration: BoxDecoration(
                    color: a ? _accentSoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: a
                        ? [
                            BoxShadow(
                              color: _accent,
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
              Positioned.fill(
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 250),
                        scale: _hover ? 1.15 : 1,
                        child: Icon(
                          widget.entry.icon,
                          size: 17,
                          color: a || _hover ? Colors.white : Colors.white60,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Opacity(
                        opacity: widget.reveal,
                        child: Transform.translate(
                          offset: Offset(-14 * (1 - widget.reveal), 0),
                          child: Text(
                            widget.entry.label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: a ? FontWeight.w600 : FontWeight.w400,
                              color: a ? Colors.white : Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (widget.entry.badge != null)
                      // collapsed: tiny dot on the icon; expanded: numbered pill
                      widget.t > .85
                          ? Container(
                              margin: const EdgeInsets.only(right: 10),
                              width: 18,
                              height: 18,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: _accent,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${widget.entry.badge}',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                  ],
                ),
              ),
              if (widget.entry.badge != null && widget.t <= .85)
                Positioned(
                  left: 30,
                  top: 8,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: _accent, blurRadius: 6)],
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

/// Dark, silky background with soft light ribbons, like the reference.
class _SilkBackgroundPainter extends CustomPainter {
  const _SilkBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(.4, .2),
          radius: 1.2,
          colors: [Color(0xFF3A3A3F), Color(0xFF151518), Color(0xFF050506)],
          stops: [0, .6, 1],
        ).createShader(rect),
    );

    final w = size.width, h = size.height;
    for (var i = 0; i < 6; i++) {
      final k = i / 5;
      final path = Path()
        ..moveTo(w * (.35 + .08 * i), h * 1.05)
        ..cubicTo(
          w * (.30 + .06 * i),
          h * .70,
          w * (.72 + .05 * i),
          h * .55,
          w * (.60 + .09 * i),
          -h * .05,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 - k * 1.5
          ..color = Colors.white.withValues(alpha: .20 - k * .12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
    final soft = Path()
      ..moveTo(0, h * .75)
      ..quadraticBezierTo(w * .3, h * .45, w * .55, h * 1.05);
    canvas.drawPath(
      soft,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white.withValues(alpha: .15),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
