import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:transom/controllers/app_controller.dart';
import 'package:transom/data.dart';
import 'package:transom/di/locator.dart';
import 'package:transom/main.dart';

Future<void> open(WidgetTester t, Size size) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await resetLocator();
  setupLocator();
  await t.pumpWidget(const TransomApp());
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> goBoard(WidgetTester t) async {
  await t.tap(find.byTooltip('Board'));
  await t.pump(const Duration(milliseconds: 600));
  await t.pump(const Duration(milliseconds: 100));
}

Finder cardFinder(String title) =>
    find.descendant(of: find.byType(Card0), matching: find.text(title));

// Marker so tests can find board cards only (the dashboard shows the same titles).
typedef Card0 = Draggable<Issue>;

void main() {
  reactivityTest();
  controllerTests();
  insertTest();
  for (final size in const [Size(1400, 900), Size(390, 844)]) {
    testWidgets('all tabs render at $size', (t) async {
      await open(t, size);
      expect(find.textContaining('Mara'), findsWidgets);
      for (final label in ['Board', 'Epics', 'Today']) {
        final f = find.byTooltip(label).evaluate().isNotEmpty ? find.byTooltip(label) : find.text(label).last;
        await t.tap(f);
        await t.pump(const Duration(milliseconds: 600));
      }
    });
  }

  testWidgets('desktop: mouse drag moves a card In review -> Done instantly', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await open(t, const Size(1400, 900));
    await goBoard(t);
    addTearDown(() {});
    final card = cardFinder('iOS widget: quick capture');
    expect(card, findsOneWidget);
    final g = await t.startGesture(t.getCenter(card), kind: PointerDeviceKind.mouse);
    for (var k = 0; k < 12; k++) {
      await g.moveBy(const Offset(18, 6));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('WID-31 done'), findsOneWidget);
    expect(find.textContaining('Drop to move'), findsNothing);
    await t.pump(const Duration(seconds: 5));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('touch: long-press drag moves a card To do -> In progress', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await open(t, const Size(1400, 900));
    await goBoard(t);
    final card = LongPressFinder.of('Regression pass for 4.2');
    final g = await t.startGesture(t.getCenter(card));
    await t.pump(const Duration(milliseconds: 300));
    for (var k = 0; k < 12; k++) {
      await g.moveBy(const Offset(25, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('PLAT-192 moved to In progress'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    debugDefaultTargetPlatformOverride = null;
  });
}

void insertTest() {
  testWidgets('drop a card between two cards in another column', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await open(t, const Size(1400, 900));
    await goBoard(t);
    final card = cardFinder('Regression pass for 4.2'); // To do
    final target = cardFinder('Photo uploads resume after app restart'); // In progress, 2nd card
    final targetTop = t.getTopLeft(target).dy;
    final targetCenter = t.getCenter(target);
    final g = await t.startGesture(t.getCenter(card), kind: PointerDeviceKind.mouse);
    await g.moveBy(const Offset(10, 0));
    await t.pump(const Duration(milliseconds: 16));
    // lower half of the target card => insert after it
    await g.moveTo(Offset(targetCenter.dx, targetCenter.dy + 25));
    await t.pump(const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, 1));
    await t.pump(const Duration(milliseconds: 50));
    await g.up();
    await t.pump(const Duration(milliseconds: 600));
    final moved = t.getTopLeft(cardFinder('Regression pass for 4.2')).dy;
    final before = t.getTopLeft(cardFinder('Proration for mid-cycle upgrades')).dy;
    final after = t.getTopLeft(cardFinder('Photo uploads resume after app restart')).dy;
    expect(targetTop, lessThan(moved));
    expect(after, lessThan(moved)); // placed below "Photo uploads…"
    expect(moved, lessThan(before)); // …but above "Proration…" (not at the end)
    await t.pump(const Duration(seconds: 5));
    debugDefaultTargetPlatformOverride = null;
  });
}

class LongPressFinder {
  static Finder of(String title) => find.descendant(of: find.byType(LongPressDraggable<Issue>), matching: find.text(title));
}

void controllerTests() {
  test('controller is registered once and moves cards', () async {
    await resetLocator();
    setupLocator();
    setupLocator(); // idempotent
    final c = getIt<AppController>();
    expect(identical(c, getIt<AppController>()), isTrue);
    final before = c.by(Status.done).length;
    final card = c.by(Status.todo).first;
    c.move(card, Status.done);
    expect(c.by(Status.done).length, before + 1);
    expect(c.toast.value, contains('done'));
    c.undoToast();
    expect(c.by(Status.done).length, before);
    expect(c.toast.value, isNull);
    c.toggleTheme();
    expect(c.dark.value, isFalse);
    await resetLocator();
  });
}

void reactivityTest() {
  testWidgets('UI reacts to controller: theme, filter, focus timer', (t) async {
    await open(t, const Size(1400, 900));
    final c = getIt<AppController>();

    // theme
    await t.tap(find.byTooltip('Toggle theme'));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400)); // theme animation runs after the rebuild frame
    expect(c.dark.value, isFalse);
    expect(Theme.of(t.element(find.byType(Scaffold).first)).brightness, Brightness.light);

    // focus timer
    await t.tap(find.text('Start focus'));
    await t.pump(const Duration(seconds: 3));
    expect(c.running.value, isTrue);
    expect(find.text('24:57'), findsWidgets);
    c.resetFocus();
    await t.pump();

    // board filter
    await goBoard(t);
    expect(find.text('Regression pass for 4.2'), findsWidgets);
    c.setQuery('zzzz');
    await t.pump();
    expect(find.text('Regression pass for 4.2'), findsNothing);
    c.setQuery('');
    await t.pump();
    expect(find.text('Regression pass for 4.2'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
  });
}
