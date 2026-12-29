import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The type scale. Pick a style by its role, e.g. `Text('Hi', style: AppText.title)`.
///
/// Every style carries the font family, so text looks right even inside
/// widgets that ignore the theme (drop-downs, buttons).
/// Use `.copyWith(color: ...)` for one-off colour changes.
abstract final class AppText {
  /// Plus Jakarta Sans, bundled in assets/fonts.
  static const fontFamily = 'PlusJakartaSans';

  /// Hero text on splash / welcome / onboarding.
  static const display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.9,
    color: AppColors.ink,
  );

  /// Big page title.
  static const headline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    color: AppColors.ink,
  );

  /// Section and card titles.
  static const title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.ink,
  );

  /// List item titles.
  static const subtitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  /// Paragraphs.
  static const body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.body,
  );

  /// Emphasised body text.
  static const bodyStrong = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  /// Secondary, smaller text (meta info, hints).
  static const caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.5,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
  );

  /// Form labels and chip text.
  static const label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  /// Small uppercase kicker above a heading.
  static const overline = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    color: AppColors.muted,
  );

  /// Prices.
  static const price = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: AppColors.ink,
  );
}
