import 'dart:io';

import 'package:humanlens/data/content_parser.dart';
import 'package:humanlens/domain/game_case.dart';

String readAsset(String path) => File(path).readAsStringSync();

Map<String, String> bundledAssets() =>
    parseAssetManifest(readAsset('assets/manifest.json'));

List<GameCase> bundledCases() => parseCases(
  readAsset('assets/content/cases.json'),
  assetKeys: bundledAssets().keys.toSet(),
);

GameCase cafeCase() => bundledCases().singleWhere((c) => c.id == 'case_001');
