import 'package:flutter/material.dart';
import 'screens/board.dart';
import 'screens/dashboard.dart';
import 'screens/epics.dart';
import 'package:get/get.dart';
import 'controllers/app_controller.dart';
import 'di/locator.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator(); // controllers are created here
  runApp(const TransomApp());
}

class TransomApp extends StatelessWidget {
  const TransomApp({super.key});
  @override
  Widget build(BuildContext context) {
    final c = getIt<AppController>();
    return Obx(() => MaterialApp(
          title: 'Transom',
          debugShowCheckedModeBanner: false,
          themeMode: c.dark.value ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(brightness: Brightness.light, useMaterial3: true, colorSchemeSeed: const Color(0xFF7C4DFF), fontFamily: 'Roboto'),
          darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true, colorSchemeSeed: const Color(0xFF7C4DFF), fontFamily: 'Roboto'),
          home: const Shell(),
        ));
  }
}

const _tabs = [
  (Icons.wb_sunny_outlined, 'Today'),
  (Icons.view_kanban_outlined, 'Board'),
  (Icons.public, 'Epics'),
];

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context) => Obx(() {
    final s = getIt<AppController>(), p = Pal.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(a), child: c)),
      child: KeyedSubtree(key: ValueKey(s.tab.value), child: switch (s.tab.value) {
        0 => Dashboard(wide: wide),
        1 => Board(wide: wide),
        _ => Epics(wide: wide),
      }),
    );

    final top = Padding(
      padding: EdgeInsets.fromLTRB(wide ? 28 : 16, 12, wide ? 28 : 16, 12),
      child: Row(children: [
        if (!wide) ...[const _Logo(28), const SizedBox(width: 6), Flexible(child: Text('Transom', overflow: TextOverflow.ellipsis, style: TextStyle(color: p.text, fontWeight: FontWeight.w800, fontSize: 18)))],
        if (wide) Expanded(child: Align(alignment: Alignment.centerLeft, child: Container(
          height: 40, padding: const EdgeInsets.symmetric(horizontal: 14), constraints: const BoxConstraints(maxWidth: 340),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: p.glass, border: Border.all(color: p.glassBorder)),
          child: Row(children: [Icon(Icons.search, size: 16, color: p.sub), const SizedBox(width: 8), Flexible(child: Text('Search issues, epics, people', overflow: TextOverflow.ellipsis, style: TextStyle(color: p.sub, fontSize: 12)))]),
        ))),
        if (!wide) const Spacer(),
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), color: p.glass),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(s.running.value ? Icons.timelapse : Icons.timer_outlined, size: 14, color: p.accent), const SizedBox(width: 6), Text(s.clock, style: TextStyle(color: p.text, fontSize: 12, fontWeight: FontWeight.w700))])),
        const SizedBox(width: 8),
        IconButton(tooltip: 'Toggle theme', onPressed: s.toggleTheme, icon: Icon(s.dark.value ? Icons.light_mode_outlined : Icons.dark_mode_outlined, color: p.text)),
        const Avatar('Mara', size: 32),
      ]),
    );

    final toast = AnimatedPositioned(
      duration: const Duration(milliseconds: 300), curve: Curves.easeOutBack,
      bottom: s.toast.value == null ? -80 : (wide ? 24 : 90), left: 0, right: 0,
      child: Center(child: Glass(radius: 30, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.check_circle, color: Color(0xFF4DD6A0), size: 18), const SizedBox(width: 10),
        Text(s.toast.value ?? '', style: TextStyle(color: p.text, fontSize: 13)),
        TextButton(onPressed: s.undoToast, child: const Text('Undo')),
      ]))),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(children: [
        const Positioned.fill(child: Starfield()),
        SafeArea(child: wide
            ? Row(children: [
                _Rail(p: p, s: s),
                Expanded(child: Column(children: [top, Expanded(child: body)])),
              ])
            : Column(children: [top, Expanded(child: body)])),
        toast,
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(
        backgroundColor: p.dark ? const Color(0xE60B0A2A) : const Color(0xE6FFFFFF),
        selectedIndex: s.tab.value, onDestinationSelected: s.setTab,
        destinations: [for (final t in _tabs) NavigationDestination(icon: Icon(t.$1), label: t.$2)],
      ),
    );
  });
}

class _Rail extends StatelessWidget {
  final Pal p; final AppController s;
  const _Rail({required this.p, required this.s});
  @override
  Widget build(BuildContext context) => Container(
        width: 76, margin: const EdgeInsets.all(12),
        child: Glass(radius: 30, padding: const EdgeInsets.symmetric(vertical: 16), child: Column(children: [
          const _Logo(42),
          const SizedBox(height: 24),
          for (int i = 0; i < _tabs.length; i++)
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Tooltip(message: _tabs[i].$2, child: InkWell(
              borderRadius: BorderRadius.circular(16), onTap: () => s.setTab(i),
              child: AnimatedContainer(duration: const Duration(milliseconds: 250), width: 46, height: 46,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: s.tab.value == i ? p.accent.withValues(alpha: .22) : Colors.transparent, border: s.tab.value == i ? Border.all(color: p.accent.withValues(alpha: .5)) : null),
                child: Icon(_tabs[i].$1, color: s.tab.value == i ? p.accent : p.sub)),
            ))),
          const Spacer(),
          Icon(Icons.settings_outlined, color: p.sub),
        ])),
      );
}

class _Logo extends StatelessWidget {
  final double size;
  const _Logo(this.size);
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * .24),
        child: Image.asset('assets/icon/logo.png', width: size, height: size),
      );
}
