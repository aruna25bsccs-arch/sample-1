import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfree/app.dart';
import 'package:tapfree/services/settings_repository.dart';
import 'package:tapfree/state/app_controller.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (call) async => false,
    );
  });

  testWidgets('Tapfree app renders bottom navigation and home dashboard',
      (tester) async {
    final repository = await SettingsRepository.open();
    final controller = AppController(repository);
    await controller.initialize();

    await tester.pumpWidget(TapfreeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Tapfree'), findsOneWidget);
    expect(find.text('Hands-free control'), findsOneWidget);
    expect(find.text('Cursor'), findsOneWidget);
    expect(find.text('Keyboard'), findsOneWidget);
    expect(find.text('Voice'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Head sensitivity'), findsOneWidget);
  });
}
