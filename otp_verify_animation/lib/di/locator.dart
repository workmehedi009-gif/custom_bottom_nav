import 'package:get/get.dart';
import 'package:get_it/get_it.dart';

import '../controllers/otp_controller.dart';

final getIt = GetIt.instance;

/// Registers dependencies. Controllers are created (and their GetX lifecycle
/// `onInit`/`onReady` started) here, then resolved anywhere via `getIt`.
void setupLocator() {
  getIt.registerLazySingleton<OtpController>(() => Get.put(OtpController()));
}
