import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../data.dart';

class Pal {
  final bool dark;
  Pal(this.dark);
  static Pal of(BuildContext c) => Pal(Theme.of(c).brightness == Brightness.dark);
  Color get text => dark ? Colors.white : const Color(0xFF1B1840);
  Color get sub => dark ? const Color(0x99FFFFFF) : const Color(0x991B1840);
  Color get glass => dark ? const Color(0x1AFFFFFF) : const Color(0xB3FFFFFF);
  Color get glassBorder => dark ? const Color(0x22FFFFFF) : const Color(0xFFFFFFFF);
  Color get accent => const Color(0xFFFFC857);
  List<Color> get bg => dark
      ? const [Color(0xFF0B0A2A), Color(0xFF241552), Color(0xFF0A1236)]
      : const [Color(0xFFEAF1FF), Color(0xFFFFE3F1), Color(0xFFFFF0DC)];
}

class Starfield extends StatefulWidget {
  const Starfield({super.key});
  @override
  State<Starfield> createState() => _StarfieldState();
}

class _StarfieldState extends State<Starfield> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
  final rnd = math.Random(7);
  late final stars = List.generate(140, (_) => [rnd.nextDouble(), rnd.nextDouble(), rnd.nextDouble() * 1.4 + .3, rnd.nextDouble() * 6.28]);
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: p.bg))),
      AnimatedBuilder(animation: c, builder: (_, __) => CustomPaint(painter: _StarPainter(stars, c.value, p.dark))),
      Positioned(right: -120, bottom: -140, child: _glow(const Color(0xFFFF9A5C), 380, p.dark ? .55 : .35)),
      Positioned(left: -140, top: -120, child: _glow(const Color(0xFF7C4DFF), 340, p.dark ? .35 : .2)),
    ]);
  }
  Widget _glow(Color c, double s, double o) => IgnorePointer(
      child: Container(width: s, height: s, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [c.withValues(alpha: o), c.withValues(alpha: 0)]))));
}

class _StarPainter extends CustomPainter {
  final List<List<double>> s; final double t; final bool dark;
  _StarPainter(this.s, this.t, this.dark);
  @override
  void paint(Canvas canvas, Size size) {
    if (!dark) return;
    for (final st in s) {
      final tw = .35 + .65 * (.5 + .5 * math.sin(t * 6.28 + st[3]));
      canvas.drawCircle(Offset(st[0] * size.width, st[1] * size.height), st[2], Paint()..color = Colors.white.withValues(alpha: tw * .8));
    }
    // shooting star
    final k = (t * 1.0) % 1.0;
    if (k < .25) {
      final f = k / .25;
      final a = Offset(size.width * (.2 + .5 * f), size.height * (.15 + .4 * f));
      canvas.drawLine(a, a - const Offset(40, 22), Paint()..shader = const LinearGradient(colors: [Colors.white, Colors.transparent]).createShader(Rect.fromPoints(a, a - const Offset(40, 22)))..strokeWidth = 2);
    }
  }
  @override
  bool shouldRepaint(_StarPainter o) => true;
}

class Glass extends StatelessWidget {
  final Widget child; final EdgeInsets padding; final double radius; final VoidCallback? onTap; final Color? tint;
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.radius = 22, this.onTap, this.tint});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Material(
          color: tint ?? p.glass,
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), border: Border.all(color: p.glassBorder)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class Heading extends StatelessWidget {
  final String text; final String? sub; final Widget? trailing;
  const Heading(this.text, {super.key, this.sub, this.trailing});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text, style: TextStyle(color: p.text, fontWeight: FontWeight.w700, fontSize: 15)),
        if (sub != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(sub!, style: TextStyle(color: p.sub, fontSize: 12))),
      ])),
      if (trailing != null) trailing!,
    ]);
  }
}

