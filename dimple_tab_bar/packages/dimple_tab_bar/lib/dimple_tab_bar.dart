/// A liquid bottom tab bar: a glossy drop hops between dips in the bar,
/// squashes as it lands and sends a ripple along the top edge.
///
/// ```dart
/// DimpleTabBar(
///   items: const [
///     DimpleItem(icon: Icons.home_outlined, label: 'Home', tint: Colors.amber),
///     DimpleItem(icon: Icons.person_outline, label: 'Me', tint: Colors.teal),
///   ],
///   currentIndex: index,
///   onChanged: (i) => setState(() => index = i),
/// )
/// ```
library;

export 'src/dimple_physics.dart' show DimplePhysics, SpringSpec, RippleSpec;
export 'src/dimple_style.dart';
export 'src/dimple_tab_bar.dart';
