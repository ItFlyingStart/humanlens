import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/settings_providers.dart';
import '../domain/app_settings.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class HumanLensApp extends ConsumerWidget {
  const HumanLensApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stored = ref.watch(settingsProvider);
    if (!stored.hasValue && !stored.hasError) {
      // Avoids a flash of the wrong language; looks like the launch screen.
      return const ColoredBox(color: AppColors.backgroundTop);
    }
    final settings = stored.value ?? const AppSettings();

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(reduceMotion: settings.reduceMotion),
      routerConfig: ref.watch(routerProvider),
      locale: switch (settings.languageCode) {
        final code? => Locale(code),
        null => null,
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          _AccessibilitySettings(settings: settings, child: child!),
    );
  }
}

/// Combines the app's settings with those of the device.
class _AccessibilitySettings extends StatelessWidget {
  const _AccessibilitySettings({required this.settings, required this.child});

  final AppSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final device = MediaQuery.of(context);
    const bodySize = 16.0;
    final deviceScale = device.textScaler.scale(bodySize) / bodySize;
    return MediaQuery(
      data: device.copyWith(
        textScaler: settings.textSize.scale > deviceScale
            ? TextScaler.linear(settings.textSize.scale)
            : device.textScaler,
        disableAnimations: device.disableAnimations || settings.reduceMotion,
      ),
      child: child,
    );
  }
}
