import 'package:get_it/get_it.dart';
import '../controllers/app_controller.dart';

final getIt = GetIt.instance;

/// Registers every controller. Called once from `main()` before `runApp`.
/// Controllers are created here, so widgets never construct them.
void setupLocator() {
  if (getIt.isRegistered<AppController>()) return;
  getIt.registerSingleton<AppController>(
    AppController()..onInit(),
    dispose: (c) => c.onClose(),
  );
}

Future<void> resetLocator() => getIt.reset();
