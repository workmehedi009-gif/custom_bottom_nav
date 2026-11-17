import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:otp_verify_animation/controllers/otp_controller.dart';
import 'package:otp_verify_animation/di/locator.dart';
import 'package:otp_verify_animation/main.dart';

Future<void> run(WidgetTester t, int ms) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('wrong then Fill then success', (t) async {
    await getIt.reset();
    Get.reset();
    setupLocator();
    await t.pumpWidget(const OtpApp());
    await run(t, 100);
    await t.enterText(find.byType(TextField), '270346');
    await run(t, 1300);
    expect(find.text("That code didn't match. Try again."), findsOneWidget);
    await run(t, 1500);
    await t.tap(find.text('Fill'));
    await run(t, 5500);
    expect(find.text('Continue'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    Get.delete<OtpController>(force: true);
  });
  testWidgets('type correct directly', (t) async {
    await getIt.reset();
    Get.reset();
    setupLocator();
    await t.pumpWidget(const OtpApp());
    await t.enterText(find.byType(TextField), '270364');
    await run(t, 5500);
    expect(find.text('Continue'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    Get.delete<OtpController>(force: true);
  });
}
