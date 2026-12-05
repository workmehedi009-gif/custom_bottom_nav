# dimple_tab_bar

A liquid bottom navigation bar for Flutter. Each tab shows its icon with its
title underneath. A glossy drop hops between dips in the
bar, squashes as it lands and sends a ripple along the top edge. The whole
thing is driven by real springs, and every colour, size and motion value is
yours to change, even while it's animating.

- Classic bottom-navigation layout: icon on top, title below
- 2 to 6 tabs, **checked by the compiler**
- Spring-driven dip, lift and squash & stretch
- Ripples that travel along the bar's edge
- Light and dark styles that follow your theme, or a fully custom look
- Motion presets: `standard`, `bouncy`, `smooth`, `snappy`
- Any widget as an icon, badges, custom label and drop-icon builders
- Keyboard navigation (RTL aware), screen-reader semantics, haptics
- Respects the platform's "reduce motion" setting
- Zero dependencies beyond Flutter

## Install

```yaml
dependencies:
  dimple_tab_bar: ^0.1.0
```

## Usage

`DimpleTabBar` is a controlled widget: you hold the index. Items go in a
`DimpleTabItems`, which takes **2 to 6** tabs.

```dart
import 'package:dimple_tab_bar/dimple_tab_bar.dart';

int index = 0;

DimpleTabBar(
  items: const DimpleTabItems(
    DimpleItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      tint: Color(0xFFFFB238),
    ),
    DimpleItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Explore',
      tint: Color(0xFF3DDC97),
    ),
    DimpleItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
      tint: Color(0xFF4DB8FF),
    ),
  ),
  currentIndex: index,
  onChanged: (i) => setState(() => index = i),
)
```

### 2 to 6 tabs

The limit is enforced at compile time. `DimpleTabItems` takes 2 required and
up to 4 optional positional items, so the analyzer flags a mistake straight
away:

```dart
DimpleTabItems(home)                      // ✗ 2 positional arguments expected
DimpleTabItems(a, b, c, d, e, f, g)       // ✗ Too many positional arguments
DimpleTabItems(home, search, profile)     // ✓
```

When the tabs come from runtime data, use `DimpleTabItems.fromList(list)`.
It throws an `ArgumentError` if the list has fewer than 2 or more than 6
items. `DimpleTabItems.minItems` and `maxItems` hold the limits.

### Layout

The bar reserves free space above itself (`DimpleStyle.barTop`) so the drop
has room to hop. Put it at the bottom of a `Column` or in
`Scaffold.bottomNavigationBar` wrapped in `SafeArea` and some padding.

## Customizing

Everything can change on any rebuild. The bar picks up new values on the
next frame, even mid-hop.

### Look: `DimpleStyle`

```dart
DimpleTabBar(
  // ...
  style: DimpleStyle.of(context).copyWith(
    barHeight: 72,
    cornerRadius: 24,
    dropRadius: 26,
    barTopColor: const Color(0xFF1E2340),
    barBottomColor: const Color(0xFF0D1024),
    innerGlow: .4,
    dropGloss: false,        // flat drop
    showLabels: false,
  ),
)
```

Or set it once for the whole app. Switching themes then animates the bar:

```dart
MaterialApp(
  theme: ThemeData(extensions: [DimpleStyle.light().copyWith(barHeight: 70)]),
  darkTheme: ThemeData(
    brightness: Brightness.dark,
    extensions: [DimpleStyle.dark().copyWith(barHeight: 70)],
  ),
)
```

| Group    | Fields |
| -------- | ------ |
| Colours  | `barTopColor`, `barBottomColor`, `barGradient`, `iconColor`, `selectedIconColor`, `dropIconColor`, `labelColor`, `rim`, `outline`, `shadow`, `focusRingColor` |
| Lighting | `innerGlow`, `innerGlowRadius`, `dropGlow`, `dropGlowSpread`, `dropHighlight`, `dropShade`, `dropRimLight`, `dropGloss` |
| Strokes  | `shadowOffset`, `shadowBlur`, `rimWidth`, `rimFade`, `outlineWidth` |
| Geometry | `barHeight`, `barTop`, `cornerRadius`, `bottomCornerRadius`, `dropRadius`, `dipHalfWidth`, `iconSize`, `dropIconScale`, `iconRide` |
| Titles   | `showLabels`, `labelColor`, `unselectedLabelColor`, `labelStyle`, `unselectedLabelStyle`, `labelGap` |
| Focus    | `focusRingRadius`, `focusRingWidth`, `focusRingInset` |

### Motion: `DimplePhysics`

```dart
DimpleTabBar(
  // ...
  physics: DimplePhysics.bouncy.copyWith(
    hopMax: 40,
    liftHeight: 18,
    cup: const SpringSpec(260, .2),   // stiffness, damping ratio
    ripple: const RippleSpec(max: 5),  // or RippleSpec.none
  ),
)
```

Springs, hop height and duration, dip depth, lift, squash amount, take-off
and landing impulses and the ripple wave are all exposed.

### Items

```dart
DimpleItem(
  icon: Icons.inbox_outlined,          // or iconWidget: any widget
  activeIcon: Icons.inbox_rounded,     // or activeIconWidget
  label: 'Inbox',
  tint: Colors.deepOrange,
  badge: const CircleAvatar(radius: 4, backgroundColor: Colors.red),
  semanticLabel: 'Inbox, 2 unread',
  iconColor: Colors.grey,              // per-item override
)
```

### Behaviour

| Parameter            | Default        | |
| -------------------- | -------------- | - |
| `reduceMotion`       | OS setting     | Jump instantly instead of hopping |
| `haptics`            | `true`         | Ticks on take-off and landing |
| `onReselected`       | `null`         | Tapping the active tab, e.g. scroll to top |
| `keyboardNavigation` | `true`         | ← → Home End |
| `wrapAround`         | `true`         | Arrow keys loop around |
| `semanticLabel`      | `'Tab bar'`    | |
| `iconBuilder`        | `null`         | Replace the bar icons |
| `dropIconBuilder`    | `null`         | Replace the icon in the drop |
| `labelBuilder`       | `null`         | Replace each tab's title |

## Example

The [example](example/lib/main.dart) app includes a live customizer with
sliders for every major style and physics value.

## License

MIT
