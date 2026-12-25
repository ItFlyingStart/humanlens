import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:humanlens/data/content_parser.dart';

import '../fixtures.dart';

typedef Json = Map<String, dynamic>;

void main() {
  /// Applies [change] to the real café case and returns the problems found.
  List<String> problemsAfter(void Function(Json cafe, Json root) change) {
    final root = jsonDecode(readAsset('assets/content/cases.json')) as Json;
    change((root['cases'] as List<dynamic>).first as Json, root);
    try {
      parseCases(jsonEncode(root), assetKeys: bundledAssets().keys.toSet());
      return [];
    } on ContentException catch (error) {
      return error.problems;
    }
  }

  Json item(Json cafe, String list, int index) =>
      (cafe[list] as List<dynamic>)[index] as Json;

  test('bundled content is valid and its assets exist', () {
    expect(bundledCases(), isNotEmpty);
    for (final path in bundledAssets().values) {
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  final broken = <String, (void Function(Json cafe, Json root), String)>{
    'old schema': (
      (_, root) => root['schemaVersion'] = 2,
      'schemaVersion: expected 3, found 2',
    ),
    'missing case list': ((_, root) => root.remove('cases'), 'cases: must be'),
    'duplicate case': (
      (cafe, root) => (root['cases'] as List<dynamic>).add(cafe),
      'cases[6].id: "case_001" is used more than once',
    ),
    'missing case ID': ((cafe, _) => cafe.remove('id'), 'cases[0].id: missing'),
    'duplicate option ID': (
      (cafe, _) => item(cafe, 'responses', 0)['id'] = 'o1',
      'case_001.responses[0].id: "o1" is used more than once',
    ),
    'unknown kind': (
      (cafe, _) => item(cafe, 'observations', 1)['kind'] = 'guess',
      'case_001.observations[1].kind: must be one of',
    ),
    'unsupported credit': (
      (cafe, _) => item(cafe, 'responses', 1)['credit'] = 0.7,
      'case_001.responses[1].credit: must be 0, 0.5 or 1',
    ),
    'missing Dutch': (
      (cafe, _) => (cafe['title'] as Json).remove('nl'),
      'case_001.title.nl: missing text',
    ),
    'blank feedback': (
      (cafe, _) =>
          (item(cafe, 'interpretations', 0)['feedback'] as Json)['en'] = ' ',
      'case_001.interpretations[0].feedback.en: missing text',
    ),
    'plain string instead of translations': (
      (cafe, _) => cafe['reveal'] = 'text',
      'case_001.reveal: must have en and nl text',
    ),
    'unknown asset': (
      (cafe, _) => item(cafe, 'beats', 1)['asset'] = 'nope',
      'case_001.beats[1].asset: "nope" is not in the asset manifest',
    ),
    'unknown location': (
      (cafe, _) => cafe['location'] = 'moon',
      'case_001.location: must be one of',
    ),
    'unsupported rubric': (
      (cafe, _) => cafe['rubricVersion'] = 2,
      'case_001.rubricVersion: 2 is not supported',
    ),
    'no beats': (
      (cafe, _) => cafe['beats'] = <Json>[],
      'case_001.beats: needs at least one beat',
    ),
    'no observed clue': (
      (cafe, _) {
        for (final option in cafe['observations'] as List<dynamic>) {
          (option as Json)['kind'] = 'inference';
        }
      },
      'case_001.observations: needs at least one observed clue',
    ),
    'one plausible explanation': (
      (cafe, _) {
        item(cafe, 'interpretations', 2)['kind'] = 'overclaim';
        item(cafe, 'interpretations', 3)['kind'] = 'overclaim';
      },
      'case_001.interpretations: needs two plausible options',
    ),
    'no full-credit response': (
      (cafe, _) => item(cafe, 'responses', 2)['credit'] = 0.5,
      'case_001.responses: needs an option with credit 1',
    ),
    'option that is not an object': (
      (cafe, _) => (cafe['responses'] as List<dynamic>).add('text'),
      'case_001.responses[3]: must be an object',
    ),
  };
  broken.forEach((name, expectation) {
    test('rejects $name', () {
      final (change, message) = expectation;
      expect(problemsAfter(change), contains(startsWith(message)));
    });
  });

  test('reports every problem at once', () {
    final problems = problemsAfter((cafe, _) {
      item(cafe, 'beats', 0)['asset'] = 'nope';
      cafe['location'] = 'moon';
    });
    expect(problems, hasLength(2));
  });

  test('rejects malformed JSON', () {
    expect(
      () => parseCases('{', assetKeys: {}),
      throwsA(isA<ContentException>()),
    );
    expect(
      () => parseAssetManifest('{"assets": {"a": {}}}'),
      throwsA(isA<ContentException>()),
    );
  });
}
