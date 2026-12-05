import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'dimple_physics.dart';
import 'dimple_simulation.dart';
import 'dimple_style.dart';

/// Builds the bar outline. The top edge is sampled every pixel from the
/// rounded corners, the spring-driven dip and the ripples, which is the
/// Flutter equivalent of the reference's "one SVG path rebuilt every frame".
Path buildBarPath(Size size, DimpleSimulation sim, DimpleStyle style) {
  final w = size.width;
  final h = size.height;
  final r = math.min(style.cornerRadius, h / 2);
  final rb = math.min(style.effectiveBottomCornerRadius, h / 2);
  final top = style.barTop;
  final halfWidth = style.dipHalfWidth;
  final depth = sim.dipDepth;
  final cx = sim.dropX;

  double corner(double x) {
    if (x < r) {
      final dx = r - x;
      return r - math.sqrt(math.max(0, r * r - dx * dx));
    }
    if (x > w - r) {
      final dx = x - (w - r);
      return r - math.sqrt(math.max(0, r * r - dx * dx));
    }
    return 0;
  }

  // Raised-cosine bell: rounded bottom, soft shoulders.
  double dip(double x) => depth * dipShape((x - cx).abs(), halfWidth);

  double taper(double x) =>
      smoothstep(r * .6, r + 18, x) * smoothstep(w - r * .6, w - r - 18, x);

  double edge(double x) =>
      top +
      math.max(corner(x), dip(x)) +
      rippleAt(x, sim.now, sim.ripples, sim.physics.ripple) * taper(x);

  final path = Path()..moveTo(0, edge(0));
  // Finer sampling where the corner curve is steep.
  var x = 0.0;
  while (x < w) {
    final steep = x < r || x > w - r;
    x = math.min(w, x + (steep ? .5 : 1.5));
    path.lineTo(x, edge(x));
  }
  final bottom = top + h;
  path
    ..lineTo(w, bottom - rb)
    ..arcToPoint(Offset(w - rb, bottom), radius: Radius.circular(rb))
    ..lineTo(rb, bottom)
    ..arcToPoint(Offset(0, bottom - rb), radius: Radius.circular(rb))
    ..close();
  return path;
}

class DimpleBarPainter extends CustomPainter {
  DimpleBarPainter({
    required this.sim,
    required this.style,
    required this.physics,
  }) : super(repaint: sim);

  final DimpleSimulation sim;
  final DimpleStyle style;
  final DimplePhysics physics;

  @override
  void paint(Canvas canvas, Size size) {
    final barSize = Size(size.width, style.barHeight);
    final path = buildBarPath(barSize, sim, style);
    final tint = Color(sim.tint);
    final top = style.barTop;
    final bounds = Rect.fromLTWH(0, top, size.width, style.barHeight);

    // Soft drop shadow under the bar.
    if (style.shadow.a > 0) {
      canvas.drawPath(
        path.shift(style.shadowOffset),
        Paint()
          ..color = style.shadow
          ..maskFilter = style.shadowBlur > 0
              ? MaskFilter.blur(BlurStyle.normal, style.shadowBlur)
              : null,
      );
    }

    // Body.
    canvas.drawPath(
      path,
      Paint()
        ..shader =
            style.barGradient?.createShader(bounds) ??
            ui.Gradient.linear(bounds.topCenter, bounds.bottomCenter, [
              style.barTopColor,
              style.barBottomColor,
            ]),
    );

    // Everything below is clipped to the same path.
    canvas.save();
    canvas.clipPath(path);

    // Tinted light pooling in the dip.
    final glowCenter = Offset(sim.dropX, top + sim.dipDepth);
    final glowR = style.innerGlowRadius;
    if (style.innerGlow > 0 && glowR > 0) {
      canvas.drawCircle(
        glowCenter,
        glowR,
        Paint()
          ..shader = ui.Gradient.radial(glowCenter, glowR, [
            tint.withValues(alpha: style.innerGlow.clamp(0.0, 1.0)),
            tint.withValues(alpha: 0),
          ]),
      );
    }

    // Inner rim light along the top edge.
    if (style.rimWidth > 0 && style.rim.a > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = style.rimWidth
          ..shader = ui.Gradient.linear(
            bounds.topCenter,
            bounds.topCenter + Offset(0, math.max(1, style.rimFade)),
            [style.rim, style.rim.withValues(alpha: 0)],
          ),
      );
    }
    canvas.restore();

    // Hairline outline.
    if (style.outlineWidth > 0 && style.outline.a > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = style.outlineWidth
          ..color = style.outline,
      );
    }
  }

  @override
  bool shouldRepaint(DimpleBarPainter old) =>
      old.style != style || old.physics != physics;
}

/// The glossy coloured drop. Every layer is driven by [DimpleStyle].
class DropPainter extends CustomPainter {
  DropPainter({required this.color, required this.style});

  final Color color;
  final DimpleStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    if (r <= 0) return;

    // Outer glow.
    if (style.dropGlow > 0) {
      canvas.drawCircle(
        c,
        r * 1.05,
        Paint()
          ..color = color.withValues(alpha: style.dropGlow.clamp(0.0, 1.0))
          ..maskFilter = style.dropGlowSpread > 0
              ? MaskFilter.blur(BlurStyle.normal, r * style.dropGlowSpread)
              : null,
      );
    }

    if (!style.dropGloss) {
      canvas.drawCircle(c, r, Paint()..color = color);
      return;
    }

    final hsl = HSLColor.fromColor(color);
    final light = hsl
        .withLightness((hsl.lightness + .22).clamp(0.0, 1.0))
        .toColor();
    final deep = hsl
        .withLightness((hsl.lightness - .16).clamp(0.0, 1.0))
        .withSaturation((hsl.saturation + .05).clamp(0.0, 1.0))
        .toColor();

    // Body with off-centre light source.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          c + Offset(-r * .35, -r * .45),
          r * 1.55,
          [light, color, deep],
          [0, .5, 1],
        ),
    );

    // Bottom inner shade – gives the "liquid" thickness.
    if (style.dropShade > 0) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            c + Offset(0, -r * .25),
            r * 1.2,
            [
              Colors.transparent,
              Colors.black.withValues(alpha: style.dropShade.clamp(0.0, 1.0)),
            ],
            [.7, 1],
          ),
      );
    }

    // Specular highlight.
    if (style.dropHighlight > 0) {
      final hl = Rect.fromCenter(
        center: c + Offset(-r * .32, -r * .5),
        width: r * .78,
        height: r * .42,
      );
      canvas.drawOval(
        hl,
        Paint()
          ..shader = ui.Gradient.linear(hl.topCenter, hl.bottomCenter, [
            Colors.white.withValues(alpha: style.dropHighlight.clamp(0.0, 1.0)),
            Colors.white.withValues(alpha: 0),
          ])
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .05),
      );
    }

    // Rim reflection at the bottom.
    if (style.dropRimLight > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * .86),
        math.pi * .2,
        math.pi * .6,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .1
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(
            alpha: style.dropRimLight.clamp(0.0, 1.0),
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .06),
      );
    }
  }

  @override
  bool shouldRepaint(DropPainter old) =>
      old.color != color || old.style != style;
}
