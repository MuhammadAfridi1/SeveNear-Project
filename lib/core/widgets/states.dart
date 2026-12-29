import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import 'buttons.dart';

/// Placeholder cards that gently pulse while data loads (like most top
/// apps do instead of a bare spinner).
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.count = 3, this.itemHeight = 96});

  final int count;
  final double itemHeight;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: FadeTransition(
        opacity: _pulse,
        child: Column(
          children: [
            for (var i = 0; i < widget.count; i++)
              Container(
                height: widget.itemHeight,
                margin: const EdgeInsets.only(bottom: Space.sm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(Radii.lg),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Friendly message for empty lists and errors, with an optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxl, horizontal: Space.md),
      child: Column(
        children: [
          // Icon inside two soft rings.
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color(0xFFF4F2FF),
              shape: BoxShape.circle,
            ),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
          ),
          const Gap(Space.md),
          Text(title, textAlign: TextAlign.center, style: AppText.title),
          if (message != null) ...[
            const Gap(Space.xs),
            Text(message!, textAlign: TextAlign.center, style: AppText.body),
          ],
          if (actionLabel != null) ...[
            const Gap(Space.lg),
            SizedBox(
              width: 220,
              child: AppButton.secondary(
                label: actionLabel!,
                onPressed: onAction,
                compact: true,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
