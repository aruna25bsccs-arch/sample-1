import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/settings_repository.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await SettingsRepository.open();
  final controller = AppController(repository);
  await controller.initialize();
  runApp(TapfreeApp(controller: controller));
}
