import 'package:flutter/material.dart';

import 'src/demo/demo_page.dart';

export 'src/dimple/dimple_physics.dart'
    show DimplePhysics, SpringSpec, RippleSpec;
export 'src/dimple/dimple_style.dart';
export 'src/dimple/dimple_tab_bar.dart';

void main() => runApp(const DimpleApp());

class DimpleApp extends StatefulWidget {
  const DimpleApp({super.key});

  @override
  State<DimpleApp> createState() => _DimpleAppState();
}

class _DimpleAppState extends State<DimpleApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dimple Tab Bar',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F2EE),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB238),
          brightness: Brightness.light,
          surface: const Color(0xFFF4F2EE),
          onSurface: const Color(0xFF16171A),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07080B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB238),
          brightness: Brightness.dark,
          surface: const Color(0xFF07080B),
          onSurface: const Color(0xFFF2F2F0),
        ),
      ),
      home: Builder(
        builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return DemoPage(
            isDark: isDark,
            onToggleTheme: () => setState(
              () => _mode = isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          );
        },
      ),
    );
  }
}
