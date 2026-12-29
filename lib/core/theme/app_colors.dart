import 'package:flutter/material.dart';

/// Every colour used by ServeNear lives here.
///
/// Screens never hard-code hex values. They pick a named colour from this
/// class (or a [Tone]) so the whole look can be changed in one place.
abstract final class AppColors {
  // ---- Brand ----
  static const primary = Color(0xFF5A3DF5); // electric indigo
  static const primaryDark = Color(0xFF3A1FC9);
  static const primarySoft = Color(0xFFEFEBFF);
  static const accent = Color(0xFFFF7A50); // warm coral
  static const accentSoft = Color(0xFFFFEEE7);

  // ---- Neutrals ----
  static const ink = Color(0xFF13141C); // headings
  static const body = Color(0xFF41465A); // paragraph text
  static const muted = Color(0xFF6B7086); // secondary text
  static const border = Color(0xFFE9EAF2);
  static const background = Color(0xFFF6F6FA);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF1F1F7);

  // ---- Status ----
  static const success = Color(0xFF0E9F6E);
  static const successSoft = Color(0xFFE2F6EE);
  static const warning = Color(0xFFB86E00);
  static const warningSoft = Color(0xFFFFF2DB);
  static const danger = Color(0xFFDC3F45);
  static const dangerSoft = Color(0xFFFDEBEC);

  /// Signature indigo gradient (headers, splash, app icon).
  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6E4FFF), Color(0xFF3A1FC9)],
  );

  /// Soft shadow used by raised cards and bars.
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0F1B1464), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

/// A soft background + strong foreground pair, used by badges, icon boxes
/// and banners. Example: `StatusBadge('Active', tone: Tone.success)`.
enum Tone {
  brand(AppColors.primarySoft, AppColors.primary),
  accent(AppColors.accentSoft, Color(0xFFD4512A)),
  success(AppColors.successSoft, AppColors.success),
  warning(AppColors.warningSoft, AppColors.warning),
  danger(AppColors.dangerSoft, AppColors.danger),
  neutral(AppColors.surfaceMuted, AppColors.body);

  const Tone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}
