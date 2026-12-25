import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/presentation/theme/app_colors.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  const white = Color(0xFFFFFFFF);
  final surfaces = [
    AppColors.backgroundTop,
    AppColors.backgroundBottom,
    AppColors.surface,
    // Translucent panels over the darkest and the brightest picture.
    Color.alphaBlend(AppColors.glass, const Color(0xFF000000)),
    Color.alphaBlend(AppColors.glass, white),
  ];

  test('text meets 4.5:1 on every background it is used on', () {
    for (final surface in surfaces) {
      for (final text in const [
        AppColors.textPrimary,
        AppColors.textMuted,
        AppColors.accent,
      ]) {
        expect(contrast(text, surface), greaterThanOrEqualTo(4.5));
      }
    }
    for (final button in const [AppColors.buttonStart, AppColors.buttonEnd]) {
      expect(contrast(AppColors.onButton, button), greaterThanOrEqualTo(4.5));
    }
  });

  test('card outline meets 3:1 on every background', () {
    for (final surface in surfaces) {
      expect(contrast(AppColors.outline, surface), greaterThanOrEqualTo(3));
    }
  });
}
