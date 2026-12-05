# Dimple Tab Bar

A tab bar with a drop of water in it. A coloured drop hops between dips in
the bar, squashes as it lands and sends a ripple along the top edge.

Built in pure Flutter (no packages), so it runs on **Android, iOS, Web,
macOS, Windows and Linux**.

## Run

```bash
flutter run -d chrome      # web
flutter run -d macos       # or windows / linux
flutter run                # connected Android / iOS device
```

## How it works

- **One path per frame.** The bar's top edge is sampled every pixel from the
  rounded corners, a spring-driven dip and the travelling ripples
  (`buildBarPath`). The same path fills the bar and then clips the tinted glow
  inside it.
- **Springs** (`[stiffness, dampingRatio]`, semi-implicit Euler at 240 Hz):
  - `LIFT [260, .62]`: the drop rising out of the dip
  - `CUP [320, .28]`: dip depth (under-damped, so it wobbles on landing)
  - `SQUISH [480, .34]`: squash and stretch of the drop
- **Hop arc**: `min(26, 12 + 0.08 × distance)` px.
- **Ripple**: speed 520 px/s, wave 0.11 rad/px, decay 3.2/s, reach 240 px,
  life 1.2 s, max 3.2 px.
- The ticker only runs while something is moving, and stops once everything
  settles.

## Features

- Colour, icon and label hand off smoothly during the hop
- Light and dark themes (`DimpleStyle.light()` / `DimpleStyle.dark()`)
- Reduced motion: follows the OS "remove animations" setting, or set
  `reduceMotion: true`
- Keyboard: Tab to focus, ← → / Home / End to move, Enter / Space to select
- Screen readers: every tab is a selected/unselected button
- Haptics on take-off and landing (mobile)
- Swipe left or right on the page to change tabs (demo)

## Use it in your app

```dart
DimpleTabBar(
  currentIndex: index,
  onChanged: (i) => setState(() => index = i),
  items: const [
    DimpleItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded,
        label: 'Home', tint: Color(0xFFFFB238)),
    DimpleItem(icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded,
        label: 'Explore', tint: Color(0xFF3DDC97)),
    // ...
  ],
)
```

## Structure

```
lib/
  main.dart                       app + themes
  src/dimple/dimple_tab_bar.dart  the widget (layout, keyboard, semantics)
  src/dimple/dimple_simulation.dart  hop state machine + ticker
  src/dimple/dimple_physics.dart  springs, ripples, tuning constants
  src/dimple/dimple_painters.dart bar path, bar painter, drop painter
  src/dimple/dimple_style.dart    colours and sizes
  src/demo/demo_page.dart         showcase screen
test/widget_test.dart             physics + widget tests
```
