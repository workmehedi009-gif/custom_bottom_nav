import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidebar_ui_animation/main.dart';

void main() {
  testWidgets('sidebar expands and menu clicks do not throw', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 800));
    await tester.pumpWidget(const SidebarApp());
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    for (final label in ['Torrents', 'Trending Videos', 'Home', 'BTFS', 'Home']) {
      await tester.tap(find.text(label));
      // sample mid-animation frames too
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 25));
      }
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.trending_up_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
