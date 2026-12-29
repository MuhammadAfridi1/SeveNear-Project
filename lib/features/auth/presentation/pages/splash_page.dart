import 'package:flutter/material.dart';

import '../../../../core/ui.dart';

/// Branded splash shown while Firebase restores the previous session.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: StatusBarStyle.lightIcons,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.brandGradient),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                // The logo pops in once.
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 750),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) => Opacity(
                    opacity: value.clamp(0.0, 1.0),
                    child: Transform.scale(scale: 0.6 + 0.4 * value, child: child),
                  ),
                  child: const ServeNearMark(size: 112),
                ),
                const Gap(Space.lg),
                const ServeNearWordmark(size: 38, onDark: true),
                const Gap(Space.xs),
                Text(
                  'Trusted help, right next door',
                  style: AppText.body.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const Spacer(flex: 3),
                SizedBox.square(
                  dimension: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
