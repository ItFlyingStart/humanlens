import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../fixtures.dart';

void main() {
  final paths = bundledAssets();

  test('every scene file is in the manifest and every entry exists', () {
    final files = Directory('assets/scenes')
        .listSync()
        .map((file) => file.path.replaceAll(r'\', '/'));
    expect(files, unorderedEquals(paths.values));
  });

  test('every asset is used by a case', () {
    expect(bundledCases().map((c) => c.asset).toSet(), paths.keys.toSet());
  });

  test('every asset records its status and source', () {
    final manifest = jsonDecode(readAsset('assets/manifest.json')) as Map;
    for (final entry in (manifest['assets'] as Map).entries) {
      final asset = entry.value as Map;
      expect(asset['status'], anyOf('placeholder', 'approved'));
      expect(asset['source'], isNotEmpty, reason: '${entry.key}');
    }
  });
}
