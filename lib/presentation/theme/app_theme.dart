import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Corner radius of cards, buttons and scene images.
const double cornerRadius = 14;

/// With [reduceMotion], screens replace each other without animation.
ThemeData buildAppTheme({bool reduceMotion = false}) {
  const scheme = ColorScheme.dark(
    primary: AppColors.buttonStart,
    onPrimary: AppColors.onButton,
    secondary: AppColors.accent,
    onSecondary: AppColors.onButton,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.outline,
  );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(cornerRadius),
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.backgroundBottom,
  );
  return base.copyWith(
    pageTransitionsTheme: reduceMotion
        ? const PageTransitionsTheme(
            builders: {TargetPlatform.android: _NoTransitionsBuilder()},
          )
        : null,
    textTheme: base.textTheme
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        )
        .apply(
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: shape,
        textStyle: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
        backgroundBuilder: (context, states, child) =>
            states.contains(WidgetState.disabled)
            ? child!
            : DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(cornerRadius),
                  gradient: const LinearGradient(
                    colors: [AppColors.buttonStart, AppColors.buttonEnd],
                  ),
                ),
                child: child,
              ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        side: const BorderSide(color: AppColors.outline),
        shape: shape,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape,
    ),
  );
}

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
