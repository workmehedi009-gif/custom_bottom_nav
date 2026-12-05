import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'dimple_physics.dart';

/// Holds every moving part of the tab bar and advances it once per frame.
///
/// The ticker only runs while something is moving; once the drop has
/// landed, the springs are at rest and the ripples have died out, it stops.
class DimpleSimulation extends ChangeNotifier {
  DimpleSimulation({
    required TickerProvider vsync,
    required int index,
    required this.tints,
    DimplePhysics physics = DimplePhysics.standard,
  }) : _index = index,
       _fromIndex = index,
       _physics = physics,
       lift = Spring(physics.lift),
       cup = Spring(physics.cup, 1), // 1 = full-depth dip
       squish = Spring(physics.squish) {
    _fromTint = tints[index];
    _ticker = vsync.createTicker(_onTick);
  }

  late final Ticker _ticker;
  List<int> tints; // ARGB values; kept as ints so lerping stays cheap.

  // ---- geometry (set by the layout) ----
  double _width = 0;
  int _count = 1;

  // ---- discrete state ----
  int _index;
  int _fromIndex;
  late int _fromTint;
  bool reduceMotion = false;
  bool haptics = true;

  DimplePhysics _physics;
  DimplePhysics get physics => _physics;

  /// Swap the tuning; takes effect on the next frame, even mid-hop.
  set physics(DimplePhysics p) {
    if (p == _physics) return;
    _physics = p;
    lift.spec = p.lift;
    cup.spec = p.cup;
    squish.spec = p.squish;
    if (_hopping) {
      final distance = (_toX - _fromX).abs();
      _arc = hopArc(distance, p);
      _hopDuration = p.hopDuration(distance);
      lift.target = _progress > p.descendAt ? 0 : p.liftHeight;
      cup.target = p.takeoffCupDepth;
    }
    _start();
  }

  // ---- hop ----
  bool _hopping = false;
  double _hopT = 0; // seconds since take-off
  double _hopDuration = .3;
  double _fromX = 0;
  double _toX = 0;
  double _arc = 0;
  double _progress = 1; // 0..1 across the current hop

  // ---- continuous state ----
  double dropX = 0;
  final Spring lift;
  final Spring cup;
  final Spring squish;
  final List<Ripple> ripples = [];

  double _clock = 0;
  Duration _last = Duration.zero;

  // ------------------------------------------------------------------ API

  int get index => _index;
  int get fromIndex => _fromIndex;
  double get now => _clock;

  /// 0 → 1 across the current hop (1 when idle).
  double get progress => _progress;

  /// Height the drop is currently above its resting spot.
  double get dropRise =>
      lift.value + (_hopping ? _arc * math.sin(math.pi * _progress) : 0);

  double get dipDepth => _physics.restDepth * cup.value;

  /// Tint blended along the hop.
  int get tint {
    final t = easeInOutSine(_progress);
    return _lerpArgb(_fromTint, tints[_index], t);
  }

  double centerOf(int i) => (i + .5) * _width / _count;

  void layout(double width, int count) {
    final changed = width != _width || count != _count;
    _width = width;
    _count = count;
    // Called during build, so don't notify; the caller is already rebuilding.
    if (changed && !_hopping) dropX = centerOf(_index);
    if (changed && _hopping) _toX = centerOf(_index);
  }

  /// Jump to [i] without animating (also used when the item list changes).
  void reset(int i) {
    _ticker.stop();
    _fromIndex = i;
    _fromTint = tints[i];
    _index = i;
    _hopping = false;
    _progress = 1;
    dropX = centerOf(i);
    lift.snap(0);
    cup.snap(1);
    squish.snap(0);
    ripples.clear();
    notifyListeners();
  }

  void select(int i) {
    if (i == _index) return;

    if (reduceMotion || _width == 0) {
      _fromIndex = i;
      _fromTint = tints[i];
      _index = i;
      _hopping = false;
      _progress = 1;
      dropX = centerOf(i);
      lift.snap(0);
      cup.snap(1);
      squish.snap(0);
      ripples.clear();
      notifyListeners();
      return;
    }

    // Start from wherever the drop currently is (it may be mid-flight).
    _fromTint = tint;
    _fromIndex = _hopping ? _nearestIndex(dropX, exclude: i) : _index;
    _index = i;
    _fromX = dropX;
    _toX = centerOf(i);
    final distance = (_toX - _fromX).abs();
    _arc = hopArc(distance, _physics);
    _hopDuration = _physics.hopDuration(distance);
    _hopT = 0;
    _progress = 0;
    _hopping = true;

    // Take-off: drop springs up, dip relaxes, a quick stretch, a small ripple.
    final p = _physics;
    lift.target = p.liftHeight;
    cup.target = p.takeoffCupDepth;
    squish.velocity -= p.takeoffStretch;
    if (p.takeoffRipple > 0) {
      ripples.add(
        Ripple(origin: _fromX, strength: p.takeoffRipple, born: _clock),
      );
    }
    if (haptics) HapticFeedback.selectionClick();

    _start();
  }

  // --------------------------------------------------------------- ticking

  void _start() {
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    var dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (dt <= 0) return;
    dt = math.min(dt, 1 / 20); // don't explode after a stall
    _clock += dt;

    if (_hopping) {
      _hopT += dt;
      _progress = (_hopT / _hopDuration).clamp(0.0, 1.0);
      dropX = _fromX + (_toX - _fromX) * easeInOutSine(_progress);
      if (_progress > _physics.descendAt) lift.target = 0;
      if (_progress >= 1) _land();
    }

    lift.step(dt);
    cup.step(dt);
    squish.step(dt);
    ripples.removeWhere((r) => _clock - r.born > _physics.ripple.life);

    notifyListeners();

    if (!_hopping &&
        ripples.isEmpty &&
        lift.isAtRest &&
        cup.isAtRest &&
        squish.isAtRest) {
      lift.snap(lift.target);
      cup.snap(cup.target);
      squish.snap(0);
      _ticker.stop();
    }
  }

  void _land() {
    _hopping = false;
    _progress = 1;
    _fromIndex = _index;
    _fromTint = tints[_index];
    dropX = _toX;

    // Impact: dip cups hard and wobbles, the drop squashes, ripple spreads.
    final p = _physics;
    cup.target = 1;
    cup.velocity += p.landingCupKick;
    squish.velocity += p.landingSquash;
    lift.target = 0;
    lift.velocity -= p.landingDrop;
    if (p.landingRipple > 0) {
      ripples.add(
        Ripple(origin: _toX, strength: p.landingRipple, born: _clock),
      );
    }
    if (haptics) HapticFeedback.lightImpact();
  }

  int _nearestIndex(double x, {required int exclude}) {
    var best = 0;
    var bestD = double.infinity;
    for (var i = 0; i < _count; i++) {
      final d = (centerOf(i) - x).abs();
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    return best == exclude ? _fromIndex : best;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @visibleForTesting
  bool get isTicking => _ticker.isActive;
}

int _lerpArgb(int a, int b, double t) {
  int ch(int shift) {
    final ca = (a >> shift) & 0xff;
    final cb = (b >> shift) & 0xff;
    return (ca + (cb - ca) * t).round() & 0xff;
  }

  return (ch(24) << 24) | (ch(16) << 16) | (ch(8) << 8) | ch(0);
}
