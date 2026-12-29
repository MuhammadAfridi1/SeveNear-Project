import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// The visual style of an [AppButton].
enum ButtonStyleKind { primary, secondary, outline, danger }

/// The app's main button.
///
/// ```dart
/// AppButton.primary(label: 'Book now', onPressed: _book)
/// AppButton.secondary(label: 'Edit', icon: Icons.edit, onPressed: _edit)
/// AppButton.danger(label: 'Cancel', onPressed: _cancel, loading: busy)
/// ```
/// Set `loading: true` to show a spinner and block taps.
/// Set `compact: true` for a smaller button inside cards.
class AppButton extends StatelessWidget {
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.compact = false,
  }) : kind = ButtonStyleKind.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.compact = false,
  }) : kind = ButtonStyleKind.secondary;

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.compact = false,
  }) : kind = ButtonStyleKind.outline;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.compact = false,
  }) : kind = ButtonStyleKind.danger;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool compact;
  final ButtonStyleKind kind;

  static final _compactText =
      AppText.label.copyWith(fontSize: 14, fontWeight: FontWeight.w700);

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (kind) {
      ButtonStyleKind.primary => (AppColors.primary, Colors.white),
      ButtonStyleKind.secondary => (AppColors.primarySoft, AppColors.primary),
      ButtonStyleKind.outline => (Colors.transparent, AppColors.ink),
      ButtonStyleKind.danger => (AppColors.dangerSoft, AppColors.danger),
    };
    final height = compact ? 44.0 : AppTheme.buttonHeight;

    final content = loading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 18 : 20),
                const Gap(Space.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final onTap = loading ? null : onPressed;

    if (kind == ButtonStyleKind.outline) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(64, height),
          textStyle: compact ? _compactText : null,
        ),
        child: content,
      );
    }

    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        minimumSize: Size(64, height),
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.55),
        disabledForegroundColor: foreground.withValues(alpha: 0.85),
        textStyle: compact ? _compactText : null,
        elevation: 0,
      ),
      child: content,
    );
  }
}

/// Round icon button (back, profile, add…). White on light screens, glassy
/// on the gradient headers (`onDark: true`).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onDark = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: onDark
            ? Colors.white.withValues(alpha: 0.16)
            : AppColors.surface,
        shape: CircleBorder(
          side: onDark
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppTheme.minTouchTarget,
            child: Icon(
              icon,
              size: 22,
              color: onDark ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
