import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
class MainWrapper extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const MainWrapper({
    super.key,
    required this.navigationShell,
  });
  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool isSmallWindow = MediaQuery.of(context).size.height < 400;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Theme.of(context).scaffoldBackgroundColor,
        systemNavigationBarIconBrightness: isDarkMode ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: isSmallWindow
            ? null
            : NavigationBarTheme(
                data: NavigationBarThemeData(
                  labelTextStyle: MaterialStateProperty.all(
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ),
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _goBranch,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            indicatorColor: Theme.of(context).primaryColor.withOpacity(0.2),
            elevation: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Symbols.folder_open),
                selectedIcon: Icon(Symbols.folder_open, fill: 1),
                label: 'Local',
              ),
              NavigationDestination(
                icon: Icon(Symbols.home),
                selectedIcon: Icon(Symbols.home, fill: 1),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Symbols.search),
                selectedIcon: Icon(Symbols.search, fill: 1),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Icon(Symbols.download),
                selectedIcon: Icon(Symbols.download, fill: 1),
                label: 'Download',
              ),
            ],
          ),
        ),
      ),
    );
  }
}