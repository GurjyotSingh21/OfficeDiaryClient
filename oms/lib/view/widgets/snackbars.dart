import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

void showToast(
  BuildContext context,
  String title,
  String description,
  ToastificationType type, {
  Duration duration = const Duration(seconds: 3),
}) {
  toastification.show(
    context: context,
    type: type,
    style: ToastificationStyle.minimal,
    title: Text(title),
    description: Text(description),
    alignment: Alignment.bottomCenter,
    autoCloseDuration: duration,
    // primaryColor: Theme.of(context).colorScheme.primary,
    backgroundColor: Theme.of(context).colorScheme.surface,
    foregroundColor: Theme.of(context).colorScheme.onSurface,
    // boxShadow: [
    //   BoxShadow(
    //     color: Theme.of(context).brightness == Brightness.dark
    //         ? Colors.black.withValues(alpha: 0.3)
    //         : Colors.grey.withValues(alpha: 0.3),
    //     blurRadius: 10,
    //     offset: const Offset(0, 4),
    //   ),
    // ],
    borderRadius: BorderRadius.circular(12),
    padding: const EdgeInsets.all(16),
  );
}
