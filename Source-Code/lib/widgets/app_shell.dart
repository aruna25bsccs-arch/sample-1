import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';

const List<NavigationDestination> tapfreeDestinations = [
  NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
  NavigationDestination(icon: Icon(Icons.center_focus_weak_outlined), selectedIcon: Icon(Icons.center_focus_strong), label: 'Cursor'),
  NavigationDestination(icon: Icon(Icons.keyboard_outlined), selectedIcon: Icon(Icons.keyboard), label: 'Keyboard'),
  NavigationDestination(icon: Icon(Icons.mic_none_outlined), selectedIcon: Icon(Icons.mic), label: 'Voice'),
  NavigationDestination(icon: Icon(Icons.tune_outlined), selectedIcon: Icon(Icons.tune), label: 'Settings'),
];

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.controller,
    required this.screens,
  });

  final AppController controller;
  final List<Widget> screens;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colorScheme = Theme.of(context).colorScheme;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Tapfree'),
            centerTitle: false,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: controller.isTracking
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      controller.isTracking
                          ? Icons.visibility
                          : Icons.visibility_off,
                      size: 16,
                      color: controller.isTracking
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      controller.isTracking ? 'Tracking' : 'Paused',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: controller.isTracking
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: IndexedStack(
              index: controller.tabIndex,
              children: screens,
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.tabIndex,
            onDestinationSelected: controller.setTab,
            destinations: tapfreeDestinations,
          ),
        );
      },
    );
  }
}
