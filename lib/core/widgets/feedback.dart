import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';

/// Shows a short message at the bottom of the screen.
/// Set [isError] for a red error style.
void showAppSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: isError ? AppColors.danger : AppColors.ink,
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: isError ? Colors.white : const Color(0xFF6EE7B7),
              size: 20,
            ),
            const Gap(Space.sm),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Asks the user to confirm an action. Returns `true` when they confirm.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Not now',
  bool destructive = false,
}) async {
  final color = destructive ? AppColors.danger : AppColors.primary;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Container(
        padding: const EdgeInsets.all(Space.sm),
        decoration: BoxDecoration(
          color: destructive ? AppColors.dangerSoft : AppColors.primarySoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          destructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
          color: color,
        ),
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center, style: AppText.body),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(foregroundColor: AppColors.muted),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(
            minimumSize: const Size(120, 48),
            backgroundColor: color,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Runs a provider action and shows its result to the user.
///
/// [action] returns an error text, or `null` on success (this is what every
/// provider method in the app returns). Returns `true` when it succeeded.
Future<bool> runWithFeedback(
  BuildContext context,
  Future<String?> Function() action, {
  String? successMessage,
}) async {
  final error = await action();
  if (!context.mounted) return error == null;
  if (error != null) {
    showAppSnack(context, error, isError: true);
    return false;
  }
  if (successMessage != null) showAppSnack(context, successMessage);
  return true;
}
