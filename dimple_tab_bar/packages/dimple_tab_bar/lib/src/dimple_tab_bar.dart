import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dimple_painters.dart';
import 'dimple_physics.dart';
import 'dimple_simulation.dart';
import 'dimple_style.dart';

/// Builds an icon for [item] in [color] at [size]. Used to fully replace
/// the default icons in the bar or inside the drop.
typedef DimpleIconBuilder =
    Widget Function(
      BuildContext context,
      DimpleItem item,
      Color color,
      double size,
    );

/// Builds the label shown under the selected tab.
typedef DimpleLabelBuilder =
    Widget Function(BuildContext context, DimpleItem item, Color color);

@immutable
class DimpleItem {
  const DimpleItem({
    this.icon,
    this.activeIcon,
    required this.label,
    required this.tint,
    this.iconWidget,
    this.activeIconWidget,
    this.badge,
    this.semanticLabel,
    this.iconColor,
  }) : assert(
         icon != null || iconWidget != null,
         'Provide an icon or an iconWidget',
       );

  /// Outline icon shown in the bar.
  final IconData? icon;

  /// Filled icon shown inside the drop; defaults to [icon].
  final IconData? activeIcon;
  final String label;

  /// Colour of the drop, glow and label for this tab.
  final Color tint;

  /// Any widget (image, SVG, Lottie…) instead of [icon] in the bar.
  final Widget? iconWidget;

  /// Any widget instead of [activeIcon] inside the drop.
  final Widget? activeIconWidget;

  /// Shown at the top-right of the bar icon (e.g. a counter dot).
  final Widget? badge;

  /// Screen-reader label; defaults to [label].
  final String? semanticLabel;

  /// Overrides [DimpleStyle.iconColor] for this tab.
  final Color? iconColor;

  DimpleItem copyWith({
    IconData? icon,
    IconData? activeIcon,
    String? label,
    Color? tint,
    Widget? iconWidget,
    Widget? activeIconWidget,
    Widget? badge,
    String? semanticLabel,
    Color? iconColor,
  }) => DimpleItem(
    icon: icon ?? this.icon,
    activeIcon: activeIcon ?? this.activeIcon,
    label: label ?? this.label,
    tint: tint ?? this.tint,
    iconWidget: iconWidget ?? this.iconWidget,
    activeIconWidget: activeIconWidget ?? this.activeIconWidget,
    badge: badge ?? this.badge,
    semanticLabel: semanticLabel ?? this.semanticLabel,
    iconColor: iconColor ?? this.iconColor,
  );
}

/// The tabs of a [DimpleTabBar]: **at least 2, at most 6**.
///
/// The limit is checked by the compiler: the constructor takes two required
/// positional items and up to four optional ones, so
///
/// ```dart
/// DimpleTabItems(home)                          // error: too few arguments
/// DimpleTabItems(a, b, c, d, e, f, g)           // error: too many arguments
/// DimpleTabItems(home, search, profile)         // ok
/// ```
///
/// For lists built at runtime use [DimpleTabItems.fromList], which throws an
/// [ArgumentError] when the length is outside 2–6.
@immutable
class DimpleTabItems {
  const DimpleTabItems(
    this.first,
    this.second, [
    this.third,
    this.fourth,
    this.fifth,
    this.sixth,
  ]) : assert(fourth == null || third != null, 'Fill the items in order'),
       assert(fifth == null || fourth != null, 'Fill the items in order'),
       assert(sixth == null || fifth != null, 'Fill the items in order');

  /// Builds from a list whose length is only known at runtime.
  ///
  /// Throws [ArgumentError] unless `2 <= items.length <= 6`.
  factory DimpleTabItems.fromList(List<DimpleItem> items) {
    if (items.length < minItems || items.length > maxItems) {
      throw ArgumentError.value(
        items.length,
        'items.length',
        'DimpleTabBar needs at least $minItems and at most $maxItems items',
      );
    }
    DimpleItem? at(int i) => i < items.length ? items[i] : null;
    return DimpleTabItems(items[0], items[1], at(2), at(3), at(4), at(5));
  }

  /// Fewest tabs allowed.
  static const minItems = 2;

  /// Most tabs allowed.
  static const maxItems = 6;

  final DimpleItem first;
  final DimpleItem second;
  final DimpleItem? third;
  final DimpleItem? fourth;
  final DimpleItem? fifth;
  final DimpleItem? sixth;

  /// The items in order, without the empty slots.
  List<DimpleItem> get list => List.unmodifiable(<DimpleItem>[
    first,
    second,
    ?third,
    ?fourth,
    ?fifth,
    ?sixth,
  ]);

