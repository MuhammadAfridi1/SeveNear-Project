import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/ui.dart';
import '../providers/onboarding_provider.dart';

/// Content of one onboarding slide.
class _Slide {
  const _Slide({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.chips,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  /// Little floating labels around the illustration.
  final List<(IconData, String)> chips;
}

const _slides = [
  _Slide(
    icon: Icons.travel_explore_rounded,
    color: AppColors.primary,
    title: 'Find trusted pros\nnear you',
    body: 'Electricians, plumbers, AC technicians and more, all in your city.',
    chips: [
      (Icons.bolt_rounded, 'Electrician nearby'),
      (Icons.water_drop_rounded, 'Plumber in Peshawar'),
    ],
  ),
  _Slide(
    icon: Icons.event_available_rounded,
    color: Color(0xFFFF7A50),
    title: 'Book in\na few taps',
    body: 'Pick a day and time, add your address and send the request.',
    chips: [
      (Icons.schedule_rounded, 'Tomorrow · 10:00 AM'),
      (Icons.check_circle_rounded, 'Request sent'),
    ],
  ),
  _Slide(
    icon: Icons.verified_user_rounded,
    color: Color(0xFF0E9F6E),
    title: 'Verified. Reliable.\nLocal.',
    body: 'Every provider is approved by our team before they can list a service.',
    chips: [
      (Icons.verified_rounded, 'Admin-verified'),
      (Icons.payments_outlined, 'Prices up front'),
    ],
  ),
];

/// First-run walkthrough shown after the splash (3 slides).
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<OnboardingProvider>().complete();
    if (mounted) context.go(AppRoutes.welcome);
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final insets = context.pageInsets;
    return AnnotatedRegion(
      value: StatusBarStyle.darkIcons,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              // ---- Top bar: logo + skip ----
              Padding(
                padding: insets.copyWith(top: Space.xs),
                child: Row(
                  children: [
                    const Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: ServeNearLogo(size: 30),
                      ),
                    ),
                    // Keeps the layout stable on the last slide.
                    Visibility(
                      visible: !_isLast,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: TextButton(onPressed: _finish, child: const Text('Skip')),
                    ),
                  ],
                ),
              ),
              // ---- Slides ----
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
                ),
              ),
              // ---- Dots + button ----
              Padding(
                padding: insets.copyWith(top: Space.md, bottom: Space.lg),
                child: Row(
                  children: [
                    _Dots(count: _slides.length, index: _index),
                    const Gap(Space.md),
                    Expanded(
                      child: AppButton.primary(
                        label: _isLast ? 'Get started' : 'Next',
                        icon: _isLast ? null : Icons.arrow_forward_rounded,
                        onPressed: _next,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: context.pageInsets,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Gap(Space.md),
          // Illustration takes up to ~45% of the screen height.
          SizedBox(
            height: (context.screenHeight * 0.42).clamp(180.0, 380.0),
            child: _SlideArt(slide: slide),
          ),
          const Gap(Space.xl),
          Text(slide.title, style: AppText.display),
          const Gap(Space.sm),
          Text(slide.body, style: AppText.body.copyWith(fontSize: 15)),
        ],
      ),
    );
  }
}

/// Code-drawn illustration: a big icon tile on soft circles, with two
/// floating labels.
class _SlideArt extends StatelessWidget {
  const _SlideArt({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final color = slide.color;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest.shortestSide;
        return Container(
          decoration: BoxDecoration(
            color: Color.lerp(color, Colors.white, 0.93),
            borderRadius: BorderRadius.circular(Radii.xl),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              _Circle(size: size * 0.95, color: Color.lerp(color, Colors.white, 0.86)!),
              _Circle(size: size * 0.66, color: Color.lerp(color, Colors.white, 0.76)!),
              Transform.rotate(
                angle: -0.08,
                child: Container(
                  width: size * 0.38,
                  height: size * 0.38,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(size * 0.1),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Icon(slide.icon, color: Colors.white, size: size * 0.2),
                ),
              ),
              Align(
                alignment: const Alignment(-0.85, -0.72),
                child: _FloatingChip(icon: slide.chips[0].$1, label: slide.chips[0].$2, color: color),
              ),
              Align(
                alignment: const Alignment(0.85, 0.74),
                child: _FloatingChip(icon: slide.chips[1].$1, label: slide.chips[1].$2, color: color),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const Gap(6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.label.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page indicator; the active dot stretches into a pill.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(right: 6),
            width: i == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
