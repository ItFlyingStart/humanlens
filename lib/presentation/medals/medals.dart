import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/progress_providers.dart';
import '../../domain/achievements.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_art.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/artwork.dart';
import '../widgets/glass_panel.dart';

/// The name of a medal and how to earn it.
(String name, String how) medalText(
  AppLocalizations l10n,
  Achievement medal,
) => switch (medal) {
  Achievement.firstCase => (l10n.medalFirstCase, l10n.medalFirstCaseHow),
  Achievement.cafe => (l10n.medalCafe, l10n.medalCafeHow),
  Achievement.office => (l10n.medalOffice, l10n.medalOfficeHow),
  Achievement.park => (l10n.medalPark, l10n.medalParkHow),
  Achievement.observation => (l10n.medalObservation, l10n.medalObservationHow),
  Achievement.uncertainty => (l10n.medalUncertainty, l10n.medalUncertaintyHow),
  Achievement.context => (l10n.medalContext, l10n.medalContextHow),
  Achievement.response => (l10n.medalResponse, l10n.medalResponseHow),
  Achievement.allCases => (l10n.medalAllCases, l10n.medalAllCasesHow),
};

/// The picture of a medal, dark and grey until it is earned.
class MedalImage extends StatelessWidget {
  const MedalImage(
    this.medal, {
    super.key,
    required this.isEarned,
    required this.size,
  });

  final Achievement medal;
  final bool isEarned;
  final double size;

  static const _notEarned = ColorFilter.matrix([
    0.12, 0.24, 0.04, 0, 20, //
    0.12, 0.24, 0.04, 0, 28,
    0.12, 0.24, 0.04, 0, 48,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final image = SizedBox.square(
      dimension: size,
      child: Artwork(AppArt.medal(medal), fit: BoxFit.contain),
    );
    return isEarned
        ? image
        : ColorFiltered(colorFilter: _notEarned, child: image);
  }
}

/// All medals; tapping one shows how to earn it.
class MedalCollection extends ConsumerWidget {
  const MedalCollection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final earned = ref.watch(achievementsProvider);
    // Large text needs wider columns for the names.
    final columnWidth = MediaQuery.textScalerOf(context).scale(84);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(
          1,
          min(3, (constraints.maxWidth / columnWidth).floor()),
        );
        return Wrap(
          children: [
            for (final medal in Achievement.values)
              SizedBox(
                width: constraints.maxWidth / columns,
                child: _Medal(medal, isEarned: earned.contains(medal)),
              ),
          ],
        );
      },
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal(this.medal, {required this.isEarned});

  final Achievement medal;
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, _) = medalText(l10n, medal);
    void open() => unawaited(
      showDialog<void>(
        context: context,
        builder: (context) => _MedalDialog(medal, isEarned: isEarned),
      ),
    );
    return Semantics(
      button: true,
      label: name,
      value: isEarned ? l10n.medalEarned : l10n.medalNotEarned,
      excludeSemantics: true,
      onTap: open,
      child: InkWell(
        borderRadius: BorderRadius.circular(cornerRadius),
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Column(
            children: [
              MedalImage(medal, isEarned: isEarned, size: 84),
              const SizedBox(height: 6),
              Text(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isEarned ? AppColors.textPrimary : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedalDialog extends StatelessWidget {
  const _MedalDialog(this.medal, {required this.isEarned});

  final Achievement medal;
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, how) = medalText(l10n, medal);
    return AlertDialog(
      scrollable: true,
      icon: MedalImage(medal, isEarned: isEarned, size: 180),
      title: Text(name),
      content: Text(
        '${isEarned ? l10n.medalEarned : l10n.medalNotEarned}\n$how',
        textAlign: TextAlign.center,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}

/// Celebrates the medals that were just earned.
class NewMedals extends StatelessWidget {
  const NewMedals(this.medals, {super.key});

  final Set<Achievement> medals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final images = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final medal in medals) MedalImage(medal, isEarned: true, size: 54),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (MediaQuery.disableAnimationsOf(context))
              images
            else
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0.4, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (context, value, child) => Transform.scale(
                  scale: value,
                  alignment: Alignment.centerLeft,
                  child: child,
                ),
                child: images,
              ),
            const SizedBox(height: 10),
            Text(
              l10n.medalNew(
                medals.length,
                medals.map((medal) => medalText(l10n, medal).$1).join(', '),
              ),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