  int get length => sixth != null
      ? 6
      : fifth != null
      ? 5
      : fourth != null
      ? 4
      : third != null
      ? 3
      : 2;

  DimpleItem operator [](int index) => list[index];

  @override
  bool operator ==(Object other) =>
      other is DimpleTabItems && listEquals(other.list, list);

  @override
  int get hashCode => Object.hashAll(list);
}

/// A bottom navigation bar with a coloured drop that hops between dips in
/// the bar, squashes as it lands and sends a ripple along the top edge.
/// Every tab shows its icon with its title underneath.
///
/// It is a controlled widget: pass [currentIndex] and update it from
/// [onChanged]. Every parameter — items, [style], [physics], flags — can be
/// changed on any rebuild, even mid-animation.
class DimpleTabBar extends StatefulWidget {
  const DimpleTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onChanged,
    this.style,
    this.physics = DimplePhysics.standard,
    this.reduceMotion,
    this.haptics = true,
    this.onReselected,
    this.keyboardNavigation = true,
    this.wrapAround = true,
    this.semanticLabel = 'Tab bar',
    this.iconBuilder,
    this.dropIconBuilder,
    this.labelBuilder,
  }) : assert(
         currentIndex >= 0 && currentIndex < items.length,
         'currentIndex must point at one of the items',
       );

  /// 2 to 6 tabs; see [DimpleTabItems].
  final DimpleTabItems items;
  final int currentIndex;
  final ValueChanged<int> onChanged;

  /// Defaults to the theme's [DimpleStyle] extension, else
  /// [DimpleStyle.dark] / [DimpleStyle.light] by brightness.
  final DimpleStyle? style;

  /// Motion tuning. See [DimplePhysics.bouncy], [DimplePhysics.smooth],
  /// [DimplePhysics.snappy] or build your own.
  final DimplePhysics physics;

  /// Jump instantly instead of hopping. Defaults to the platform's
  /// "reduce motion" / "remove animations" accessibility setting.
  final bool? reduceMotion;

  /// Haptic ticks on take-off and landing.
  final bool haptics;

  /// Called when the already-selected tab is tapped (e.g. scroll to top).
  final ValueChanged<int>? onReselected;

  /// Arrow / Home / End keys move between tabs.
  final bool keyboardNavigation;

  /// Arrow keys wrap from the last tab to the first and back.
  final bool wrapAround;
  final String semanticLabel;

  /// Replaces the outline icons in the bar.
  final DimpleIconBuilder? iconBuilder;

  /// Replaces the icon inside the drop.
  final DimpleIconBuilder? dropIconBuilder;

  /// Replaces the title under each tab's icon.
  final DimpleLabelBuilder? labelBuilder;

  @override
  State<DimpleTabBar> createState() => _DimpleTabBarState();
}

