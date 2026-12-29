import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/ui.dart';

/// First screen for signed-out users: brand story + sign up / sign in.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final insets = context.pageInsets;
    return AnnotatedRegion(
      value: StatusBarStyle.lightIcons,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        // Fills the screen on tall phones, scrolls on short ones.
        body: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
                  // ---- Gradient hero ----
                  Expanded(
                    child: GradientHeader(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              ServeNearMark(size: 40, showShadow: false),
                              Gap(Space.xs),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: ServeNearWordmark(size: 24, onDark: true),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: context.isShortScreen ? Space.xl : 56),
                          Text(
                            'Trusted pros,\nright next door.',
                            style: AppText.display.copyWith(
                              color: Colors.white,
                              fontSize: context.isSmallPhone ? 28 : 34,
                            ),
                          ),
                          const Gap(Space.sm),
                          Text(
                            'Book local electricians, plumbers and AC '
                            'technicians in a few taps.',
                            style: AppText.body.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 15,
                            ),
                          ),
                          const Gap(Space.xl),
                          const _ServiceBubbles(),
                        ],
                      ),
                    ),
                  ),
                  // ---- Highlights + actions ----
                  Padding(
                    padding: insets.copyWith(top: Space.xl, bottom: Space.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Highlights(),
                        const Gap(Space.xl),
                        AppButton.primary(
                          label: 'Create an account',
                          onPressed: () => context.go(AppRoutes.register),
                        ),
                        const Gap(Space.sm),
                        AppButton.outline(
                          label: 'I already have an account',
                          onPressed: () => context.go(AppRoutes.login),
                        ),
                        SizedBox(height: MediaQuery.paddingOf(context).bottom),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Row of glassy category icons on the hero.
class _ServiceBubbles extends StatelessWidget {
  const _ServiceBubbles();

  @override
  Widget build(BuildContext context) {
    const keys = ['electrical', 'plumbing', 'ac', 'cleaning', 'painting'];
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final key in keys)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Icon(CategoryStyle.of(key).icon, color: Colors.white, size: 24),
          ),
      ],
    );
  }
}

/// Three short promises under the hero.
class _Highlights extends StatelessWidget {
  const _Highlights();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.verified_rounded, 'Verified\npros'),
      (Icons.payments_outlined, 'Upfront\nprices'),
      (Icons.bolt_rounded, 'Book in\nminutes'),
    ];
    return Row(
      children: [
        for (final (icon, label) in items)
          Expanded(
            child: Column(
              children: [
                IconBox(icon, size: 40),
                const Gap(Space.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
