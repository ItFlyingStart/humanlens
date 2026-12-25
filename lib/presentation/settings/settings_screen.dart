import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/settings_providers.dart';
import '../../data/settings_repository.dart';
import '../../domain/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/choice_tile.dart';
import '../widgets/gradient_scaffold.dart';
import '../widgets/headings.dart';
import '../widgets/page_body.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();

    Future<void> save(
      Future<void> Function(SettingsRepository repository) change,
    ) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await change(ref.read(settingsRepositoryProvider));
      } on Exception {
        messenger.showSnackBar(SnackBar(content: Text(l10n.settingsFailed)));
      }
    }

    return GradientScaffold(
      child: PageBody(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                tooltip: l10n.back,
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 4),
              Expanded(child: ScreenHeading(l10n.settingsTitle)),
            ],
          ),
          const SizedBox(height: 16),
          SectionHeading(l10n.settingsLanguage),
          const SizedBox(height: 10),
          // Language names stay in their own language, so that anyone can
          // find theirs.
          for (final (code, name) in [
            (null, l10n.settingsDeviceLanguage),
            ('en', 'English'),
            ('nl', 'Nederlands'),
          ])
            ChoiceTile(
              key: ValueKey('language-$code'),
              text: name,
              selected: settings.languageCode == code,
              singleChoice: true,
              onTap: () => save((r) => r.setLanguage(code)),
            ),
          const SizedBox(height: 14),
          SectionHeading(l10n.settingsTextSize),
          const SizedBox(height: 10),
          for (final (size, name) in [
            (TextSize.device, l10n.settingsTextDevice),
            (TextSize.large, l10n.settingsTextLarge),
            (TextSize.extraLarge, l10n.settingsTextExtraLarge),
          ])
            ChoiceTile(
              key: ValueKey(size),
              text: name,
              selected: settings.textSize == size,
              singleChoice: true,
              onTap: () => save((r) => r.setTextSize(size)),
            ),
          const SizedBox(height: 14),
          SectionHeading(l10n.settingsMotion),
          const SizedBox(height: 10),
          Material(
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(cornerRadius),
              side: const BorderSide(color: AppColors.outline),
            ),
            child: SwitchListTile(
              value: settings.reduceMotion,
              onChanged: (value) => save((r) => r.setReduceMotion(value)),
              title: Text(l10n.settingsReduceMotion),
              subtitle: Text(l10n.settingsReduceMotionHint),
            ),
          ),
        ],
      ),
    );
  }
}
