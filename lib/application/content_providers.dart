import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/content_parser.dart';
import '../domain/game_case.dart';

/// Bundled cases plus the asset path for each manifest key.
class GameContent {
  const GameContent({required this.cases, required this.assetPaths});

  final List<GameCase> cases;
  final Map<String, String> assetPaths;

  GameCase? caseById(String id) =>
      cases.where((gameCase) => gameCase.id == id).firstOrNull;

  /// One-based position, shown to the player as the case number.
  int numberOf(GameCase gameCase) => cases.indexOf(gameCase) + 1;

  /// The file path of an asset key used by a case.
  String pathOf(String asset) => assetPaths[asset]!;
}

final contentProvider = FutureProvider<GameContent>(
  (ref) async {
    final manifest = await rootBundle.loadString('assets/manifest.json');
    final cases = await rootBundle.loadString('assets/content/cases.json');
    final assetPaths = parseAssetManifest(manifest);
    return GameContent(
      assetPaths: assetPaths,
      cases: parseCases(cases, assetKeys: assetPaths.keys.toSet()),
    );
  },
  // Bundled files do not change, so a failure would only repeat itself.
  retry: (retryCount, error) => null,
);
