import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';

import '../layout/responsive.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text.dart';
import 'buttons.dart';

/// The standard screen layout. Almost every page is an [AppPage].
///
/// It takes care of the boring-but-important parts for you:
/// * scrolling, safe areas (notches, gesture bar) and the keyboard
/// * readable content width on tablets, foldables and landscape
/// * an optional back button, big title, actions and pull-to-refresh
/// * an optional full-width [header] (e.g. the gradient on Home)
/// * an optional sticky [bottomBar] (e.g. "Book now")
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.header,
    required this.children,
    this.bottomBar,
    this.floatingActionButton,
    this.onRefresh,
  });

  final String? title;
  final String? subtitle;

  /// Shows a back button when set.
  final VoidCallback? onBack;

  /// Small buttons on the right of the title (usually [CircleIconButton]s).
  final List<Widget> actions;

  /// Full-width widget above the content, e.g. a [GradientHeader].
  final Widget? header;

  /// The page content, laid out top to bottom.
  final List<Widget> children;

  /// Sticky area at the bottom of the screen, e.g. the main action.
  final Widget? bottomBar;
  final Widget? floatingActionButton;

  /// Enables pull-to-refresh.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final hasHeader = header != null;
    final showTitleBar = title != null || onBack != null || actions.isNotEmpty;
    final bottomSafeArea =
        bottomBar == null ? MediaQuery.paddingOf(context).bottom : 0.0;

    Widget content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: Space.xxl +
            bottomSafeArea +
            (floatingActionButton == null ? 0 : 72),
      ),
      children: [
        ?header,
        Padding(
          padding: context.pageInsets.copyWith(
            top: hasHeader ? Space.lg : Space.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showTitleBar)
                _TitleBar(
                  title: title,
                  subtitle: subtitle,
                  onBack: onBack,
                  actions: actions,
                ),
              ...children,
            ],
          ),
        ),
      ],
    );

    if (onRefresh != null) {
      content = RefreshIndicator(onRefresh: onRefresh!, child: content);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: hasHeader ? StatusBarStyle.lightIcons : StatusBarStyle.darkIcons,
      child: Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar:
            bottomBar == null ? null : BottomActionBar(child: bottomBar!),
        body: SafeArea(top: !hasHeader, bottom: false, child: content),
      ),
    );
  }
}

/// Status bar icon colours for light and dark backgrounds.
abstract final class StatusBarStyle {
  static const lightIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );
  static const darkIcons = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );
}

class _TitleBar extends StatelessWidget {
  const _TitleBar({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.actions,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final titleBlock = title == null
        ? null
        : PageTitle(title!, subtitle: subtitle);
    final actionRow = [
      for (final action in actions) ...[const Gap(Space.xs), action],
    ];

    // With a back button: [<-]  ......  [actions]   then the big title below.
    if (onBack != null) {
      return Padding(
        padding: const EdgeInsets.only(top: Space.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onPressed: onBack,
                ),
                const Spacer(),
                ...actionRow,
              ],
            ),
            const Gap(Space.md),
            ?titleBlock,
          ],
        ),
      );
    }

    // Without a back button: big title on the left, actions on the right.
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: titleBlock ?? const SizedBox.shrink()),
          ...actionRow,
        ],
      ),
    );
  }
}

/// Big page heading with an optional muted line underneath.
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.headline),
          if (subtitle != null) ...[
            const Gap(Space.xxs),
            Text(subtitle!, style: AppText.body.copyWith(color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

/// Section title with an optional "See all"-style link.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.topPadding = Space.xl,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: Space.sm),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppText.title)),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Full-width brand gradient with rounded bottom corners. It reaches under
/// the status bar, so pages using it look immersive.
class GradientHeader extends StatelessWidget {
  const GradientHeader({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final statusBar = MediaQuery.paddingOf(context).top;
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(Radii.xl),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Soft decorative circles.
          Positioned(right: -70, top: -50, child: _Bubble(size: 200)),
          Positioned(left: -40, bottom: -90, child: _Bubble(size: 180)),
          Padding(
            padding: context.pageInsets.copyWith(
              top: statusBar + Space.md,
              bottom: Space.xl,
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.07),
      ),
    );
  }
}

/// Lets a horizontal scroller (chips, carousels) run to the screen edges
/// while its first item still lines up with the page content.
///
/// ```dart
/// EdgeToEdge(builder: (context, padding) => ListView(padding: padding, ...))
/// ```
class EdgeToEdge extends StatelessWidget {
  const EdgeToEdge({super.key, required this.builder});

  final Widget Function(BuildContext context, EdgeInsets padding) builder;

  @override
  Widget build(BuildContext context) {
    final width = context.screenWidth;
    return OverflowBox(
      fit: OverflowBoxFit.deferToChild,
      minWidth: width,
      maxWidth: width,
      child: builder(
        context,
        EdgeInsets.symmetric(horizontal: context.pageInsets.left),
      ),
    );
  }
}

/// White bar pinned to the bottom of the screen holding the main action.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppColors.softShadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: context.pageInsets.copyWith(top: Space.sm, bottom: Space.sm),
          child: child,
        ),
      ),
    );
  }
}
