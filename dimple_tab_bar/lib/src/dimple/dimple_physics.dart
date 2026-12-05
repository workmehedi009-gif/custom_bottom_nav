import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Every motion parameter of [DimpleTabBar]. All values can be changed at
/// any time, including mid-animation; the running simulation picks them up
/// on the next frame.
///
/// Springs are written as `[stiffness, dampingRatio]` (mass = 1).
@immutable
class DimplePhysics {
  const DimplePhysics({
    this.lift = const SpringSpec(260, .62),
    this.cup = const SpringSpec(320, .28),
    this.squish = const SpringSpec(480, .34),
    this.hopBase = 12,
    this.hopPerPx = .08,
    this.hopMax = 26,
    this.hopDurationBase = .26,
    this.hopDurationPerPx = .0005,
    this.hopDurationMin = .28,
    this.hopDurationMax = .5,
    this.descendAt = .55,
    this.restDepth = 26,
    this.liftHeight = 14,
    this.squashAmount = .28,
    this.takeoffCupDepth = .3,
    this.takeoffStretch = 6,
    this.takeoffRipple = .45,
    this.landingCupKick = 6,
    this.landingSquash = 9,
    this.landingDrop = 40,
    this.landingRipple = 1,
    this.ripple = const RippleSpec(),
  });

  /// The reference tuning.
  static const standard = DimplePhysics();

  /// Looser springs, bigger hop and stronger ripples.
  static const bouncy = DimplePhysics(
    lift: SpringSpec(220, .45),
    cup: SpringSpec(260, .18),
    squish: SpringSpec(420, .22),
    hopBase: 18,
    hopMax: 38,
    liftHeight: 20,
    squashAmount: .36,
    landingSquash: 12,
    ripple: RippleSpec(max: 4.6, decay: 2.4, life: 1.6),
  );

  /// Well damped, no wobble.
  static const smooth = DimplePhysics(
    lift: SpringSpec(240, .9),
    cup: SpringSpec(300, .8),
    squish: SpringSpec(420, .85),
    hopBase: 8,
    hopMax: 18,
    hopDurationMin: .34,
    hopDurationMax: .6,
    squashAmount: .18,
    ripple: RippleSpec(max: 1.6, decay: 4.5),
  );

  /// Fast and tight.
  static const snappy = DimplePhysics(
    lift: SpringSpec(520, .7),
    cup: SpringSpec(600, .4),
    squish: SpringSpec(800, .45),
    hopBase: 8,
    hopMax: 16,
    hopDurationBase: .16,
    hopDurationMin: .18,
    hopDurationMax: .3,
    liftHeight: 10,
    ripple: RippleSpec(speed: 700, max: 2.4, life: .9),
  );

  /// Vertical lift of the drop out of its dip.
  final SpringSpec lift;

  /// Depth of the dip ("cup") in the bar's top edge.
  final SpringSpec cup;

  /// Squash & stretch of the drop.
  final SpringSpec squish;

  /// Hop arc: `min(hopMax, hopBase + hopPerPx * distance)` logical pixels.
  final double hopBase;
  final double hopPerPx;
  final double hopMax;

  /// Hop duration in seconds:
  /// `clamp(hopDurationBase + hopDurationPerPx * distance, min, max)`.
  final double hopDurationBase;
  final double hopDurationPerPx;
  final double hopDurationMin;
  final double hopDurationMax;

  /// Hop progress (0..1) at which the drop starts settling back down.
  final double descendAt;

  /// Dip depth at rest, in logical px.
  final double restDepth;

  /// Extra height the drop springs up on take-off, in logical px.
  final double liftHeight;

  /// How much the drop widens/flattens per unit of squish.
  final double squashAmount;

  /// Dip depth (fraction of [restDepth]) while the drop is airborne.
  final double takeoffCupDepth;

  /// Velocity kicks applied at take-off and landing.
  final double takeoffStretch;
  final double takeoffRipple;
  final double landingCupKick;
  final double landingSquash;
  final double landingDrop;
  final double landingRipple;

