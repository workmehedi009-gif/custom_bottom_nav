import 'package:dimple_tab_bar/dimple_tab_bar.dart';
import 'package:dimple_tab_bar_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
