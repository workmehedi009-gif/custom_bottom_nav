import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CodeTile extends StatelessWidget {
  const CodeTile({
    super.key,
    required this.char,
    required this.active,
    required this.error,
    required this.checking,
    required this.caretOn,
  });

  final String char;
  final bool active;
  final bool error;
  final bool checking;
  final bool caretOn;

  @override
  Widget build(BuildContext context) {
    final border = error
        ? AppColors.error
        : (active || (checking && char.isNotEmpty))
            ? AppColors.accent
            : AppColors.tileEdge.withValues(alpha: 0.6);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: AppColors.tile,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: active || error ? 1.6 : 1),
        boxShadow: [
          if (active || error)
            BoxShadow(
              color: (error ? AppColors.error : AppColors.accent)
                  .withValues(alpha: 0.35),
              blurRadius: 16,
            ),
        ],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        transitionBuilder: (c, a) => ScaleTransition(
          scale: Tween(begin: 0.4, end: 1.0)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          child: FadeTransition(opacity: a, child: c),
        ),
        child: char.isNotEmpty
            ? Text(
                char,
                key: ValueKey(char),
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
              )
            : active
                ? Container(
                    key: const ValueKey('caret'),
                    width: 2,
                    height: 26,
                    color: caretOn ? Colors.white : Colors.transparent)
                : Container(
                    key: const ValueKey('dot'),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.muted.withValues(alpha: 0.6))),
      ),
    );
  }
}