  /// Ripple travelling along the top edge.
  final RippleSpec ripple;

  double hopDuration(double distance) =>
      (hopDurationBase + distance * hopDurationPerPx).clamp(
        hopDurationMin,
        math.max(hopDurationMin, hopDurationMax),
      );

  DimplePhysics copyWith({
    SpringSpec? lift,
    SpringSpec? cup,
    SpringSpec? squish,
    double? hopBase,
    double? hopPerPx,
    double? hopMax,
    double? hopDurationBase,
    double? hopDurationPerPx,
    double? hopDurationMin,
    double? hopDurationMax,
    double? descendAt,
    double? restDepth,
    double? liftHeight,
    double? squashAmount,
    double? takeoffCupDepth,
    double? takeoffStretch,
    double? takeoffRipple,
    double? landingCupKick,
    double? landingSquash,
    double? landingDrop,
    double? landingRipple,
    RippleSpec? ripple,
  }) => DimplePhysics(
    lift: lift ?? this.lift,
    cup: cup ?? this.cup,
    squish: squish ?? this.squish,
    hopBase: hopBase ?? this.hopBase,
    hopPerPx: hopPerPx ?? this.hopPerPx,
    hopMax: hopMax ?? this.hopMax,
    hopDurationBase: hopDurationBase ?? this.hopDurationBase,
    hopDurationPerPx: hopDurationPerPx ?? this.hopDurationPerPx,
    hopDurationMin: hopDurationMin ?? this.hopDurationMin,
    hopDurationMax: hopDurationMax ?? this.hopDurationMax,
    descendAt: descendAt ?? this.descendAt,
    restDepth: restDepth ?? this.restDepth,
    liftHeight: liftHeight ?? this.liftHeight,
    squashAmount: squashAmount ?? this.squashAmount,
    takeoffCupDepth: takeoffCupDepth ?? this.takeoffCupDepth,
    takeoffStretch: takeoffStretch ?? this.takeoffStretch,
    takeoffRipple: takeoffRipple ?? this.takeoffRipple,
    landingCupKick: landingCupKick ?? this.landingCupKick,
    landingSquash: landingSquash ?? this.landingSquash,
    landingDrop: landingDrop ?? this.landingDrop,
    landingRipple: landingRipple ?? this.landingRipple,
    ripple: ripple ?? this.ripple,
  );

  List<Object> get _props => [
    lift,
    cup,
    squish,
    hopBase,
    hopPerPx,
    hopMax,
    hopDurationBase,
    hopDurationPerPx,
    hopDurationMin,
    hopDurationMax,
    descendAt,
    restDepth,
    liftHeight,
    squashAmount,
    takeoffCupDepth,
    takeoffStretch,
    takeoffRipple,
    landingCupKick,
    landingSquash,
    landingDrop,
    landingRipple,
    ripple,
  ];

  @override
  bool operator ==(Object other) =>
      other is DimplePhysics && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}

@immutable
class SpringSpec {
  const SpringSpec(this.stiffness, this.dampingRatio);
  final double stiffness;
  final double dampingRatio;

  double get damping => 2 * dampingRatio * math.sqrt(stiffness);

  SpringSpec copyWith({double? stiffness, double? dampingRatio}) => SpringSpec(
    stiffness ?? this.stiffness,
    dampingRatio ?? this.dampingRatio,
  );

  @override
  bool operator ==(Object other) =>
      other is SpringSpec &&
      other.stiffness == stiffness &&
      other.dampingRatio == dampingRatio;

  @override
  int get hashCode => Object.hash(stiffness, dampingRatio);
}

@immutable
class RippleSpec {
  const RippleSpec({
    this.speed = 520,
    this.wave = .11,
    this.decay = 3.2,
    this.reach = 240,
    this.life = 1.2,
    this.max = 3.2,
  });

  /// Turns ripples off.
  static const none = RippleSpec(max: 0, life: 0);

