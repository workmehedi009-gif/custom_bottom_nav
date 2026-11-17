import 'dart:math' as math;

import 'package:flutter/material.dart';


/// Success animation, matching the reference:
///  1. digit tiles flip over (staggered) to reveal pieces of a ring+check image,
///  2. the pieces (a 3x2 sliding puzzle with one empty slot) slide into place,
///  3. the missing piece pops in, seams close and everything glows green.
class SuccessPuzzle extends StatelessWidget {
  const SuccessPuzzle({super.key, required this.t, required this.digits});

  /// 0..1 overall progress.
  final double t;
  final String digits;

  /// Slot (0..5) holding each tile (0..5), per solving step. Tile 5 is the
  /// "empty" one. Built by scrambling a solved board with a blank-walk and
  /// then walking the blank back.
  static final List<List<int>> _steps = _buildSteps();

  static List<List<int>> _buildSteps() {
    // slotOf[tile] = slot
    var slotOf = [0, 1, 2, 3, 4, 5];
    int blank = 5;
    void moveBlankTo(int target) {
      final tile = slotOf.indexOf(target);
      slotOf = [...slotOf];
      slotOf[tile] = blank;
      slotOf[5] = target;
      blank = target;
    }

    const scramble = [4, 3, 0, 1, 2];
    for (final s in scramble) {
      moveBlankTo(s);
    }
    final steps = <List<int>>[List.of(slotOf)];
    for (final s in const [1, 0, 3, 4, 5]) {
      moveBlankTo(s);
      steps.add(List.of(slotOf));
    }
    return steps; // 6 states, last one solved
  }

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _Painter(t, digits), size: Size.infinite);
}

class _Painter extends CustomPainter {
  _Painter(this.t, this.digits);
  final double t;
  final String digits;

  static const _flipEnd = 0.20;
  static const _solveEnd = 0.68;
  static const _popEnd = 0.76;
  static const _green = Color(0xFF3DDC97);

  double _ease(double v, [Curve c = Curves.easeInOutCubic]) =>
      c.transform(v.clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // phases
    final solveP = ((t - _flipEnd) / (_solveEnd - _flipEnd)).clamp(0.0, 1.0);
    final step = solveP * 5; // 0..5
    final merge = _ease((t - _popEnd) / (1 - _popEnd), Curves.easeInOut);
    final pop = _ease((t - _solveEnd) / (_popEnd - _solveEnd), Curves.easeOutBack);
    final gap = 10.0 * (1 - merge);
    final sw = (w - 2 * gap) / 3;
    final sh = (h - gap) / 2;

    Rect slotRect(num s) {
      final col = s % 3, row = (s ~/ 3);
      return Rect.fromLTWH(col * (sw + gap), row * (sh + gap), sw, sh);
    }

    final panel = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h), const Radius.circular(16));

    // green glow under the merged panel
    if (merge > 0) {
      canvas.drawRRect(
          panel.inflate(2),
          Paint()
            ..color = _green.withValues(alpha: 0.55 * merge)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 18 * merge + 1));
    }

    canvas.save();
    if (merge > 0) canvas.clipRRect(panel);

    final tileColorTop = Color.lerp(const Color(0xFF3A3568), const Color(0xFF23564F), merge)!;
    final tileColorBot = Color.lerp(const Color(0xFF2B2752), tileColorTop, merge)!;
    final imgColor = Color.lerp(const Color(0xFF8D7BEF), _green, merge)!;
    final radius = 14.0 * (1 - merge);

    for (var tile = 0; tile < 6; tile++) {
      // flip progress for this tile (staggered)
      final delay = tile * 0.018;
      final flipT = ((t - delay) / (_flipEnd - 0.06)).clamp(0.0, 1.0);
      final fl = _ease(flipT, Curves.easeInOut);

      // position
      Rect rect;
      if (t < _flipEnd) {
        rect = slotRect(tile);
      } else {
        final a = SuccessPuzzle._steps[step.floor().clamp(0, 5)][tile];
        final b = SuccessPuzzle._steps[math.min(step.floor() + 1, 5)][tile];
        final frac = _ease(step - step.floor());
        rect = Rect.lerp(slotRect(a), slotRect(b), step >= 5 ? 1 : frac)!;
      }

      final isBlank = tile == 5;
      double opacity = 1;
      double scale = 1;
      if (isBlank) {
        if (t < _flipEnd) {
          opacity = fl < 0.5 ? 1 : 1 - (fl - 0.5) * 2;
        } else if (t < _solveEnd) {
          opacity = 0;
        } else {
          opacity = pop.clamp(0.0, 1.0);
          scale = 0.6 + 0.4 * pop;
        }
        if (opacity <= 0) continue;
      }

      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      final cosA = math.cos(fl * math.pi).abs();
      canvas.scale(math.max(cosA, 0.001) * scale, scale);
      canvas.translate(-rect.width / 2, -rect.height / 2);
      final local = Offset.zero & rect.size;
      final rr = RRect.fromRectAndRadius(local, Radius.circular(radius));

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tileColorTop, tileColorBot],
        ).createShader(local);
      if (opacity < 1) canvas.saveLayer(local.inflate(4), Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
      canvas.drawRRect(rr, paint);
      if (merge < 1) {
        canvas.drawRRect(
            rr.deflate(0.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..color = Colors.white.withValues(alpha: 0.06 * (1 - merge)));
      }

      if (fl < 0.5) {
        // digit face
        final tp = TextPainter(
          text: TextSpan(
              text: tile < digits.length ? digits[tile] : '',
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, local.center - Offset(tp.width / 2, tp.height / 2));
      } else {
        // picture face: this tile's home region of the full image
        canvas.save();
        canvas.clipRRect(rr);
        final homeW = w / 3, homeH = h / 2;
        final hc = tile % 3, hr = tile ~/ 3;
        canvas.scale(rect.width / homeW, rect.height / homeH);
        canvas.translate(-hc * homeW, -hr * homeH);
        _paintImage(canvas, Size(w, h), imgColor);
        canvas.restore();
      }
      if (opacity < 1) canvas.restore();
      canvas.restore();
    }
    canvas.restore();

    if (merge > 0) {
      canvas.drawRRect(
          panel.deflate(0.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = _green.withValues(alpha: 0.35 * merge));
    }
  }

  /// Ring + chevron-check spanning the full 3x2 area.
  void _paintImage(Canvas canvas, Size s, Color color) {
    final c = s.center(Offset.zero);
    final r = s.height * 0.40;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.height * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawCircle(c, r, p);
    final path = Path()
      ..moveTo(c.dx - r * 0.45, c.dy + r * 0.02)
      ..lineTo(c.dx - r * 0.12, c.dy + r * 0.36)
      ..lineTo(c.dx + r * 0.48, c.dy - r * 0.34);
    canvas.drawPath(path, p..strokeWidth = s.height * 0.075);
  }

  @override
  bool shouldRepaint(_Painter old) => old.t != t || old.digits != digits;
}