class _DimpleTabBarState extends State<DimpleTabBar>
    with SingleTickerProviderStateMixin {
  late final DimpleSimulation _sim;
  late List<FocusNode> _nodes;
  late List<DimpleItem> _items = widget.items.list;
  int? _focused;
  bool _keyboardNav = false;
  bool _tapping = false;

  @override
  void initState() {
    super.initState();
    _sim = DimpleSimulation(
      vsync: this,
      index: widget.currentIndex,
      tints: _tints,
      physics: widget.physics,
    )..haptics = widget.haptics;
    _nodes = _makeNodes(_items.length);
  }

  List<int> get _tints => [for (final i in _items) i.tint.toARGB32()];

  List<FocusNode> _makeNodes(int n) => [
    for (var i = 0; i < n; i++) FocusNode(debugLabel: 'dimple-tab-$i'),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sim.reduceMotion =
        widget.reduceMotion ?? MediaQuery.disableAnimationsOf(context);
  }

  @override
  void didUpdateWidget(DimpleTabBar old) {
    super.didUpdateWidget(old);
    _items = widget.items.list;
    _sim.tints = _tints;
    _sim.physics = widget.physics;
    _sim.haptics = widget.haptics;
    _sim.reduceMotion =
        widget.reduceMotion ?? MediaQuery.disableAnimationsOf(context);
    if (old.items.length != _items.length) {
      for (final n in _nodes) {
        n.dispose();
      }
      _nodes = _makeNodes(_items.length);
      _focused = null;
      // Slot positions all moved; land the drop on the new slot directly.
      _sim.reset(widget.currentIndex);
    } else if (widget.currentIndex != _sim.index) {
      _sim.select(widget.currentIndex);
    }
  }

  @override
  void dispose() {
    _sim.dispose();
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _tap(int i) {
    if (i != widget.currentIndex) {
      widget.onChanged(i);
    } else {
      widget.onReselected?.call(i);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (!widget.keyboardNavigation ||
        (e is! KeyDownEvent && e is! KeyRepeatEvent)) {
      return KeyEventResult.ignored;
    }
    final n = _items.length;
    final current = _focused ?? widget.currentIndex;
    int? next;
    final key = e.logicalKey;
    if (!_keyboardNav) setState(() => _keyboardNav = true);
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final fwd = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final back = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    int step(int d) => widget.wrapAround
        ? (current + d + n) % n
        : (current + d).clamp(0, n - 1);
    if (key == fwd) next = step(1);
    if (key == back) next = step(-1);
    if (key == LogicalKeyboardKey.home) next = 0;
    if (key == LogicalKeyboardKey.end) next = n - 1;
    if (next != null) {
      _nodes[next].requestFocus();
      if (next != widget.currentIndex) _tap(next);
      return KeyEventResult.handled;
    }
    if ((key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.numpadEnter) &&
        _focused != null) {
      _tap(_focused!);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? DimpleStyle.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        _sim.layout(width, _items.length);

        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _onKey,
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.semanticLabel,
            child: SizedBox(
              width: width,
              height: style.totalHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: DimpleBarPainter(
                          sim: _sim,
                          style: style,
                          physics: widget.physics,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: style.barTop,
                    height: style.barHeight,
                    child: _buildTabs(style, width),
                  ),
                  _buildDrop(style),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// 1 for the selected tab, easing across a hop from the old to the new
  /// one. Drives the title's colour and weight.
  double _emphasis(int i) {
    final p = _sim.progress;
    if (i == _sim.index) return smoothstep(.45, 1, p);
    if (i == _sim.fromIndex) return 1 - smoothstep(0, .55, p);
    return 0;
  }

  Widget _buildTabs(DimpleStyle style, double width) {
    final n = _items.length;
    final slot = width / n;
    return AnimatedBuilder(
      animation: _sim,
      builder: (context, _) {
        final tint = Color(_sim.tint);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < n; i++)
              SizedBox(
                width: slot,
                child: _Tab(
                  item: _items[i],
                  selected: i == widget.currentIndex,
                  focusNode: _nodes[i],
                  focused: _focused == i && _keyboardNav,
                  style: style,
                  iconBuilder: widget.iconBuilder,
                  labelBuilder: widget.labelBuilder,
                  tint: tint,
                  // How close the drop is to this slot (1 = on top of it).
                  occupancy:
                      (1 - (_sim.dropX - _sim.centerOf(i)).abs() / (slot * .55))
                          .clamp(0.0, 1.0),
                  emphasis: _emphasis(i),
                  surface: _surfaceOffset(_sim.centerOf(i), style),
                  onTap: () {
                    if (_keyboardNav) setState(() => _keyboardNav = false);
                    _tapping = true;
                    _nodes[i].requestFocus();
                    // Focus changes apply in a microtask; clear afterwards.
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _tapping = false,
                    );
                    _tap(i);
                  },
                  onFocusChange: (f) => setState(() {
                    if (f) {
                      _focused = i;
                      // Focus that didn't come from a tap came from the
                      // keyboard (Tab / arrows), so show the ring.
                      if (!_tapping) _keyboardNav = true;
                    } else if (_focused == i) {
                      _focused = null;
                    }
                  }),
                ),
              ),
          ],
        );
      },
    );
  }

  /// How far the bar surface is pushed down at [x] (dip + ripple), used to
  /// let the icons ride the bar.
  double _surfaceOffset(double x, DimpleStyle style) {
    final dip =
        _sim.dipDepth * dipShape((x - _sim.dropX).abs(), style.dipHalfWidth);
    return dip + rippleAt(x, _sim.now, _sim.ripples, _sim.physics.ripple);
  }

  Widget _dropIcon(DimpleItem item, Color color, double size) {
    final b = widget.dropIconBuilder;
    if (b != null) return b(context, item, color, size);
    if (item.activeIconWidget != null) {
      return IconTheme.merge(
        data: IconThemeData(color: color, size: size),
        child: SizedBox.square(dimension: size, child: item.activeIconWidget),
      );
    }
    final icon = item.activeIcon ?? item.icon;
    if (icon == null) return item.iconWidget ?? const SizedBox.shrink();
    return Icon(icon, size: size, color: color);
  }

  Widget _buildDrop(DimpleStyle style) {
    final r = style.dropRadius;
    return AnimatedBuilder(
      animation: _sim,
      builder: (context, _) {
        final tint = Color(_sim.tint);
        // Resting centre sits so the drop's bottom touches the dip floor.
        final restDepth = widget.physics.restDepth;
        final restCenterY = style.barTop + restDepth - r;
        final ride = (_sim.dipDepth - restDepth) * .85;
        final cy = restCenterY + ride - _sim.dropRise;
        final s = _sim.squish.value;
        final k = widget.physics.squashAmount;
        final sx = math.max(.05, 1 + k * s);
        final sy = math.max(.05, 1 - k * s);
        final iconSize = r * style.dropIconScale;
        final p = _sim.progress;
        final swap = smoothstep(.35, .65, p);
        final fromItem = _items[_sim.fromIndex];
        final toItem = _items[_sim.index];

        return Positioned(
          left: _sim.dropX - r,
          top: cy - r,
          width: r * 2,
          height: r * 2,
          child: IgnorePointer(
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(sx, sy, 1),
              child: CustomPaint(
                painter: DropPainter(color: tint, style: style),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (swap < 1)
                      Opacity(
                        opacity: 1 - swap,
                        child: Transform.scale(
                          scale: 1 - .4 * swap,
                          child: _dropIcon(
                            fromItem,
                            style.dropIconColor,
                            iconSize,
                          ),
                        ),
                      ),
                    if (swap > 0)
                      Opacity(
                        opacity: swap,
                        child: Transform.scale(
                          scale: .6 + .4 * swap,
                          child: _dropIcon(
                            toItem,
                            style.dropIconColor,
                            iconSize,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.focusNode,
    required this.focused,
    required this.style,
    required this.iconBuilder,
    required this.labelBuilder,
    required this.tint,
    required this.occupancy,
    required this.emphasis,
    required this.surface,
    required this.onTap,
    required this.onFocusChange,
  });

  final DimpleItem item;
  final bool selected;
  final FocusNode focusNode;
  final bool focused;
  final DimpleStyle style;
  final DimpleIconBuilder? iconBuilder;
  final DimpleLabelBuilder? labelBuilder;
  final Color tint;
  final double occupancy;
  final double emphasis;
  final double surface;
  final VoidCallback onTap;
  final ValueChanged<bool> onFocusChange;

  Widget _icon(BuildContext context) {
    final color =
        (selected ? style.selectedIconColor : null) ??
        item.iconColor ??
        style.iconColor;
    final size = style.iconSize;
    Widget icon;
    if (iconBuilder != null) {
      icon = iconBuilder!(context, item, color, size);
    } else if (item.iconWidget != null) {
      icon = IconTheme.merge(
        data: IconThemeData(color: color, size: size),
        child: SizedBox.square(dimension: size, child: item.iconWidget),
      );
    } else {
      icon = Icon(item.icon, size: size, color: color);
    }
    if (item.badge == null) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(top: -size * .25, right: -size * .35, child: item.badge!),
      ],
    );
  }

  Widget _label(BuildContext context) {
    final off = style.unselectedLabelColor ?? item.iconColor ?? style.iconColor;
    final on = style.labelColor ?? item.tint;
    final color = Color.lerp(off, on, emphasis)!;
    if (labelBuilder != null) return labelBuilder!(context, item, color);
    final base = TextStyle(
      fontSize: 11.5,
      height: 1.2,
      letterSpacing: .2,
      fontWeight: FontWeight.w500,
    ).merge(style.unselectedLabelStyle);
    final active = base
        .copyWith(fontWeight: FontWeight.w700)
        .merge(style.labelStyle);
    return Text(
      item.label,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      style: TextStyle.lerp(base, active, emphasis)!.copyWith(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double iconOpacity = (1 - occupancy).clamp(0.0, 1.0);
    final icon = Transform.translate(
      offset: Offset(0, surface * style.iconRide),
      child: Opacity(opacity: iconOpacity, child: _icon(context)),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: item.semanticLabel ?? item.label,
      inMutuallyExclusiveGroup: true,
      child: Focus(
        focusNode: focusNode,
        onFocusChange: onFocusChange,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: ExcludeSemantics(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (focused && style.focusRingWidth > 0)
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(style.focusRingInset),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              style.focusRingRadius,
                            ),
                            border: Border.all(
                              color:
                                  style.focusRingColor ??
                                  tint.withValues(alpha: .8),
                              width: style.focusRingWidth,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (!style.showLabels)
                    icon
                  else
                    // Icon on top, title underneath — the classic bottom
                    // navigation layout.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon,
                          SizedBox(height: style.labelGap),
                          _label(context),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
