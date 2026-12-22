import 'package:material_ui/material_ui.dart';

import 'screens/control_screen.dart';
import 'screens/home_screen.dart';
import 'screens/keyboard_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/voice_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/app_controller_scope.dart';
import 'widgets/app_shell.dart';

class TapfreeApp extends StatelessWidget {
  const TapfreeApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final highContrast = controller.settings.highContrast;
        return MaterialApp(
          title: 'Tapfree',
          debugShowCheckedModeBanner: false,
          themeMode: controller.settings.themeMode,
          theme: AppTheme.light(highContrast: highContrast),
          darkTheme: AppTheme.dark(highContrast: highContrast),
          home: AppControllerScope(
            controller: controller,
            child: AppShell(
              controller: controller,
              screens: const [
                HomeScreen(),
                ControlScreen(),
                KeyboardScreen(),
                VoiceScreen(),
                SettingsScreen(),
              ],
            ),
          ),
        );
      },
    );
  }
}