class Ring extends StatelessWidget {
  final double value, size; final Color color; final Widget? child; final double stroke;
  const Ring({super.key, required this.value, required this.size, required this.color, this.child, this.stroke = 10});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value), duration: const Duration(milliseconds: 900), curve: Curves.easeOutCubic,
      builder: (_, v, __) => SizedBox(width: size, height: size, child: CustomPaint(painter: _RingPainter(v, color, stroke, p.dark), child: Center(child: child))),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v; final Color c; final double w; final bool dark;
  _RingPainter(this.v, this.c, this.w, this.dark);
  @override
  void paint(Canvas canvas, Size s) {
    final r = Rect.fromLTWH(w / 2, w / 2, s.width - w, s.height - w);
    canvas.drawArc(r, 0, 6.283, false, Paint()..style = PaintingStyle.stroke..strokeWidth = w..color = (dark ? Colors.white : Colors.black).withValues(alpha: .08));
    canvas.drawArc(r, -math.pi / 2, 6.283 * v, false, Paint()..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round
      ..shader = SweepGradient(startAngle: -math.pi / 2, endAngle: 3 * math.pi / 2, colors: [c, c.withValues(alpha: .4), c], transform: const GradientRotation(0)).createShader(r));
  }
  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.c != c;
}

/// A planet with orbiting moons. [lit] of [moons] are lit.
class Planet extends StatefulWidget {
  final Color color; final double size; final int moons, lit; final bool ring, selected;
  const Planet({super.key, required this.color, required this.size, this.moons = 4, this.lit = 2, this.ring = false, this.selected = false});
  @override
  State<Planet> createState() => _PlanetState();
}

class _PlanetState extends State<Planet> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final s = widget.size, box = s * 2.4;
    return SizedBox(width: box, height: box, child: AnimatedBuilder(animation: c, builder: (_, __) {
      return CustomPaint(painter: _PlanetPainter(widget.color, s, widget.moons, widget.lit, widget.ring, widget.selected, c.value));
    }));
  }
}

class _PlanetPainter extends CustomPainter {
  final Color col; final double s, t; final int moons, lit; final bool ring, sel;
  _PlanetPainter(this.col, this.s, this.moons, this.lit, this.ring, this.sel, this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = s / 2;
    canvas.drawCircle(c, r * (sel ? 2.1 : 1.7), Paint()..shader = RadialGradient(colors: [col.withValues(alpha: sel ? .55 : .28), col.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: c, radius: r * 2.1)));
    if (ring) {
      canvas.drawOval(Rect.fromCenter(center: c, width: s * 1.9, height: s * .6), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Colors.white.withValues(alpha: .5));
    }
    canvas.drawCircle(c, r, Paint()..shader = RadialGradient(center: const Alignment(-.4, -.45), radius: 1.0, colors: [Color.lerp(col, Colors.white, .6)!, col, Color.lerp(col, Colors.black, .45)!], stops: const [0, .5, 1]).createShader(Rect.fromCircle(center: c, radius: r)));
    for (int i = 0; i < moons; i++) {
      final a = t * 6.283 * (i.isEven ? 1 : -1) * (1 + i * .15) + i * 6.283 / moons;
      final rad = r * (1.35 + (i % 3) * .28);
      final p = c + Offset(math.cos(a) * rad, math.sin(a) * rad * .7);
      final on = i < lit;
      canvas.drawCircle(p, on ? 3.2 : 2.6, Paint()..color = on ? Colors.white : col.withValues(alpha: .45));
      if (on) canvas.drawCircle(p, 6, Paint()..color = col.withValues(alpha: .35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
  }
  @override
  bool shouldRepaint(_PlanetPainter o) => true;
}

class Avatar extends StatelessWidget {
  final String name; final double size;
  const Avatar(this.name, {super.key, this.size = 24});
  @override
  Widget build(BuildContext context) {
    final i = people.indexOf(name);
    final c = i < 0 ? Colors.grey : peopleColors[i];
    return Container(width: size, height: size, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: c),
        child: Text(name.substring(0, 2).toUpperCase(), style: TextStyle(fontSize: size * .38, fontWeight: FontWeight.w700, color: Colors.black87)));
  }
}

class GoldButton extends StatelessWidget {
  final String label; final IconData? icon; final VoidCallback? onTap;
  const GoldButton(this.label, {super.key, this.icon, this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(40), onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), gradient: const LinearGradient(colors: [Color(0xFFFFE08A), Color(0xFFF7B84B)]), boxShadow: [BoxShadow(color: const Color(0xFFF7B84B).withValues(alpha: .35), blurRadius: 18)]),
            child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
              if (icon != null) ...[Icon(icon, size: 16, color: Colors.black87), const SizedBox(width: 6)],
              Text(label, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700, fontSize: 13)),
            ]),
          ),
        ),
      );
}
