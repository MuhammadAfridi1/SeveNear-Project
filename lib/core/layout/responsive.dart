import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Screen-size helpers so every Android phone (small 320dp devices up to
/// foldables and tablets) gets a comfortable layout.
///
/// Usage: `context.pagePadding`, `context.isSmallPhone`, `context.pageInsets`.
extension Responsive on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Narrow phones such as older or "Go" devices (< 360dp wide).
  bool get isSmallPhone => screenWidth < 360;

  /// Short screens: landscape phones or tiny devices.
  bool get isShortScreen => screenHeight < 640;

  /// Tablets, unfolded foldables and landscape phones.
  bool get isWide => screenWidth >= 600;

  /// Horizontal padding for page content.
  double get pagePadding => isSmallPhone ? 16 : (isWide ? 28 : 20);

  /// Left/right insets that keep content at a readable width on wide
  /// screens (centered) and use [pagePadding] on phones.
  EdgeInsets get pageInsets {
    final side = math.max(
      pagePadding,
      (screenWidth - Layout.maxContentWidth) / 2,
    );
    return EdgeInsets.symmetric(horizontal: side);
  }
}

abstract final class Layout {
  /// Content never gets wider than this, even on tablets.
  static const double maxContentWidth = 640;
}
