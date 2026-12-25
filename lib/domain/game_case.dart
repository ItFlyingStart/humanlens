/// Player-facing text in every supported language.
class LocalizedText {
  const LocalizedText({required this.en, required this.nl});

  final String en;
  final String nl;

  /// Falls back to English, like the interface text does.
  String forLanguage(String languageCode) => languageCode == 'nl' ? nl : en;
}

enum CaseLocation { cafe, office, park }

/// One captioned moment of a scene.
class SceneBeat {
  const SceneBeat({required this.id, required this.asset, required this.text});

  final String id;

  /// The picture of this moment: a key in the asset manifest, not a file path.
  final String asset;
  final LocalizedText text;
}

/// Something the player can choose, with feedback shown in the debrief.
sealed class CaseOption {
  const CaseOption({
    required this.id,
    required this.text,
    required this.feedback,
  });

  final String id;
  final LocalizedText text;
  final LocalizedText feedback;

  /// Whether the debrief should point this option out if it was not chosen.
  bool get isRecommended;
}

enum ObservationKind {
  /// Visible in the scene.
  observed,

  /// A conclusion about the person, not something visible.
  inference,

  /// Did not happen in the scene.
  notShown,
}

class ObservationOption extends CaseOption {
  const ObservationOption({
    required super.id,
    required super.text,
    required super.feedback,
    required this.kind,
  });

  final ObservationKind kind;

  @override
  bool get isRecommended => kind == ObservationKind.observed;
}

enum InterpretationKind { plausible, notEnoughInfo, overclaim }

class InterpretationOption extends CaseOption {
  const InterpretationOption({
    required super.id,
    required super.text,
    required super.feedback,
    required this.kind,
  });

  final InterpretationKind kind;

  @override
  bool get isRecommended => kind != InterpretationKind.overclaim;
}

/// A single-choice option worth a share (0, 0.5 or 1) of its dimension.
class CreditOption extends CaseOption {
  const CreditOption({
    required super.id,
    required super.text,
    required super.feedback,
    required this.credit,
  });

  final double credit;

  @override
  bool get isRecommended => credit == 1;
}

class GameCase {
  const GameCase({
    required this.id,
    required this.version,
    required this.rubricVersion,
    required this.location,
    required this.title,
    required this.briefing,
    required this.beats,
    required this.observations,
    required this.interpretations,
    required this.contextQuestions,
    required this.responses,
    required this.reveal,
    required this.learningPoint,
  });

  final String id;
  final int version;
  final int rubricVersion;
  final CaseLocation location;

  final LocalizedText title;
  final LocalizedText briefing;
  final List<SceneBeat> beats;
  final List<ObservationOption> observations;
  final List<InterpretationOption> interpretations;
  final List<CreditOption> contextQuestions;
  final List<CreditOption> responses;
  final LocalizedText reveal;
  final LocalizedText learningPoint;

  /// Stands for the case in lists: the picture of its first moment.
  String get coverAsset => beats.first.asset;
}
