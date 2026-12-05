import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Every visual parameter of [DimpleTabBar].
///
/// Use it three ways (highest priority first):
/// 1. `DimpleTabBar(style: ...)` for one bar;
/// 2. `ThemeData(extensions: [DimpleStyle.dark().copyWith(...)])` app-wide
///    (switching themes then animates the bar smoothly via [lerp]);
/// 3. nothing — [DimpleStyle.dark] / [DimpleStyle.light] follow the theme.
///
/// Any value can be changed at any time; the bar repaints immediately.
@immutable
class DimpleStyle extends ThemeExtension<DimpleStyle> {
  const DimpleStyle({
    // ---- colours ----
    required this.barTopColor,
    required this.barBottomColor,
    required this.iconColor,
    required this.rim,
    required this.outline,
    required this.shadow,
    required this.dropIconColor,
    this.barGradient,
    this.selectedIconColor,
    this.labelColor,
    this.focusRingColor,
    // ---- glow / lighting ----
    this.innerGlow = .32,
    this.innerGlowRadius = 110,
    this.dropGlow = .55,
    this.dropGlowSpread = .7,
    this.dropHighlight = .75,
    this.dropShade = .22,
    this.dropRimLight = .22,
    this.dropGloss = true,
    // ---- shadow / strokes ----
    this.shadowOffset = const Offset(0, 10),
    this.shadowBlur = 18,
    this.rimWidth = 2,
    this.rimFade = 24,
    this.outlineWidth = 1,
    // ---- geometry ----
    this.barHeight = 72,
    this.barTop = 52,
    this.cornerRadius = 30,
    this.bottomCornerRadius,
    this.dropRadius = 22,
    this.dipHalfWidth = 50,
    this.iconSize = 22,
    this.dropIconScale = .9,
    this.iconRide = .3,
    // ---- labels ----
    this.showLabels = true,
    this.labelStyle,
    this.labelGap = 4,
    this.unselectedLabelColor,
    this.unselectedLabelStyle,
    // ---- focus ring ----
    this.focusRingRadius = 16,
    this.focusRingWidth = 2,
    this.focusRingInset = 6,
  });

  const DimpleStyle.dark()
    : this(
        barTopColor: const Color(0xFF2A2B31),
        barBottomColor: const Color(0xFF15161A),
        iconColor: const Color(0xFF8B8D96),
        rim: const Color(0x1FFFFFFF),
        outline: const Color(0x0FFFFFFF),
        shadow: const Color(0x99000000),
        dropIconColor: const Color(0xE6101114),
      );

  const DimpleStyle.light()
    : this(
        barTopColor: const Color(0xFFFFFFFF),
        barBottomColor: const Color(0xFFEDEBE6),
        iconColor: const Color(0xFF8A8780),
        rim: const Color(0xCCFFFFFF),
        outline: const Color(0x14000000),
        shadow: const Color(0x2E3A3020),
        dropIconColor: const Color(0xE6FFFFFF),
        innerGlow: .22,
        dropGlow: .45,
      );

  /// Picks [DimpleStyle.dark] or [DimpleStyle.light] for [brightness].
  factory DimpleStyle.fallback(Brightness brightness) =>
      brightness == Brightness.dark
      ? const DimpleStyle.dark()
      : const DimpleStyle.light();

