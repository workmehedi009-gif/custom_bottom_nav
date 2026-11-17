import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

enum OtpStatus { idle, checking, error, success }

/// Owns ALL state and logic of the OTP screen: input, verification, timer
/// and every animation controller. The view only renders and forwards taps.
class OtpController extends GetxController with GetTickerProviderStateMixin {
  static const correctCode = '270364';
  static const length = 6;
  static const resendSeconds = 30;

  // ── input ──────────────────────────────────────────────────────────────
  final textController = TextEditingController();
  final focusNode = FocusNode();

  // ── reactive state ─────────────────────────────────────────────────────
  final text = ''.obs;
  final status = OtpStatus.idle.obs;
  final remaining = resendSeconds.obs;

  // ── animations ─────────────────────────────────────────────────────────
  late final AnimationController shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 450));
  late final AnimationController success = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 4200));
  late final AnimationController banner = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 450));
  late final AnimationController caret = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 530));

  Timer? _timer;

  bool get isSuccess => status.value == OtpStatus.success;

  /// The "Continue" pill shows once the puzzle has merged.
  bool get showContinue => isSuccess && success.value >= 0.76;

  String get statusText => switch (status.value) {
        OtpStatus.checking => 'Checking the code...',
        OtpStatus.error => "That code didn't match. Try again.",
        _ => '',
      };

  String get timerText =>
      'Resend code in 0:${remaining.value.toString().padLeft(2, '0')}';

  @override
  void onInit() {
    super.onInit();
    caret.repeat(reverse: true);
    textController.addListener(_onTextChanged);
    _startTimer();
  }

  @override
  void onReady() {
    super.onReady();
    focusNode.requestFocus();
  }

  @override
  void onClose() {
    _timer?.cancel();
    textController.dispose();
    focusNode.dispose();
    shake.dispose();
    success.dispose();
    banner.dispose();
    caret.dispose();
    super.onClose();
  }

  // ── actions ────────────────────────────────────────────────────────────
  void requestFocus() => focusNode.requestFocus();

  void _startTimer() {
    _timer?.cancel();
    remaining.value = resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      remaining.value = math.max(0, remaining.value - 1);
      if (remaining.value == 0) t.cancel();
    });
  }

  void _onTextChanged() {
    final value = textController.text;
    text.value = value;
    if (status.value == OtpStatus.error && value.isNotEmpty) {
      status.value = OtpStatus.idle;
    }
    if (value.length == length && status.value != OtpStatus.checking) {
      _verify(value);
    }
  }

  Future<void> _verify(String code) async {
    status.value = OtpStatus.checking;
    await Future.delayed(const Duration(milliseconds: 1100));
    if (isClosed) return;
    if (code == correctCode) {
      status.value = OtpStatus.success;
      focusNode.unfocus();
      banner.reverse();
      success.forward(from: 0);
    } else {
      status.value = OtpStatus.error;
      shake.forward(from: 0);
      HapticFeedback.mediumImpact();
      await Future.delayed(const Duration(milliseconds: 700));
      if (isClosed) return;
      textController.clear();
      focusNode.requestFocus();
      banner.forward();
    }
  }

  /// SMS banner "Fill" button: types the code in digit by digit.
  Future<void> fill() async {
    banner.reverse();
    focusNode.requestFocus();
    for (var i = 1; i <= length; i++) {
      await Future.delayed(const Duration(milliseconds: 90));
      if (isClosed) return;
      textController.text = correctCode.substring(0, i);
      textController.selection = TextSelection.collapsed(offset: i);
    }
  }

  /// "Continue" / "Resend code" pill.
  void reset() {
    success.reset();
    textController.clear();
    status.value = OtpStatus.idle;
    _startTimer();
    focusNode.requestFocus();
  }
}