  /// Wave-front speed in px/s.
  final double speed;

  /// Wave number in rad/px (wavelength = 2π / wave).
  final double wave;

  /// Exponential decay over time (1/s).
  final double decay;

  /// Spatial fall-off distance in px.
  final double reach;

  /// Lifetime in seconds.
  final double life;

  /// Max summed displacement in px.
  final double max;

  RippleSpec copyWith({
    double? speed,
    double? wave,
    double? decay,
    double? reach,
    double? life,
    double? max,
  }) => RippleSpec(
    speed: speed ?? this.speed,
    wave: wave ?? this.wave,
    decay: decay ?? this.decay,
    reach: reach ?? this.reach,
    life: life ?? this.life,
    max: max ?? this.max,
  );

  @override
  bool operator ==(Object other) =>
      other is RippleSpec &&
      other.speed == speed &&
      other.wave == wave &&
      other.decay == decay &&
      other.reach == reach &&
      other.life == life &&
      other.max == max;

  @override
  int get hashCode => Object.hash(speed, wave, decay, reach, life, max);
}

/// A damped harmonic oscillator, integrated with semi-implicit Euler
/// in fixed sub-steps so it's stable at any frame rate.
class Spring {
  Spring(this.spec, [double value = 0]) : value = value, target = value;

  /// Can be swapped at any time.
  SpringSpec spec;
  double value;
  double target;
  double velocity = 0;

  static const _step = 1 / 240;

  void step(double dt) {
    var remaining = dt;
    while (remaining > 0) {
      final h = math.min(_step, remaining);
      final accel =
          -spec.stiffness * (value - target) - spec.damping * velocity;
      velocity += accel * h;
      value += velocity * h;
      remaining -= h;
    }
  }

  void snap(double v) {
    value = v;
    target = v;
    velocity = 0;
  }

  bool get isAtRest => (value - target).abs() < 0.01 && velocity.abs() < 0.01;
}

class Ripple {
  Ripple({required this.origin, required this.strength, required this.born});
  final double origin;
  final double strength;
  final double born;
}

/// Sum of all live ripples at horizontal position [x], clamped to
/// ±[RippleSpec.max]. Positive values push the edge *down*.
double rippleAt(
  double x,
  double now,
  List<Ripple> ripples, [
  RippleSpec spec = const RippleSpec(),
]) {
  if (spec.max <= 0 || spec.life <= 0) return 0;
  var y = 0.0;
  for (final r in ripples) {
    final age = now - r.born;
    if (age < 0 || age > spec.life) continue;
    final front = spec.speed * age;
    final d = (x - r.origin).abs();
    if (d > front) continue;
    // Soft leading edge so the wave front doesn't produce a kink.
    final lead = smoothstep(0, 22, front - d);
    // Fade out at the end of life to avoid a pop.
    final tail = 1 - smoothstep(spec.life * .7, spec.life, age);
    final env =
        spec.max *
        r.strength *
        math.exp(-spec.decay * age) *
        math.exp(-d / math.max(1, spec.reach)) *
        lead *
        tail;
    y += env * math.sin(spec.wave * (front - d));
  }
  return y.clamp(-spec.max, spec.max);
}

double smoothstep(double e0, double e1, double x) {
  if (e0 == e1) return x < e0 ? 0 : 1;
  final t = ((x - e0) / (e1 - e0)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

double easeInOutSine(double t) => -(math.cos(math.pi * t) - 1) / 2;

double hopArc(double distance, [DimplePhysics p = DimplePhysics.standard]) =>
    math.min(p.hopMax, p.hopBase + p.hopPerPx * distance);

/// Raised-cosine bell used for the dip: 1 at the centre, 0 at ±[halfWidth].
double dipShape(double distance, double halfWidth) {
  if (halfWidth <= 0 || distance >= halfWidth) return 0;
  final c = .5 + .5 * math.cos(math.pi * distance / halfWidth);
  return c * c * (3 - 2 * c);
}
