import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The six styles from the reference video – all live in ONE widget.
enum NavStyle {
  /// 1 · Frosted pill that stretches like liquid while sliding.
  liquidGlass,

  /// 2 · Glowing rounded "lens" ring sliding behind the icon.
  neonLens,

  /// 3 · Bubble that hops (with squash & stretch) above the bar.
  bounce,

  /// 4 · Neon outlined bar with a wave that follows the selection.
  neonWave,

  /// 5 · Light cone shining down on the selected item.
  spotlight,

  /// 6 · Round button sitting in a cut-out on the bar's top edge.
  floatingButton,
}

extension NavStyleName on NavStyle {
  String get title => switch (this) {
        NavStyle.liquidGlass => 'Liquid Glass',
        NavStyle.neonLens => 'Dark Neon Lens',
        NavStyle.bounce => 'Bounce',
        NavStyle.neonWave => 'Neon Wave',
        NavStyle.spotlight => 'Spotlight',
        NavStyle.floatingButton => 'Floating Button',
      };
}

enum LabelMode { always, selectedOnly, never }

class NavItem {
  const NavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badge = 0,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;

  /// 0 = no badge.
  final int badge;
}

const Object _keep = Object();

/// All the knobs. Use [copyWith] to tweak anything at runtime.
class NavConfig {
  const NavConfig({
    this.style = NavStyle.liquidGlass,
    this.labelMode = LabelMode.always,
    this.backgroundColor = const Color(0xE60E2F33),
    this.gradient,
    this.borderColor = const Color(0x2EFFFFFF),
    this.activeColor = Colors.white,
    this.inactiveColor = const Color(0xCCFFFFFF),
    this.indicatorColor = const Color(0xFF2A9D8F),
    this.height = 64,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.borderRadius = 32,
    this.iconSize = 20,
    this.labelSize = 10,
    this.bubbleSize = 52,
    this.shadow = true,
    this.haptics = true,
    this.duration = const Duration(milliseconds: 550),
    this.curve = Curves.easeOutCubic,
  });

  final NavStyle style;
  final LabelMode labelMode;
  final Color backgroundColor;
  final Gradient? gradient;
  final Color borderColor;
  final Color activeColor;
  final Color inactiveColor;

  /// Accent colour: lens, glass, bubble, neon glow, spotlight …
  final Color indicatorColor;
  final double height;
  final EdgeInsets margin;
  final double borderRadius;
  final double iconSize;
  final double labelSize;
  final double bubbleSize;
  final bool shadow;
  final bool haptics;
  final Duration duration;
  final Curve curve;

  NavConfig copyWith({
    NavStyle? style,
    LabelMode? labelMode,
    Color? backgroundColor,
    Object? gradient = _keep,
    Color? borderColor,
    Color? activeColor,
    Color? inactiveColor,
    Color? indicatorColor,
    double? height,
    EdgeInsets? margin,
    double? borderRadius,
    double? iconSize,
    double? labelSize,
    double? bubbleSize,
    bool? shadow,
    bool? haptics,
    Duration? duration,
    Curve? curve,
  }) {
    return NavConfig(
      style: style ?? this.style,
      labelMode: labelMode ?? this.labelMode,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      gradient: identical(gradient, _keep) ? this.gradient : gradient as Gradient?,
      borderColor: borderColor ?? this.borderColor,
      activeColor: activeColor ?? this.activeColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      indicatorColor: indicatorColor ?? this.indicatorColor,
      height: height ?? this.height,
      margin: margin ?? this.margin,
      borderRadius: borderRadius ?? this.borderRadius,
      iconSize: iconSize ?? this.iconSize,
      labelSize: labelSize ?? this.labelSize,
      bubbleSize: bubbleSize ?? this.bubbleSize,
      shadow: shadow ?? this.shadow,
      haptics: haptics ?? this.haptics,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
    );
  }
}

/// An animated bottom navigation bar with six switchable styles.
///
/// Pass [items], the selected [currentIndex] and an [onTap] callback.
/// Customise look and feel through [config].
class GlideNavBar extends StatefulWidget {
  const GlideNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.config = const NavConfig(),
  }) : assert(items.length >= 2);

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final NavConfig config;

  @override
  State<GlideNavBar> createState() => _GlideNavBarState();
}