  /// Resolves the style for [context]: theme extension, else the fallback.
  static DimpleStyle of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<DimpleStyle>() ??
        DimpleStyle.fallback(theme.brightness);
  }

  // ------------------------------------------------------------- colours

  /// Bar body gradient, top → bottom. Ignored when [barGradient] is set.
  final Color barTopColor;
  final Color barBottomColor;

  /// Optional custom shader for the bar body (overrides the two colours).
  final Gradient? barGradient;

  /// Outline icons in the bar.
  final Color iconColor;

  /// If set, the selected tab's bar icon uses this instead of [iconColor]
  /// (only visible while the drop is elsewhere, e.g. mid-hop).
  final Color? selectedIconColor;

  /// Inner light along the top edge.
  final Color rim;

  /// Hairline around the bar.
  final Color outline;

  /// Drop shadow under the bar.
  final Color shadow;

  /// Icon inside the drop.
  final Color dropIconColor;

  /// Title of the selected tab; defaults to the item's tint.
  final Color? labelColor;

  /// Titles of the other tabs; defaults to the item's / bar's icon colour.
  final Color? unselectedLabelColor;

  /// Keyboard focus ring; defaults to the item's tint.
  final Color? focusRingColor;

  // ------------------------------------------------------------ lighting

  /// Opacity of the tinted light pooling in the dip (0 = off).
  final double innerGlow;
  final double innerGlowRadius;

  /// Opacity of the halo around the drop (0 = off).
  final double dropGlow;

  /// Blur of the halo as a fraction of [dropRadius].
  final double dropGlowSpread;

  /// Opacity of the specular highlight on the drop.
  final double dropHighlight;

  /// Opacity of the darker inner edge that gives the drop thickness.
  final double dropShade;

  /// Opacity of the reflected light along the drop's lower rim.
  final double dropRimLight;

  /// `false` paints the drop as a flat disc in the item's tint.
  final bool dropGloss;

  // ------------------------------------------------------ shadow/strokes

  final Offset shadowOffset;
  final double shadowBlur;
  final double rimWidth;

  /// How far down (px) the rim light fades out.
  final double rimFade;
  final double outlineWidth;

  // ------------------------------------------------------------ geometry

  /// Height of the bar body.
  final double barHeight;

  /// Free space above the bar so the drop can hop.
  final double barTop;

  /// Radius of the top corners.
  final double cornerRadius;

  /// Radius of the bottom corners; defaults to [cornerRadius].
  final double? bottomCornerRadius;
  final double dropRadius;

  /// Half width of the dip in the top edge.
  final double dipHalfWidth;
  final double iconSize;

  /// Icon size inside the drop, as a fraction of [dropRadius] * 2 / 2.
  final double dropIconScale;

  /// How much the bar icons bob with the surface (dip + ripples), 0..1.
  final double iconRide;

  // -------------------------------------------------------------- labels

  /// Show the title under each icon. `false` gives an icon-only bar.
  final bool showLabels;

  /// Selected title, merged over the default (11.5 / w700).
  final TextStyle? labelStyle;

  /// Other titles, merged over the default (11.5 / w500).
  final TextStyle? unselectedLabelStyle;

  /// Space between an icon and its title.
  final double labelGap;

  // ---------------------------------------------------------- focus ring

  final double focusRingRadius;
  final double focusRingWidth;
  final double focusRingInset;

  double get totalHeight => barTop + barHeight;
  double get effectiveBottomCornerRadius => bottomCornerRadius ?? cornerRadius;

  @override
  DimpleStyle copyWith({
    Color? barTopColor,
    Color? barBottomColor,
    Color? iconColor,
    Color? rim,
    Color? outline,
    Color? shadow,
    Color? dropIconColor,
    Gradient? barGradient,
    Color? selectedIconColor,
    Color? labelColor,
    Color? focusRingColor,
    double? innerGlow,
    double? innerGlowRadius,
    double? dropGlow,
    double? dropGlowSpread,
    double? dropHighlight,
    double? dropShade,
    double? dropRimLight,
    bool? dropGloss,
    Offset? shadowOffset,
    double? shadowBlur,
    double? rimWidth,
    double? rimFade,
    double? outlineWidth,
    double? barHeight,
    double? barTop,
    double? cornerRadius,
    double? bottomCornerRadius,
    double? dropRadius,
    double? dipHalfWidth,
    double? iconSize,
    double? dropIconScale,
    double? iconRide,
    bool? showLabels,
    TextStyle? labelStyle,
    double? labelGap,
    Color? unselectedLabelColor,
    TextStyle? unselectedLabelStyle,
    double? focusRingRadius,
    double? focusRingWidth,
    double? focusRingInset,
  }) => DimpleStyle(
    barTopColor: barTopColor ?? this.barTopColor,
    barBottomColor: barBottomColor ?? this.barBottomColor,
    iconColor: iconColor ?? this.iconColor,
    rim: rim ?? this.rim,
    outline: outline ?? this.outline,
    shadow: shadow ?? this.shadow,
    dropIconColor: dropIconColor ?? this.dropIconColor,
    barGradient: barGradient ?? this.barGradient,
    selectedIconColor: selectedIconColor ?? this.selectedIconColor,
    labelColor: labelColor ?? this.labelColor,
    focusRingColor: focusRingColor ?? this.focusRingColor,
    innerGlow: innerGlow ?? this.innerGlow,
    innerGlowRadius: innerGlowRadius ?? this.innerGlowRadius,
    dropGlow: dropGlow ?? this.dropGlow,
    dropGlowSpread: dropGlowSpread ?? this.dropGlowSpread,
    dropHighlight: dropHighlight ?? this.dropHighlight,
    dropShade: dropShade ?? this.dropShade,
    dropRimLight: dropRimLight ?? this.dropRimLight,
    dropGloss: dropGloss ?? this.dropGloss,
    shadowOffset: shadowOffset ?? this.shadowOffset,
    shadowBlur: shadowBlur ?? this.shadowBlur,
    rimWidth: rimWidth ?? this.rimWidth,
    rimFade: rimFade ?? this.rimFade,
    outlineWidth: outlineWidth ?? this.outlineWidth,
    barHeight: barHeight ?? this.barHeight,
    barTop: barTop ?? this.barTop,
    cornerRadius: cornerRadius ?? this.cornerRadius,
    bottomCornerRadius: bottomCornerRadius ?? this.bottomCornerRadius,
    dropRadius: dropRadius ?? this.dropRadius,
    dipHalfWidth: dipHalfWidth ?? this.dipHalfWidth,
    iconSize: iconSize ?? this.iconSize,
    dropIconScale: dropIconScale ?? this.dropIconScale,
    iconRide: iconRide ?? this.iconRide,
    showLabels: showLabels ?? this.showLabels,
    labelStyle: labelStyle ?? this.labelStyle,
    labelGap: labelGap ?? this.labelGap,
    unselectedLabelColor: unselectedLabelColor ?? this.unselectedLabelColor,
    unselectedLabelStyle: unselectedLabelStyle ?? this.unselectedLabelStyle,
    focusRingRadius: focusRingRadius ?? this.focusRingRadius,
    focusRingWidth: focusRingWidth ?? this.focusRingWidth,
    focusRingInset: focusRingInset ?? this.focusRingInset,
  );

  @override
  DimpleStyle lerp(covariant DimpleStyle? other, double t) {
    if (other == null) return this;
    double d(double a, double b) => lerpDouble(a, b, t)!;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    T pick<T>(T a, T b) => t < .5 ? a : b;
    return DimpleStyle(
      barTopColor: c(barTopColor, other.barTopColor),
      barBottomColor: c(barBottomColor, other.barBottomColor),
      iconColor: c(iconColor, other.iconColor),
      rim: c(rim, other.rim),
      outline: c(outline, other.outline),
      shadow: c(shadow, other.shadow),
      dropIconColor: c(dropIconColor, other.dropIconColor),
      barGradient: Gradient.lerp(barGradient, other.barGradient, t),
      selectedIconColor: Color.lerp(
        selectedIconColor,
        other.selectedIconColor,
        t,
      ),
      labelColor: Color.lerp(labelColor, other.labelColor, t),
      focusRingColor: Color.lerp(focusRingColor, other.focusRingColor, t),
      innerGlow: d(innerGlow, other.innerGlow),
      innerGlowRadius: d(innerGlowRadius, other.innerGlowRadius),
      dropGlow: d(dropGlow, other.dropGlow),
      dropGlowSpread: d(dropGlowSpread, other.dropGlowSpread),
      dropHighlight: d(dropHighlight, other.dropHighlight),
      dropShade: d(dropShade, other.dropShade),
      dropRimLight: d(dropRimLight, other.dropRimLight),
      dropGloss: pick(dropGloss, other.dropGloss),
      shadowOffset: Offset.lerp(shadowOffset, other.shadowOffset, t)!,
      shadowBlur: d(shadowBlur, other.shadowBlur),
      rimWidth: d(rimWidth, other.rimWidth),
      rimFade: d(rimFade, other.rimFade),
      outlineWidth: d(outlineWidth, other.outlineWidth),
      barHeight: d(barHeight, other.barHeight),
      barTop: d(barTop, other.barTop),
      cornerRadius: d(cornerRadius, other.cornerRadius),
      bottomCornerRadius: lerpDouble(
        bottomCornerRadius,
        other.bottomCornerRadius,
        t,
      ),
      dropRadius: d(dropRadius, other.dropRadius),
      dipHalfWidth: d(dipHalfWidth, other.dipHalfWidth),
      iconSize: d(iconSize, other.iconSize),
      dropIconScale: d(dropIconScale, other.dropIconScale),
      iconRide: d(iconRide, other.iconRide),
      showLabels: pick(showLabels, other.showLabels),
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t),
      labelGap: d(labelGap, other.labelGap),
      unselectedLabelColor: Color.lerp(
        unselectedLabelColor,
        other.unselectedLabelColor,
        t,
      ),
      unselectedLabelStyle: TextStyle.lerp(
        unselectedLabelStyle,
        other.unselectedLabelStyle,
        t,
      ),
      focusRingRadius: d(focusRingRadius, other.focusRingRadius),
      focusRingWidth: d(focusRingWidth, other.focusRingWidth),
      focusRingInset: d(focusRingInset, other.focusRingInset),
    );
  }

  List<Object?> get _props => [
    barTopColor,
    barBottomColor,
    iconColor,
    rim,
    outline,
    shadow,
    dropIconColor,
    barGradient,
    selectedIconColor,
    labelColor,
    focusRingColor,
    innerGlow,
    innerGlowRadius,
    dropGlow,
    dropGlowSpread,
    dropHighlight,
    dropShade,
    dropRimLight,
    dropGloss,
    shadowOffset,
    shadowBlur,
    rimWidth,
    rimFade,
    outlineWidth,
    barHeight,
    barTop,
    cornerRadius,
    bottomCornerRadius,
    dropRadius,
    dipHalfWidth,
    iconSize,
    dropIconScale,
    iconRide,
    showLabels,
    labelStyle,
    labelGap,
    unselectedLabelColor,
    unselectedLabelStyle,
    focusRingRadius,
    focusRingWidth,
    focusRingInset,
  ];

  @override
  bool operator ==(Object other) =>
      other is DimpleStyle && listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}
