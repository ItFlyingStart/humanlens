import 'dart:convert';

import '../domain/game_case.dart';
import '../domain/scoring.dart';

const supportedSchemaVersion = 3;

/// Bundled content is invalid. [problems] lists every problem found, each
/// starting with where it is, such as `case_001.observations[1].kind`.
class ContentException implements Exception {
  const ContentException(this.problems);

  final List<String> problems;

  @override
  String toString() => 'Invalid content:\n${problems.join('\n')}';
}

/// Reads `manifest.json` into asset paths by key.
Map<String, String> parseAssetManifest(String source) {
  final problems = <String>[];
  final root = _decode(source, 'manifest', problems);
  final paths = <String, String>{};
  final assets = root['assets'];
  if (assets is Map<String, Object?>) {
    for (final MapEntry(:key, :value) in assets.entries) {
      final path = value is Map<String, Object?> ? value['path'] : null;
      if (path is String && path.trim().isNotEmpty) {
        paths[key] = path;
      } else {
        problems.add('manifest.$key.path: missing');
      }
    }
  } else {
    problems.add('manifest.assets: must be an object');
  }
  if (problems.isNotEmpty) throw ContentException(problems);
  return paths;
}

/// Reads and validates `cases.json`. Throws [ContentException] when anything
/// is wrong, so a broken case never reaches the player.
List<GameCase> parseCases(String source, {required Set<String> assetKeys}) {
  final problems = <String>[];
  final root = _decode(source, 'cases', problems);
  if (problems.isEmpty && root['schemaVersion'] != supportedSchemaVersion) {
    problems.add(
      'schemaVersion: expected $supportedSchemaVersion, '
      'found ${root['schemaVersion']}',
    );
  }
  if (problems.isNotEmpty) throw ContentException(problems);

  final reader = _Reader(problems);
  final caseIds = <String>{};
  final cases = [
    for (final (index, json) in reader.objects(root, 'cases', '').indexed)
      _parseCase(reader, json, 'cases[$index]', caseIds, assetKeys),
  ];
  if (problems.isNotEmpty) throw ContentException(problems);
  return List.unmodifiable(cases);
}

GameCase _parseCase(
  _Reader read,
  Map<String, Object?> json,
  String position,
  Set<String> caseIds,
  Set<String> assetKeys,
) {
  final id = read.id(json, position, caseIds);
  final at = id.isEmpty ? position : id;

  final rubricVersion = read.version(json, 'rubricVersion', at);
  if (rubricVersion > supportedRubricVersion) {
    read.problems.add('$at.rubricVersion: $rubricVersion is not supported');
  }

  // Beats and options share one ID space per case.
  final ids = <String>{};
  final beats = read.list(
    json,
    'beats',
    at,
    (item, path) => SceneBeat(
      id: read.id(item, path, ids),
      asset: read.asset(item, path, assetKeys),
      text: read.text(item, 'text', path),
    ),
  );
  final observations = read.list(
    json,
    'observations',
    at,
    (item, path) => ObservationOption(
      id: read.id(item, path, ids),
      kind: read.oneOf(item, 'kind', path, ObservationKind.values),
      text: read.text(item, 'text', path),
      feedback: read.text(item, 'feedback', path),
    ),
  );
  final interpretations = read.list(
    json,
    'interpretations',
    at,
    (item, path) => InterpretationOption(
      id: read.id(item, path, ids),
      kind: read.oneOf(item, 'kind', path, InterpretationKind.values),
      text: read.text(item, 'text', path),
      feedback: read.text(item, 'feedback', path),
    ),
  );
  List<CreditOption> creditOptions(String key) {
    final options = read.list(
      json,
      key,
      at,
      (item, path) => CreditOption(
        id: read.id(item, path, ids),
        credit: read.credit(item, path),
        text: read.text(item, 'text', path),
        feedback: read.text(item, 'feedback', path),
      ),
    );
    if (!options.any((option) => option.credit == 1)) {
      read.problems.add('$at.$key: needs an option with credit 1');
    }
    return options;
  }

  if (beats.isEmpty) read.problems.add('$at.beats: needs at least one beat');
  if (!observations.any((o) => o.kind == ObservationKind.observed)) {
    read.problems.add('$at.observations: needs at least one observed clue');
  }
  final plausible = interpretations.where(
    (option) => option.kind == InterpretationKind.plausible,
  );
  if (plausible.length < 2) {
    read.problems.add('$at.interpretations: needs two plausible options');
  }

  return GameCase(
    id: id,
    version: read.version(json, 'version', at),
    rubricVersion: rubricVersion,
    location: read.oneOf(json, 'location', at, CaseLocation.values),
    title: read.text(json, 'title', at),
    briefing: read.text(json, 'briefing', at),
    beats: beats,
    observations: observations,
    interpretations: interpretations,
    contextQuestions: creditOptions('contextQuestions'),
    responses: creditOptions('responses'),
    reveal: read.text(json, 'reveal', at),
    learningPoint: read.text(json, 'learningPoint', at),
  );
}

