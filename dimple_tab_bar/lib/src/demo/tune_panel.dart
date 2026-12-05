import 'package:flutter/material.dart';

import '../dimple/dimple_physics.dart';
import '../dimple/dimple_style.dart';
import '../dimple/dimple_tab_bar.dart';

/// Bar colour presets for the demo. `null` colours = follow the theme.
class BarSkin {
  const BarSkin(this.name, this.top, this.bottom, this.icon, this.dropIcon);
  final String name;
  final Color? top;
  final Color? bottom;
  final Color? icon;
  final Color? dropIcon;
}

const barSkins = [
  BarSkin('Theme', null, null, null, null),
  BarSkin(
    'Midnight',
    Color(0xFF1E2340),
    Color(0xFF0D1024),
    Color(0xFF7A80A8),
    Color(0xE60D1024),
  ),
  BarSkin(
    'Ocean',
    Color(0xFF0F4C5C),
    Color(0xFF07262E),
    Color(0xFF7FB7C4),
    Color(0xE607262E),
  ),
  BarSkin(
    'Rose',
    Color(0xFFFFE4EA),
    Color(0xFFF6C9D3),
    Color(0xFFA0606E),
    Color(0xE6FFFFFF),
  ),
  BarSkin(
    'Paper',
    Color(0xFFFBF7EF),
    Color(0xFFEFE7D6),
    Color(0xFF8F8670),
    Color(0xE6FFFFFF),
  ),
];

const physicsPresets = {
  'Standard': DimplePhysics.standard,
  'Bouncy': DimplePhysics.bouncy,
  'Smooth': DimplePhysics.smooth,
  'Snappy': DimplePhysics.snappy,
};

/// Everything the demo lets you tweak live.
@immutable
class TuneSettings {
  const TuneSettings({
    this.skin = 0,
    this.barHeight = 72,
    this.cornerRadius = 30,
    this.dropRadius = 22,
    this.dipHalfWidth = 50,
    this.iconSize = 22,
    this.innerGlow,
    this.dropGlow,
    this.showLabels = true,
    this.dropGloss = true,
    this.preset = 'Standard',
    this.restDepth = 26,
    this.liftHeight = 14,
    this.hopMax = 26,
    this.squashAmount = .28,
    this.cupDamping = .28,
    this.rippleMax = 3.2,
    this.speed = 1,
    this.haptics = true,
    this.wrapAround = true,
    this.badges = false,
    this.itemCount = 5,
  });

  final int skin;
  final double barHeight;
  final double cornerRadius;
  final double dropRadius;
  final double dipHalfWidth;
  final double iconSize;
  final double? innerGlow; // null = theme default
  final double? dropGlow;
  final bool showLabels;
  final bool dropGloss;

  final String preset;
  final double restDepth;
  final double liftHeight;
  final double hopMax;
  final double squashAmount;
  final double cupDamping;
  final double rippleMax;

  /// Time scale: >1 is faster (stiffer springs, shorter hops).
  final double speed;

  final bool haptics;
  final bool wrapAround;
  final bool badges;
  final int itemCount;

  DimpleStyle applyTo(DimpleStyle base) {
    final s = barSkins[skin];
    return base.copyWith(
      barTopColor: s.top,
      barBottomColor: s.bottom,
      iconColor: s.icon,
      dropIconColor: s.dropIcon,
      barHeight: barHeight,
      cornerRadius: cornerRadius,
      dropRadius: dropRadius,
      dipHalfWidth: dipHalfWidth,
      iconSize: iconSize,
      innerGlow: innerGlow,
      dropGlow: dropGlow,
      showLabels: showLabels,
      dropGloss: dropGloss,
    );
  }

  DimplePhysics get physics {
    final p = physicsPresets[preset]!;
    final k = speed * speed; // stiffness scales with the square of speed
    SpringSpec sc(SpringSpec s) => s.copyWith(stiffness: s.stiffness * k);
    return p.copyWith(
      lift: sc(p.lift),
      cup: sc(p.cup.copyWith(dampingRatio: cupDamping)),
      squish: sc(p.squish),
      hopDurationBase: p.hopDurationBase / speed,
      hopDurationPerPx: p.hopDurationPerPx / speed,
      hopDurationMin: p.hopDurationMin / speed,
      hopDurationMax: p.hopDurationMax / speed,
      restDepth: restDepth,
      liftHeight: liftHeight,
      hopMax: hopMax,
      hopBase: hopMax < p.hopBase ? hopMax : p.hopBase,
      squashAmount: squashAmount,
      ripple: p.ripple.copyWith(
        max: rippleMax,
        speed: p.ripple.speed * speed,
        decay: p.ripple.decay * speed,
        life: rippleMax == 0 ? 0 : p.ripple.life / speed,
      ),
    );
  }

