## 0.1.0

* Initial release.
* Bottom-navigation layout: every tab shows its icon with its title below;
  the selected title takes the tab's tint.
* `DimpleTabItems` holds 2 to 6 items and the compiler enforces the limit;
  `DimpleTabItems.fromList` checks it at runtime for dynamic lists.
* `DimpleTabBar` with hopping drop, spring-driven dip, squash & stretch and
  edge ripples.
* `DimpleStyle` (also a `ThemeExtension`, animates between themes) exposes
  every colour, size, glow and label setting.
* `DimplePhysics` exposes every spring and timing value, with `standard`,
  `bouncy`, `smooth` and `snappy` presets.
* Custom icon / drop-icon / label builders, badges, haptics, keyboard
  navigation (RTL aware), reduce-motion support and screen-reader semantics.
* All parameters can change at runtime, including mid-animation.
