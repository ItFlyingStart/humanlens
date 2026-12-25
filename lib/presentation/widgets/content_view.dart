import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/content_providers.dart';
import '../../application/progress_providers.dart';
import '../../domain/journey.dart';
import '../../l10n/app_localizations.dart';

/// Builds [builder] once the bundled content has loaded.
class ContentView extends ConsumerWidget {
  const ContentView({super.key, required this.builder});

  final Widget Function(BuildContext context, GameContent content) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(contentProvider)) {
        AsyncData(:final value) => builder(context, value),
        AsyncError() => Padding(
          padding: const EdgeInsets.all(20),
          child: Text(AppLocalizations.of(context).contentError),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
}

/// Like [ContentView], also with the player's completed and open cases.
class JourneyView extends StatelessWidget {
  const JourneyView({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    GameContent content,
    Journey journey,
  )
  builder;

  @override
  Widget build(BuildContext context) => ContentView(
    builder: (context, content) => Consumer(
      builder: (context, ref, _) => switch (ref.watch(journeyProvider)) {
        AsyncData(:final value) => builder(context, content, value),
        _ => const Center(child: CircularProgressIndicator()),
      },
    ),
  );
}