  /// Picking a preset loads its values into the sliders.
  TuneSettings withPreset(String name) {
    final p = physicsPresets[name]!;
    return copyWith(
      preset: name,
      liftHeight: p.liftHeight,
      hopMax: p.hopMax,
      squashAmount: p.squashAmount,
      cupDamping: p.cup.dampingRatio,
      rippleMax: p.ripple.max,
      restDepth: p.restDepth,
    );
  }

  TuneSettings copyWith({
    int? skin,
    double? barHeight,
    double? cornerRadius,
    double? dropRadius,
    double? dipHalfWidth,
    double? iconSize,
    double? innerGlow,
    double? dropGlow,
    bool? showLabels,
    bool? dropGloss,
    String? preset,
    double? restDepth,
    double? liftHeight,
    double? hopMax,
    double? squashAmount,
    double? cupDamping,
    double? rippleMax,
    double? speed,
    bool? haptics,
    bool? wrapAround,
    bool? badges,
    int? itemCount,
  }) => TuneSettings(
    skin: skin ?? this.skin,
    barHeight: barHeight ?? this.barHeight,
    cornerRadius: cornerRadius ?? this.cornerRadius,
    dropRadius: dropRadius ?? this.dropRadius,
    dipHalfWidth: dipHalfWidth ?? this.dipHalfWidth,
    iconSize: iconSize ?? this.iconSize,
    innerGlow: innerGlow ?? this.innerGlow,
    dropGlow: dropGlow ?? this.dropGlow,
    showLabels: showLabels ?? this.showLabels,
    dropGloss: dropGloss ?? this.dropGloss,
    preset: preset ?? this.preset,
    restDepth: restDepth ?? this.restDepth,
    liftHeight: liftHeight ?? this.liftHeight,
    hopMax: hopMax ?? this.hopMax,
    squashAmount: squashAmount ?? this.squashAmount,
    cupDamping: cupDamping ?? this.cupDamping,
    rippleMax: rippleMax ?? this.rippleMax,
    speed: speed ?? this.speed,
    haptics: haptics ?? this.haptics,
    wrapAround: wrapAround ?? this.wrapAround,
    badges: badges ?? this.badges,
    itemCount: itemCount ?? this.itemCount,
  );
}

class TunePanel extends StatelessWidget {
  const TunePanel({
    super.key,
    required this.value,
    required this.onChanged,
    required this.accent,
  });

