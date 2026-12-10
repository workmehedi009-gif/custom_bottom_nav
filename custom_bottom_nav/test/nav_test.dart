import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glide_nav_bar/glide_nav_bar.dart';

void main() {
  for (final style in NavStyle.values) {
    for (final mode in LabelMode.values) {
      testWidgets('$style / $mode renders and switches tabs', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var idx = 0;
        await tester.pumpWidget(MaterialApp(
          home: StatefulBuilder(builder: (c, set) => Scaffold(
            bottomNavigationBar: GlideNavBar(
              currentIndex: idx,
              onTap: (i) => set(() => idx = i),
              config: NavConfig(style: style, labelMode: mode),
              items: const [
                NavItem(icon: Icons.home, label: 'Home'),
                NavItem(icon: Icons.search, label: 'Search'),
                NavItem(icon: Icons.chat, label: 'Chat', badge: 3),
                NavItem(icon: Icons.person, label: 'Me'),
              ],
            ),
          )),
        ));
        await tester.tapAt(const Offset(365, 790));
        await tester.pumpAndSettle();
        expect(idx, 3);
      });
    }
  }
}
