import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Corner radius of cards, buttons and scene images.
const double cornerRadius = 18;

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
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.buttonStart, AppColors.buttonEnd],
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0x59F0A830), blurRadius: 14),
                  ],
                ),
                child: child,
              ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        backgroundColor: AppColors.glass,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        side: const BorderSide(color: AppColors.outline),
        shape: shape,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.backgroundBottom,
      indicatorColor: AppColors.accent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.onButton
              : AppColors.textMuted,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.glass,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape.copyWith(side: const BorderSide(color: AppColors.panelEdge)),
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