  final TuneSettings value;
  final ValueChanged<TuneSettings> onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final base = DimpleStyle.of(context);
    final on = Theme.of(context).colorScheme.onSurface;

    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: accent,
        thumbColor: accent,
        inactiveTrackColor: on.withValues(alpha: .12),
        overlayColor: accent.withValues(alpha: .12),
        trackHeight: 3,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Section('Look', on),
          _Chips(
            options: [for (final s in barSkins) s.name],
            selected: barSkins[v.skin].name,
            accent: accent,
            onSelected: (n) => onChanged(
              v.copyWith(skin: barSkins.indexWhere((s) => s.name == n)),
            ),
          ),
          _Slider(
            'Bar height',
            v.barHeight,
            56,
            96,
            (x) => onChanged(v.copyWith(barHeight: x)),
          ),
          _Slider(
            'Corner radius',
            v.cornerRadius,
            0,
            48,
            (x) => onChanged(v.copyWith(cornerRadius: x)),
          ),
          _Slider(
            'Drop size',
            v.dropRadius,
            14,
            32,
            (x) => onChanged(v.copyWith(dropRadius: x)),
          ),
          _Slider(
            'Dip width',
            v.dipHalfWidth,
            30,
            80,
            (x) => onChanged(v.copyWith(dipHalfWidth: x)),
          ),
          _Slider(
            'Icon size',
            v.iconSize,
            16,
            30,
            (x) => onChanged(v.copyWith(iconSize: x)),
          ),
          _Slider(
            'Bar glow',
            v.innerGlow ?? base.innerGlow,
            0,
            .8,
            (x) => onChanged(v.copyWith(innerGlow: x)),
            digits: 2,
          ),
          _Slider(
            'Drop glow',
            v.dropGlow ?? base.dropGlow,
            0,
            1,
            (x) => onChanged(v.copyWith(dropGlow: x)),
            digits: 2,
          ),
          _Switch(
            'Glossy drop',
            v.dropGloss,
            accent,
            (b) => onChanged(v.copyWith(dropGloss: b)),
          ),
          _Switch(
            'Labels',
            v.showLabels,
            accent,
            (b) => onChanged(v.copyWith(showLabels: b)),
          ),
          _Section('Motion', on),
          _Chips(
            options: physicsPresets.keys.toList(),
            selected: v.preset,
            accent: accent,
            onSelected: (n) => onChanged(v.withPreset(n)),
          ),
          _Slider(
            'Speed',
            v.speed,
            .25,
            2,
            (x) => onChanged(v.copyWith(speed: x)),
            digits: 2,
            suffix: '×',
          ),
          _Slider(
            'Dip depth',
            v.restDepth,
            8,
            40,
            (x) => onChanged(v.copyWith(restDepth: x)),
          ),
          _Slider(
            'Lift',
            v.liftHeight,
            0,
            30,
            (x) => onChanged(v.copyWith(liftHeight: x)),
          ),
          _Slider(
            'Hop height',
            v.hopMax,
            0,
            50,
            (x) => onChanged(v.copyWith(hopMax: x)),
          ),
          _Slider(
            'Squash',
            v.squashAmount,
            0,
            .6,
            (x) => onChanged(v.copyWith(squashAmount: x)),
            digits: 2,
          ),
          _Slider(
            'Wobble damping',
            v.cupDamping,
            .05,
            1.2,
            (x) => onChanged(v.copyWith(cupDamping: x)),
            digits: 2,
          ),
          _Slider(
            'Ripple',
            v.rippleMax,
            0,
            8,
            (x) => onChanged(v.copyWith(rippleMax: x)),
          ),
          _Section('Behaviour', on),
          _Slider(
            'Tabs',
            v.itemCount.toDouble(),
            DimpleTabItems.minItems.toDouble(),
            DimpleTabItems.maxItems.toDouble(),
            (x) => onChanged(v.copyWith(itemCount: x.round())),
            divisions: DimpleTabItems.maxItems - DimpleTabItems.minItems,
            digits: 0,
          ),
          _Switch(
            'Haptics',
            v.haptics,
            accent,
            (b) => onChanged(v.copyWith(haptics: b)),
          ),
          _Switch(
            'Wrap arrow keys',
            v.wrapAround,
            accent,
            (b) => onChanged(v.copyWith(wrapAround: b)),
          ),
          _Switch(
            'Badge on 3rd tab',
            v.badges,
            accent,
            (b) => onChanged(v.copyWith(badges: b)),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () => onChanged(const TuneSettings()),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Reset everything'),
              style: TextButton.styleFrom(foregroundColor: accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.on);
  final String title;
  final Color on;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 6),
    child: Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w700,
        color: on.withValues(alpha: .45),
      ),
    ),
  );
}

class _Slider extends StatelessWidget {
  const _Slider(
    this.label,
    this.value,
    this.min,
    this.max,
    this.onChanged, {
    this.digits = 0,
    this.divisions,
    this.suffix = '',
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int digits;
  final int? divisions;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: on.withValues(alpha: .8)),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${value.toStringAsFixed(digits)}$suffix',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                color: on.withValues(alpha: .55),
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(this.label, this.value, this.accent, this.onChanged);
  final String label;
  final bool value;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: on.withValues(alpha: .8)),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: accent,
          ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.options,
    required this.selected,
    required this.accent,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final Color accent;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final o in options)
        ChoiceChip(
          label: Text(o),
          selected: o == selected,
          selectedColor: accent.withValues(alpha: .25),
          showCheckmark: false,
          onSelected: (_) => onSelected(o),
        ),
    ],
  );
}
