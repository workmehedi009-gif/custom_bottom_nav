import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/otp_controller.dart';
import '../di/locator.dart';
import '../theme/app_theme.dart';
import '../widgets/code_tile.dart';
import '../widgets/sms_banner.dart';
import '../widgets/success_puzzle.dart';

/// Pure view: renders [OtpController] state (resolved through get_it).
class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  OtpController get c => getIt<OtpController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: c.requestFocus,
        child: Stack(children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _card(),
              ),
            ),
          ),
          _hiddenField(),
          _smsBanner(),
        ]),
      ),
    );
  }

  // Hidden text field that captures keyboard input.
  Widget _hiddenField() {
    return Positioned(
      left: -200,
      child: SizedBox(
        width: 10,
        child: Obx(() => TextField(
              controller: c.textController,
              focusNode: c.focusNode,
              readOnly: c.status.value == OtpStatus.checking ||
                  c.status.value == OtpStatus.success,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(OtpController.length),
              ],
            )),
      ),
    );
  }

  Widget _smsBanner() {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: AnimatedBuilder(
          animation: c.banner,
          builder: (_, child) {
            final v = Curves.easeOutBack.transform(c.banner.value);
            return IgnorePointer(
              ignoring: c.banner.value < 0.5,
              child: Opacity(
                opacity: c.banner.value.clamp(0.0, 1.0),
                child: Transform.translate(
                    offset: Offset(0, (1 - v) * -80), child: child),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child:
                  SmsBanner(code: OtpController.correctCode, onFill: c.fill),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.cardEdge, AppColors.card],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.12),
              blurRadius: 60,
              spreadRadius: 4),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Check your phone',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
            children: const [
              TextSpan(text: 'Enter the 6-digit code we sent to '),
              TextSpan(
                  text: '+1 415 ••• 0142',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        _grid(),
        const SizedBox(height: 18),
        _statusLine(),
        const SizedBox(height: 14),
        _resend(),
      ]),
    );
  }

  Widget _statusLine() {
    return SizedBox(
      height: 20,
      child: Obx(() {
        final label = c.isSuccess ? '' : c.statusText;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            label,
            key: ValueKey(label),
            style: TextStyle(
              fontSize: 12.5,
              color: c.status.value == OtpStatus.error
                  ? AppColors.error
                  : AppColors.muted,
            ),
          ),
        );
      }),
    );
  }

  Widget _grid() {
    const spacing = 10.0;
    return Obx(() {
      final text = c.text.value;
      final status = c.status.value;
      final isSuccess = status == OtpStatus.success;
      return AnimatedBuilder(
        animation: Listenable.merge([c.shake, c.success, c.caret]),
        builder: (_, _) {
          final dx =
              math.sin(c.shake.value * math.pi * 6) * (1 - c.shake.value) * 10;
          return Transform.translate(
            offset: Offset(dx, 0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(22),
              ),
              child: LayoutBuilder(builder: (_, box) {
                final cell = (box.maxWidth - spacing * 2) / 3;
                return SizedBox(
                  height: cell * 2 + spacing,
                  child: isSuccess
                      ? SuccessPuzzle(
                          t: c.success.value, digits: OtpController.correctCode)
                      : GridView.count(
                          crossAxisCount: 3,
                          mainAxisSpacing: spacing,
                          crossAxisSpacing: spacing,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (var i = 0; i < OtpController.length; i++)
                              CodeTile(
                                char: i < text.length ? text[i] : '',
                                active: status == OtpStatus.idle &&
                                    i ==
                                        math.min(text.length,
                                            OtpController.length - 1),
                                error:
                                    status == OtpStatus.error && i < text.length,
                                checking: status == OtpStatus.checking,
                                caretOn: c.caret.value > 0.4,
                              ),
                          ],
                        ),
                );
              }),
            ),
          );
        },
      );
    });
  }

  Widget _resend() {
    return Obx(() {
      final success = c.isSuccess;
      final ready = c.remaining.value == 0;
      return AnimatedBuilder(
        animation: c.success,
        builder: (_, _) {
          final cont = c.showContinue;
          final label = cont
              ? 'Continue'
              : (success || ready)
                  ? 'Resend code'
                  : c.timerText;
          return InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: cont || (!success && ready) ? c.reset : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(
                  horizontal: cont ? 40 : 18, vertical: 10),
              decoration: BoxDecoration(
                color:
                    cont ? Colors.white : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (!cont) ...[
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      value: (ready || success)
                          ? 1
                          : c.remaining.value / OtpController.resendSeconds,
                      color: AppColors.accent,
                      backgroundColor: Colors.white12,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: cont ? FontWeight.w700 : FontWeight.w400,
                        color: cont ? Colors.black : Colors.white70),
                  ),
                ),
              ]),
            ),
          );
        },
      );
    });
  }
}
