import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:humanlens/presentation/theme/app_art.dart';

import '../fixtures.dart';

void main() {
  final paths = bundledAssets();

  test('every art file is in the manifest and every entry exists', () {
    final files = [
      for (final folder in ['assets/scenes', 'assets/art'])
        for (final file in Directory(folder).listSync())
          file.path.replaceAll(r'\', '/'),
    ];
    expect(files, unorderedEquals(paths.values));
  });

  test('every asset is used by a case or by the interface', () {
    final used = [
      for (final gameCase in bundledCases())
        for (final beat in gameCase.beats) paths[beat.asset],
      ...AppArt.all,
    ];
    expect(used, unorderedEquals(paths.values));
  });

  test('every asset records its status and source', () {
    final manifest = jsonDecode(readAsset('assets/manifest.json')) as Map;
    for (final entry in (manifest['assets'] as Map).entries) {
      final asset = entry.value as Map;
      expect(asset['status'], anyOf('draft', 'approved'));
      expect(asset['source'], isNotEmpty, reason: '${entry.key}');
    }
  });
}
