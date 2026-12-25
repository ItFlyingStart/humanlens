import 'dart:ui';

/// Palette from the concept screens, with contrast corrections.
abstract final class AppColors {
  static const backgroundTop = Color(0xFF10253C);
  static const backgroundBottom = Color(0xFF07131F);
  static const surface = Color(0xFF1D3448);

  /// Outlines interactive cards, which barely differ from the background.
  static const outline = Color(0xFF6F8CA0);

  static const textPrimary = Color(0xFFF5E9D5);
  static const textMuted = Color(0xFFB8C6CE);
  static const accent = Color(0xFF69DFCC);

  static const buttonStart = Color(0xFF49D5C2);

  /// Lighter than the mockup's #208D91, which made button text hard to read.
  static const buttonEnd = Color(0xFF2FA9AB);
  static const onButton = Color(0xFF09232A);

  static const cityGround = Color(0xFF253F4A);
  static const cityRoad = Color(0xFF718F87);
  static const cafe = Color(0xFFC68A59);
  static const office = Color(0xFF7185A6);
  static const park = Color(0xFF659B7C);

  /// Darker than the mockup's label colour, which was too faint on [office].
  static const onLocation = Color(0xFF07131F);
}
