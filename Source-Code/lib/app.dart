import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/maps/presentation/screens/maps_screen.dart';
import 'features/markets/presentation/screens/markets_screen.dart';
import 'features/onboarding/presentation/providers/onboarding_provider.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/search/presentation/screens/search_screen.dart';
import 'shared/providers/app_providers.dart';

class WeeklyByteApp extends ConsumerWidget {
  const WeeklyByteApp({super.key});

  static const List<Widget> _destinations = [
    HomeScreen(),
    MarketsScreen(),
    SearchScreen(),
    MapsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final selectedIndex = ref.watch(selectedTabProvider);
    final stage = ref.watch(appStageProvider);

    final Widget activeView = switch (stage) {
      AppStage.splash => const SplashScreen(key: ValueKey('splash')),
      AppStage.onboarding =>
        const OnboardingScreen(key: ValueKey('onboarding')),
      AppStage.home => Scaffold(
          key: const ValueKey('home'),
          body: IndexedStack(index: selectedIndex, children: _destinations),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) =>
                ref.read(selectedTabProvider.notifier).select(index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Markets',
              ),
              NavigationDestination(
                icon: Icon(Icons.search_outlined),
                selectedIcon: Icon(Icons.search),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map),
                label: 'Maps',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
    };

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: activeView,
      ),
    );
  }
}

/// Preserved alias for backwards compatibility with earlier template references.
typedef RainWaterApp = WeeklyByteApp;
