import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'di/locator.dart';
import 'screens/otp_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  runApp(const OtpApp());
}

class OtpApp extends StatelessWidget {
  const OtpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'OTP Verify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const OtpScreen(),
    );
  }
}