class _GlideNavBarState extends State<GlideNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  double _from = 0;
  double _to = 0;

  NavConfig get cfg => widget.config;
  List<NavItem> get items => widget.items;

  @override
  void initState() {
    super.initState();
    _from = _to = widget.currentIndex.toDouble();
    _c = AnimationController(vsync: this, duration: cfg.duration, value: 1);
  }

  @override
  void didUpdateWidget(GlideNavBar old) {
    super.didUpdateWidget(old);
    _c.duration = cfg.duration;
    final target = widget.currentIndex.toDouble();
    if (target != _to) {
      _from = _posNow;
      _to = target;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double get _posNow => _from + (_to - _from) * cfg.curve.transform(_c.value);

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final bottomPad = cfg.margin.bottom + (cfg.margin.bottom == 0 ? safeBottom : 0);

    return Padding(
      padding: EdgeInsets.fromLTRB(cfg.margin.left, 0, cfg.margin.right, bottomPad),
      child: SizedBox(
        height: cfg.height,
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          final itemW = w / items.length;
          return AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final p = _c.value;
              final pos = _posNow;
              double t(int i) => (1 - (pos - i).abs()).clamp(0.0, 1.0);

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  ..._back(w, itemW, pos, p),
                  _row(itemW, t, pos),
                  ..._front(itemW, pos, p),
                ],
              );
            },
          );
        }),
      ),
    );
  }

  // ───────────────────────── bar + moving shapes behind icons ─────────────────────────

  BoxDecoration get _barDecoration => BoxDecoration(
        color: cfg.gradient == null ? cfg.backgroundColor : null,
        gradient: cfg.gradient,
        borderRadius: BorderRadius.circular(cfg.borderRadius),
        border: Border.all(color: cfg.borderColor),
        boxShadow: cfg.shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      );

  List<Widget> _back(double w, double itemW, double pos, double p) {
    final h = cfg.height;
    final accent = cfg.indicatorColor;
    switch (cfg.style) {
      case NavStyle.liquidGlass:
        {
          // Leading edge races ahead, trailing edge lags → blob stretches.
          final movingRight = _to >= _from;
          final lead = Curves.easeOutCubic.transform(p);
          final lag = Curves.easeInOutCubic.transform(p);
          const pad = 5.0;
          double l(double i) => i * itemW + pad;
          double r(double i) => (i + 1) * itemW - pad;
          final left = _lerp(l(_from), l(_to), movingRight ? lag : lead);
          final right = _lerp(r(_from), r(_to), movingRight ? lead : lag);
          final squash = math.sin(math.pi * p) * 3; // thinner while stretched
          return [
            Positioned.fill(child: DecoratedBox(decoration: _barDecoration)),
            Positioned(
              left: left,
              width: right - left,
              top: 6 + squash,
              bottom: 6 + squash,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(h),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(accent, Colors.white, 0.25)!.withValues(alpha: 0.75),
                      accent.withValues(alpha: 0.55),
                    ],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                  ],
                ),
              ),
            ),
          ];
        }
      case NavStyle.neonLens:
        return [
          Positioned.fill(child: DecoratedBox(decoration: _barDecoration)),
          Positioned(
            left: pos * itemW + 4,
            width: itemW - 8,
            top: 6,
            bottom: 6,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(h),
                color: accent.withValues(alpha: 0.35),
                border: Border.all(
                  color: Color.lerp(accent, Colors.white, 0.45)!,
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(color: accent.withValues(alpha: 0.55), blurRadius: 16),
                ],
              ),
            ),
          ),
        ];
      case NavStyle.bounce:
        return [Positioned.fill(child: DecoratedBox(decoration: _barDecoration))];
      case NavStyle.neonWave:
        return [
          Positioned.fill(
            child: CustomPaint(
              painter: _WavePainter(
                cx: (pos + 0.5) * itemW,
                itemW: itemW,
                radius: cfg.borderRadius,
                fill: cfg.backgroundColor,
                gradient: cfg.gradient,
                neon: Color.lerp(accent, Colors.white, 0.45)!,
                shadow: cfg.shadow,
                bump: _waveBump,
              ),
            ),
          ),
        ];
      case NavStyle.spotlight:
        return [
          Positioned.fill(child: DecoratedBox(decoration: _barDecoration)),
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(cfg.borderRadius),
              child: CustomPaint(
                painter: _ConePainter(
                  cx: (pos + 0.5) * itemW,
                  itemW: itemW,
                  color: accent,
                ),
              ),
            ),
          ),
        ];
      case NavStyle.floatingButton:
        return [
          Positioned.fill(
            child: CustomPaint(
              painter: _NotchPainter(
                cx: (pos + 0.5) * itemW,
                holeRadius: cfg.bubbleSize / 2 + 7,
                radius: cfg.borderRadius,
                color: cfg.backgroundColor,
                gradient: cfg.gradient,
                border: cfg.borderColor,
                shadow: cfg.shadow,
              ),
            ),
          ),
        ];
    }
  }

  double get _waveBump => cfg.height * 0.22;

  // ───────────────────────── shapes in front of the bar ─────────────────────────

  List<Widget> _front(double itemW, double pos, double p) {
    final accent = cfg.indicatorColor;
    final s = cfg.bubbleSize;
    final item = items[widget.currentIndex];
    final cx = (pos + 0.5) * itemW;

    Widget bubbleIcon() => AnimatedSwitcher(
          duration: cfg.duration ~/ 2,
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: _IconWithBadge(
            key: ValueKey(widget.currentIndex),
            icon: item.activeIcon ?? item.icon,
            size: cfg.iconSize + 2,
            color: cfg.activeColor,
            badge: item.badge,
          ),
        );

    switch (cfg.style) {
      case NavStyle.bounce:
        {
          final hop = math.sin(math.pi * p); // 0 → 1 → 0 during the move
          const gap = 12.0;
          final bs = s * 0.88;
          return [
            Positioned(
              left: cx - bs / 2,
              top: -(bs + gap) - hop * 26,
              width: bs,
              height: bs,
              child: IgnorePointer(
                child: Transform.scale(
                  scaleX: 1 - 0.12 * hop,
                  scaleY: 1 + 0.18 * hop,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.85),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                      boxShadow: [
                        BoxShadow(color: accent.withValues(alpha: 0.6), blurRadius: 16),
                      ],
                    ),
                    child: Center(child: bubbleIcon()),
                  ),
                ),
              ),
            ),
            // landing dot under the selected label
            Positioned(
              left: cx - 1.5,
              bottom: 5,
              width: 3,
              height: 3,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cfg.activeColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ];
        }
      case NavStyle.floatingButton:
        return [
          Positioned(
            left: cx - s / 2,
            top: -s / 2 + 2,
            width: s,
            height: s,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(accent, Colors.white, 0.2)!,
                      accent.withValues(alpha: 0.9),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.55),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(child: bubbleIcon()),
              ),
            ),
          ),
        ];
      default:
        return const [];
    }
  }

  // ───────────────────────── items ─────────────────────────

  Widget _row(double itemW, double Function(int) t, double pos) {
    final iconHidden = cfg.style == NavStyle.bounce ||
        cfg.style == NavStyle.floatingButton;
    final rise = cfg.style == NavStyle.neonWave ? _waveBump * 0.7 : 0.0;

    return Positioned.fill(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            SizedBox(
              width: itemW,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (cfg.haptics && i != widget.currentIndex) {
                    HapticFeedback.selectionClick();
                  }
                  widget.onTap(i);
                },
                child: _itemContent(i, t(i), iconHidden: iconHidden, rise: rise),
              ),
            ),
        ],
      ),
    );
  }

  Widget _itemContent(int i, double sel,
      {required bool iconHidden, required double rise}) {
    final item = items[i];
    final color = Color.lerp(cfg.inactiveColor, cfg.activeColor, sel)!;

    final icon = Opacity(
      opacity: iconHidden ? (1 - sel) : 1,
      child: Transform.translate(
        offset: Offset(0, -rise * sel),
        child: _IconWithBadge(
          icon: sel > 0.5 ? (item.activeIcon ?? item.icon) : item.icon,
          size: cfg.iconSize,
          color: color,
          badge: item.badge,
        ),
      ),
    );

    if (cfg.labelMode == LabelMode.never) return Center(child: icon);

    final selectedOnly = cfg.labelMode == LabelMode.selectedOnly;
    final label = Opacity(
      opacity: selectedOnly ? sel : 1,
      child: Transform.translate(
        offset: Offset(0, -rise * sel * 0.5),
        child: Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: cfg.labelSize,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        icon,
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: selectedOnly ? sel : 1,
            child: Padding(padding: const EdgeInsets.only(top: 4), child: label),
          ),
        ),
      ],
    );
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

