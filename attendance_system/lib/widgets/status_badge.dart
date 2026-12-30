import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String text;

  const StatusBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final normalized = text.toUpperCase();
    final Color foreground;
    final Color background;

    if (normalized == 'PRESENT' ||
        normalized == 'ACTIVE' ||
        normalized == 'SUCCESS') {
      foreground = const Color(0xFF15803D);
      background = const Color(0xFFDCFCE7);
    } else if (normalized == 'ABSENT' ||
        normalized == 'EXPIRED' ||
        normalized == 'CLOSED' ||
        normalized == 'FAILED') {
      foreground = const Color(0xFFB91C1C);
      background = const Color(0xFFFEE2E2);
    } else {
      foreground = const Color(0xFFB45309);
      background = const Color(0xFFFEF3C7);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
