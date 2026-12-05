import 'package:dimple_tab_bar/main.dart';
import 'package:dimple_tab_bar/src/dimple/dimple_physics.dart';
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

  testWidgets('tapping a tab moves selection and animation settles', (
    tester,
  ) async {
    await tester.pumpWidget(const DimpleApp());
    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Inbox'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(find.text('Two replies are waiting'), findsOneWidget);
  });

  testWidgets('arrow keys move between tabs', (tester) async {
    await tester.pumpWidget(const DimpleApp());
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Trails, cafés and quiet corners'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(find.text('Your trips and plan'), findsOneWidget);
  });

  testWidgets('works with reduce motion', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: DimpleApp(),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pump();
    expect(find.text('Your trips and plan'), findsOneWidget);
  });

  testWidgets('narrow phone width does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DimpleApp());
    await tester.tap(find.bySemanticsLabel('Saved'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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

  testWidgets('demo customizer changes the bar live', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DimpleApp());
    await tester.tap(find.byTooltip('Customize'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bouncy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Midnight'));
    await tester.pumpAndSettle();
    final bar = tester.widget<DimpleTabBar>(find.byType(DimpleTabBar));
    expect(bar.physics.hopMax, DimplePhysics.bouncy.hopMax);
    expect(bar.style!.barTopColor, const Color(0xFF1E2340));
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
