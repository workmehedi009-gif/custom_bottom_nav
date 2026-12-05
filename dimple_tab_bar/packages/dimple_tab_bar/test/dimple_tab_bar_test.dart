import 'package:dimple_tab_bar/dimple_tab_bar.dart';
import 'package:dimple_tab_bar/src/dimple_physics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('physics', () {
    test('spring settles on its target', () {
      final s = Spring(DimplePhysics.standard.cup)..target = 1;
      for (var i = 0; i < 300; i++) {
        s.step(1 / 60);
      }
      expect(s.value, closeTo(1, .01));
      expect(s.isAtRest, isTrue);
    });

    test('ripple is zero ahead of the wave front and bounded', () {
      final r = [Ripple(origin: 100, strength: 1, born: 0)];
      // After 0.1s the front has travelled 52px.
      expect(rippleAt(200, .1, r), 0);
      for (var x = 0.0; x < 400; x += 3) {
        expect(
          rippleAt(x, .1, r).abs(),
          lessThanOrEqualTo(const RippleSpec().max),
        );
      }
    });

    test('hop arc grows with distance and caps at max', () {
      expect(hopArc(0), DimplePhysics.standard.hopBase);
      expect(hopArc(10000), DimplePhysics.standard.hopMax);
    });
  });

  group('style & physics', () {
    test('style equality covers every field', () {
      const a = DimpleStyle.dark();
      expect(a.copyWith(rim: Colors.red), isNot(a));
      expect(a.copyWith(shadowBlur: 3), isNot(a));
      expect(a.copyWith(), a);
    });

    test('style lerp hits both ends', () {
      const a = DimpleStyle.dark();
      const b = DimpleStyle.light();
      expect(a.lerp(b, 0).barTopColor, a.barTopColor);
      expect(a.lerp(b, 1).barTopColor, b.barTopColor);
    });

    test('ripples can be turned off', () {
      final r = [Ripple(origin: 0, strength: 1, born: 0)];
      expect(rippleAt(10, .1, r, RippleSpec.none), 0);
    });
  });

  testWidgets('style, physics and item count change mid-animation', (
    tester,
  ) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.bySemanticsLabel('T4'));
    await tester.pump(const Duration(milliseconds: 100));

    final host = tester.state<_HostState>(find.byType(_Host));
    host.update(() {
      host.physics = DimplePhysics.bouncy;
      host.style = const DimpleStyle.light().copyWith(
        barHeight: 80,
        dropRadius: 28,
        showLabels: false,
      );
    });
    await tester.pump(const Duration(milliseconds: 50));

    host.update(() {
      host.count = 3;
      host.index = 1;
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('T4'), findsNothing);

    await tester.tap(find.bySemanticsLabel('T2'));
    await tester.pumpAndSettle();
    expect(host.index, 2);
  });

  testWidgets('arrow keys move between tabs', (tester) async {
    await tester.pumpWidget(const _Host());
    final host = tester.state<_HostState>(find.byType(_Host));
    await tester.tap(find.bySemanticsLabel('T0'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(host.index, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(host.index, 4);
  });

  testWidgets('reselecting calls onReselected', (tester) async {
    var reselected = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DimpleTabBar(
            items: const DimpleTabItems(
              DimpleItem(icon: Icons.home, label: 'A', tint: Colors.red),
              DimpleItem(icon: Icons.star, label: 'B', tint: Colors.blue),
            ),
            currentIndex: 0,
            onChanged: (_) {},
            onReselected: (i) => reselected = i,
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('A'));
    expect(reselected, 0);
  });

  testWidgets('works with reduce motion', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: _Host(),
      ),
    );
    await tester.tap(find.bySemanticsLabel('T3'));
    await tester.pump();
    expect(tester.state<_HostState>(find.byType(_Host)).index, 3);
  });

  group('item limits', () {
    const a = DimpleItem(icon: Icons.home, label: 'A', tint: Colors.red);

    test('fromList accepts 2 to 6 items', () {
      for (var n = 2; n <= 6; n++) {
        expect(DimpleTabItems.fromList(List.filled(n, a)).length, n);
      }
    });

    test('fromList rejects fewer than 2 or more than 6', () {
      expect(() => DimpleTabItems.fromList([a]), throwsArgumentError);
      expect(
        () => DimpleTabItems.fromList(List.filled(7, a)),
        throwsArgumentError,
      );
    });

    test('length and list skip empty slots', () {
      const items = DimpleTabItems(a, a, a);
      expect(items.length, 3);
      expect(items.list.length, 3);
    });
  });

  testWidgets('every tab shows its title under the icon', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const _Host());
    final host = tester.state<_HostState>(find.byType(_Host));
    host.update(() => host.count = 6);
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      final title = find.text('T$i');
      expect(title, findsOneWidget);
      final icon = find.descendant(
        of: find.ancestor(of: title, matching: find.byType(Column)).first,
        matching: find.byType(Icon),
      );
      if (i != host.index) {
        expect(tester.getCenter(icon).dy, lessThan(tester.getCenter(title).dy));
      }
    }
    expect(tester.takeException(), isNull);
  });
}

class _Host extends StatefulWidget {
  const _Host();
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int index = 0;
  int count = 5;
  DimpleStyle style = const DimpleStyle.dark();
  DimplePhysics physics = DimplePhysics.standard;

  void update(VoidCallback fn) => setState(fn);

  @override
  Widget build(BuildContext context) {
    final items = [
      for (var i = 0; i < count; i++)
        DimpleItem(icon: Icons.circle, label: 'T$i', tint: Colors.amber),
    ];
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: DimpleTabBar(
            items: DimpleTabItems.fromList(items),
            currentIndex: index,
            onChanged: (i) => setState(() => index = i),
            style: style,
            physics: physics,
            haptics: false,
          ),
        ),
      ),
    );
  }
}
