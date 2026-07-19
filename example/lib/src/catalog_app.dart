import 'package:flutter/material.dart';

import 'pages/accessibility_page.dart';
import 'pages/grid_demo_page.dart';
import 'pages/list_demo_page.dart';

class AccessibleReorderCatalogApp extends StatefulWidget {
  const AccessibleReorderCatalogApp({super.key});

  @override
  State<AccessibleReorderCatalogApp> createState() {
    return _AccessibleReorderCatalogAppState();
  }
}

class _AccessibleReorderCatalogAppState
    extends State<AccessibleReorderCatalogApp> {
  ThemeMode _themeMode = ThemeMode.system;
  bool _forceHighContrast = false;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6750A4);
    return MaterialApp(
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            highContrast: mediaQuery.highContrast || _forceHighContrast,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      debugShowCheckedModeBanner: false,
      highContrastDarkTheme: _theme(Brightness.dark, seed, highContrast: true),
      highContrastTheme: _theme(Brightness.light, seed, highContrast: true),
      theme: _theme(Brightness.light, seed),
      darkTheme: _theme(Brightness.dark, seed),
      themeMode: _themeMode,
      title: 'accessible_reorder catalog',
      home: CatalogShell(
        forceHighContrast: _forceHighContrast,
        themeMode: _themeMode,
        onHighContrastChanged: (value) {
          setState(() => _forceHighContrast = value);
        },
        onThemeModeChanged: (mode) {
          setState(() => _themeMode = mode);
        },
      ),
    );
  }

  ThemeData _theme(
    Brightness brightness,
    Color seed, {
    bool highContrast = false,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      contrastLevel: highContrast ? 1 : 0,
    );
    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      useMaterial3: true,
      cardTheme: CardThemeData(
        clipBehavior: Clip.antiAlias,
        elevation: highContrast ? 1 : 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: highContrast
                ? scheme.outline
                : scheme.outlineVariant.withValues(alpha: 0.7),
            width: highContrast ? 2 : 1,
          ),
        ),
      ),
    );
  }
}

class CatalogShell extends StatefulWidget {
  const CatalogShell({
    required this.themeMode,
    required this.forceHighContrast,
    required this.onThemeModeChanged,
    required this.onHighContrastChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final bool forceHighContrast;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<bool> onHighContrastChanged;

  @override
  State<CatalogShell> createState() => _CatalogShellState();
}

class _CatalogShellState extends State<CatalogShell> {
  int _selectedIndex = 0;

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.view_list_outlined),
      selectedIcon: Icon(Icons.view_list),
      label: 'List',
    ),
    NavigationDestination(
      icon: Icon(Icons.grid_view_outlined),
      selectedIcon: Icon(Icons.grid_view),
      label: 'Grid',
    ),
    NavigationDestination(
      icon: Icon(Icons.accessibility_new_outlined),
      selectedIcon: Icon(Icons.accessibility_new),
      label: 'Accessibility',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final body = IndexedStack(
          index: _selectedIndex,
          children: const [ListDemoPage(), GridDemoPage(), AccessibilityPage()],
        );
        return Scaffold(
          appBar: AppBar(
            titleSpacing: wide ? 24 : null,
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.swap_vert_circle_outlined),
                SizedBox(width: 12),
                Flexible(child: Text('accessible_reorder')),
              ],
            ),
            actions: [
              IconButton(
                isSelected: widget.forceHighContrast,
                onPressed: () {
                  widget.onHighContrastChanged(!widget.forceHighContrast);
                },
                selectedIcon: const Icon(Icons.contrast),
                tooltip: 'Toggle high contrast preview',
                icon: const Icon(Icons.contrast_outlined),
              ),
              IconButton(
                onPressed: () {
                  widget.onThemeModeChanged(
                    widget.themeMode == ThemeMode.dark
                        ? ThemeMode.light
                        : ThemeMode.dark,
                  );
                },
                tooltip: 'Toggle light and dark theme',
                icon: Icon(
                  widget.themeMode == ThemeMode.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      destinations: [
                        for (final destination in _destinations)
                          NavigationRailDestination(
                            icon: destination.icon,
                            selectedIcon: destination.selectedIcon,
                            label: Text(destination.label),
                          ),
                      ],
                      extended: constraints.maxWidth >= 1180,
                      groupAlignment: -0.75,
                      onDestinationSelected: _selectDestination,
                      selectedIndex: _selectedIndex,
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: body),
                  ],
                )
              : body,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  destinations: _destinations,
                  onDestinationSelected: _selectDestination,
                  selectedIndex: _selectedIndex,
                ),
        );
      },
    );
  }

  void _selectDestination(int index) {
    setState(() => _selectedIndex = index);
  }
}