class _IconWithBadge extends StatelessWidget {
  const _IconWithBadge({
    super.key,
    required this.icon,
    required this.size,
    required this.color,
    this.badge = 0,
  });

  final IconData icon;
  final double size;
  final Color color;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final ic = Icon(icon, size: size, color: color);
    if (badge <= 0) return ic;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ic,
        Positioned(
          right: -6,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: const Color(0xFFFF4D6D),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              badge > 99 ? '99+' : '$badge',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── painters ─────────────────────────

Paint _fillPaint(Rect rect, Color color, Gradient? gradient) {
  final p = Paint()..isAntiAlias = true;
  if (gradient != null) {
    p.shader = gradient.createShader(rect);
  } else {
    p.color = color;
  }
  return p;
}

/// Bar with a circular cut-out (Floating Button style).
class _NotchPainter extends CustomPainter {
  _NotchPainter({
    required this.cx,
    required this.holeRadius,
    required this.radius,
    required this.color,
    required this.gradient,
    required this.border,
    required this.shadow,
  });

  final double cx, holeRadius, radius;
  final Color color, border;
  final Gradient? gradient;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final hole = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, 2), radius: holeRadius));
    final path = Path.combine(PathOperation.difference, base, hole);

    if (shadow) canvas.drawShadow(path, Colors.black.withValues(alpha: 0.6), 10, true);
    canvas.drawPath(path, _fillPaint(rect, color, gradient));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = border,
    );
  }

  @override
  bool shouldRepaint(_NotchPainter o) =>
      o.cx != cx ||
      o.holeRadius != holeRadius ||
      o.radius != radius ||
      o.color != color ||
      o.gradient != gradient ||
      o.border != border ||
      o.shadow != shadow;
}

