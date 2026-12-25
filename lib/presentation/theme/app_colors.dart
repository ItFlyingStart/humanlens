import 'dart:ui';

/// Deep navy, warm gold and translucent panels.
abstract final class AppColors {
  static const backgroundTop = Color(0xFF14294F);
  static const backgroundBottom = Color(0xFF070F22);

  /// Panels, over a plain background and over artwork. Translucent, but dark
  /// enough to read text over the brightest picture.
  static const surface = Color(0xFF172B52);
  static const glass = Color(0xE00F1D3B);

  /// Outlines interactive cards, which barely differ from the background.
  static const outline = Color(0xFF8A9CC4);

  /// Decorative edge of panels that cannot be tapped.
  static const panelEdge = Color(0x40F6C65B);

  static const textPrimary = Color(0xFFFBF3E4);
  static const textMuted = Color(0xFFC3CDE0);
  static const accent = Color(0xFFF6C65B);

  static const buttonStart = Color(0xFFFFDD85);
  static const buttonEnd = Color(0xFFF0A830);
  static const onButton = Color(0xFF2B1B04);
}
