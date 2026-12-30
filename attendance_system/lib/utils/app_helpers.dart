import 'package:flutter/material.dart';

class AppHelpers {
  AppHelpers._();

  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF1769AA),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  static String formatTime(TimeOfDay? time) {
    if (time == null) return '-';
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  static String titleCase(String value) {
    if (value.trim().isEmpty) return value;
    return value
        .trim()
        .split(RegExp(r'\s+'))
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }

  static String attendancePercentage(num present, num total) {
    if (total <= 0) return '0.0%';
    return '${((present / total) * 100).toStringAsFixed(1)}%';
  }

  static Color attendanceColor(String status) {
    switch (status.toUpperCase()) {
      case 'PRESENT':
      case 'ACTIVE':
        return const Color(0xFF168653);
      case 'ABSENT':
      case 'CLOSED':
      case 'EXPIRED':
        return const Color(0xFFD64545);
      case 'SCHEDULED':
        return const Color(0xFFB7791F);
      default:
        return const Color(0xFF64748B);
    }
  }
}
