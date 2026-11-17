import 'package:flutter/material.dart';

class SmsBanner extends StatelessWidget {
  const SmsBanner({super.key, required this.code, required this.onFill});

  final String code;
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2A3A).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 18)],
      ),
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: const Color(0xFF34C759),
              borderRadius: BorderRadius.circular(9)),
          child: const Icon(Icons.chat_bubble, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Messages · now',
                  style: TextStyle(fontSize: 11, color: Colors.white54)),
              Text("$code is your sign-in code. Don't share it.",
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: onFill,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            minimumSize: const Size(46, 30),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          child: const Text('Fill', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
