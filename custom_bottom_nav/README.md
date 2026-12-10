# glide_nav_bar

An animated Flutter bottom navigation bar with **six switchable styles**:
liquid glass, neon lens, bounce, neon wave, spotlight and floating button.

## Usage

```dart
import 'package:glide_nav_bar/glide_nav_bar.dart';

GlideNavBar(
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
  config: const NavConfig(style: NavStyle.liquidGlass),
  items: const [
    NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    NavItem(icon: Icons.favorite_border_rounded, label: 'Likes'),
    NavItem(icon: Icons.notifications_none_rounded, label: 'Alerts', badge: 3),
  ],
)
```

## Customisation

`NavConfig` controls style, label mode (`always`, `selectedOnly`, `never`),
colors, gradient, height, margin, radius, icon/label size, shadow, haptics,
animation duration and curve. Use `copyWith` to tweak at runtime.

See the [example](example/) app for a live playground.