/// Neon outlined bar with a smooth bump above the selected item.
class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.cx,
    required this.itemW,
    required this.radius,
    required this.fill,
    required this.gradient,
    required this.neon,
    required this.shadow,
    required this.bump,
  });

  final double cx, itemW, radius, bump;
  final Color fill, neon;
  final Gradient? gradient;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final r = math.min(radius, h / 2);
    final bw = math.min(itemW * 0.62, 46.0); // half-width of the wave

    // Keep the wave clear of the rounded corners; flatten it near the edges.
    final minC = r + bw * 0.35, maxC = w - r - bw * 0.35;
    final c = cx.clamp(minC, maxC);
    final flat = 1 - ((cx - c).abs() / (itemW * 0.5)).clamp(0.0, 0.75);
    final bh = bump * flat;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(c - bw, 0)
      ..cubicTo(c - bw * 0.45, 0, c - bw * 0.6, -bh, c, -bh)
      ..cubicTo(c + bw * 0.6, -bh, c + bw * 0.45, 0, c + bw, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..lineTo(0, r)
      ..arcToPoint(Offset(r, 0), radius: Radius.circular(r))
      ..close();

    final rect = Offset.zero & size;
    if (shadow) canvas.drawShadow(path, Colors.black.withValues(alpha: 0.6), 10, true);
    canvas.drawPath(path, _fillPaint(rect, fill, gradient));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = neon.withValues(alpha: 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = neon,
    );
  }

  @override
  bool shouldRepaint(_WavePainter o) =>
      o.cx != cx ||
      o.bump != bump ||
      o.radius != radius ||
      o.fill != fill ||
      o.gradient != gradient ||
      o.neon != neon ||
      o.shadow != shadow ||
      o.itemW != itemW;
}

/// Light cone falling from the top edge onto the selected item.
class _ConePainter extends CustomPainter {
  _ConePainter({required this.cx, required this.itemW, required this.color});

  final double cx, itemW;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final topHalf = itemW * 0.27;
    final botHalf = itemW * 0.52;
    final path = Path()
      ..moveTo(cx - topHalf, 0)
      ..lineTo(cx + topHalf, 0)
      ..lineTo(cx + botHalf, size.height)
      ..lineTo(cx - botHalf, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.85),
            color.withValues(alpha: 0.25),
          ],
        ).createShader(Offset.zero & size),
    );

    final line = Rect.fromLTWH(cx - topHalf, 0, topHalf * 2, 3);
    canvas.drawRect(
      line,
      Paint()
        ..color = Color.lerp(color, Colors.white, 0.5)!.withValues(alpha: 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawRect(
      Rect.fromLTWH(cx - topHalf, 0, topHalf * 2, 2),
      Paint()..color = Color.lerp(color, Colors.white, 0.6)!,
    );
  }

  @override
  bool shouldRepaint(_ConePainter o) =>
      o.cx != cx || o.itemW != itemW || o.color != color;
}
