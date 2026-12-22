import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';

/// Makes [AppController] available to all screens and widgets.
class AppControllerScope extends InheritedNotifier<AppController> {
  const AppControllerScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppControllerScope>();
    assert(scope?.notifier != null, 'No AppControllerScope in context');
    return scope!.notifier!;
  }
}