Map<String, Object?> _decode(
  String source,
  String name,
  List<String> problems,
) {
  try {
    final json = jsonDecode(source);
    if (json is Map<String, Object?>) return json;
    problems.add('$name: must be a JSON object');
  } on FormatException catch (error) {
    problems.add('$name: not valid JSON (${error.message})');
  }
  return const {};
}

/// Reads fields, recording a problem and returning a stand-in when one is
/// invalid. The stand-ins never escape: [parseCases] throws on any problem.
class _Reader {
  _Reader(this.problems);

  final List<String> problems;

  String string(Map<String, Object?> json, String key, String at) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value;
    problems.add('$at.$key: missing text');
    return '';
  }

  String id(Map<String, Object?> json, String at, Set<String> seen) {
    final value = string(json, 'id', at);
    if (value.isNotEmpty && !seen.add(value)) {
      problems.add('$at.id: "$value" is used more than once');
    }
    return value;
  }

  String asset(Map<String, Object?> json, String at, Set<String> known) {
    final value = string(json, 'asset', at);
    if (value.isNotEmpty && !known.contains(value)) {
      problems.add('$at.asset: "$value" is not in the asset manifest');
    }
    return value;
  }

  int version(Map<String, Object?> json, String key, String at) {
    final value = json[key];
    if (value is int && value >= 1) return value;
    problems.add('$at.$key: must be a whole number from 1');
    return 1;
  }

  double credit(Map<String, Object?> json, String at) {
    final value = json['credit'];
    if (value == 0 || value == 0.5 || value == 1) {
      return (value! as num).toDouble();
    }
    problems.add('$at.credit: must be 0, 0.5 or 1');
    return 0;
  }

  T oneOf<T extends Enum>(
    Map<String, Object?> json,
    String key,
    String at,
    List<T> values,
  ) {
    for (final value in values) {
      if (value.name == json[key]) return value;
    }
    problems.add(
      '$at.$key: must be one of ${values.map((v) => v.name).join(', ')}, '
      'found ${json[key]}',
    );
    return values.first;
  }

  LocalizedText text(Map<String, Object?> json, String key, String at) {
    final value = json[key];
    if (value is! Map<String, Object?>) {
      problems.add('$at.$key: must have en and nl text');
      return const LocalizedText(en: '', nl: '');
    }
    return LocalizedText(
      en: string(value, 'en', '$at.$key'),
      nl: string(value, 'nl', '$at.$key'),
    );
  }

  List<Map<String, Object?>> objects(
    Map<String, Object?> json,
    String key,
    String at,
  ) {
    final path = at.isEmpty ? key : '$at.$key';
    final value = json[key];
    if (value is! List<Object?>) {
      problems.add('$path: must be a list');
      return const [];
    }
    return [
      for (final (index, item) in value.indexed)
        if (item is Map<String, Object?>)
          item
        else
          _notAnObject('$path[$index]'),
    ];
  }

  List<T> list<T>(
    Map<String, Object?> json,
    String key,
    String at,
    T Function(Map<String, Object?> item, String path) parse,
  ) => List.unmodifiable([
    for (final (index, item) in objects(json, key, at).indexed)
      parse(item, '$at.$key[$index]'),
  ]);

  Map<String, Object?> _notAnObject(String path) {
    problems.add('$path: must be an object');
    return const {};
  }
}
