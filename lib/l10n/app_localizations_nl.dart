// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Human Lens';

  @override
  String get tagline => 'Observeer. Begrijp. Verbind.';

  @override
  String get homeNextCase => 'Je volgende zaak';

  @override
  String get homeNoCases => 'De eerste zaak wordt nog voorbereid.';

  @override
  String get homeStartCase => 'Zaak starten';

  @override
  String get contentError =>
      'De zaken konden niet worden geladen. Installeer de app opnieuw.';

  @override
  String caseLabel(int number, String location) {
    return 'Zaak $number • $location';
  }

  @override
  String get locationCafe => 'Café';

  @override
  String get locationOffice => 'Kantoor';

  @override
  String get locationPark => 'Park';

  @override
  String get back => 'Terug';

  @override
  String get continueButton => 'Verder';

  @override
  String get briefingWatch => 'Bekijk de scène';

  @override
  String get sceneTitle => 'Kijk goed';

  @override
  String sceneProgress(int current, int total) {
    return 'Moment $current van $total';
  }

  @override
  String get sceneNext => 'Volgend moment';

  @override
  String get scenePause => 'Pauzeren';

  @override
  String get scenePlay => 'Automatisch afspelen';

  @override
  String get sceneDone => 'Ik heb genoeg gezien';

  @override
  String get sceneReturn => 'Terug naar mijn antwoorden';

  @override
  String get sceneReplay => 'Scène opnieuw bekijken';

  @override
  String get observeTitle => 'Wat heb je gezien?';

  @override
  String get observeHint => 'Kies alleen wat je echt hebt zien gebeuren.';

  @override
  String get interpretTitle => 'Denk aan de context';

  @override
  String get interpretQuestion => 'Wat kan dit verklaren?';

  @override
  String get interpretHint => 'Kies alles wat mogelijk lijkt.';

  @override
  String get contextQuestion => 'Wat helpt je om erachter te komen?';

  @override
  String get chooseOneHint => 'Kies er één.';

  @override
  String get respondTitle => 'Hoe zou je reageren?';

  @override
  String get respondHint => 'Stel je voor dat jij erbij bent. Kies er één.';

  @override
  String get submitButton => 'Bekijk wat er speelde';

  @override
  String get debriefTitle => 'Nabespreking';

  @override
  String get debriefReveal => 'Wat was er aan de hand?';

  @override
  String get debriefLearning => 'Leerpunt';

  @override
  String get debriefObservations => 'Wat je zag';

  @override
  String get debriefInterpretations => 'Wat je overwoog';

  @override
  String get debriefContext => 'Hoe je erachter zou komen';

  @override
  String get debriefResponse => 'Hoe je zou reageren';

  @override
  String get debriefAlso => 'Ook het overwegen waard';

  @override
  String get debriefPoints => 'Je punten';

  @override
  String get skillObservation => 'Observeren';

  @override
  String get skillUncertainty => 'Open blik';

  @override
  String get skillContext => 'Context';

  @override
  String get skillResponse => 'Respectvol reageren';

  @override
  String get pointsTotal => 'Totaal';

  @override
  String pointsOf(int points, int maximum) {
    return '$points van $maximum';
  }

  @override
  String get playAgain => 'Opnieuw spelen';

  @override
  String get finishButton => 'Afronden';

  @override
  String get leaveTitle => 'Deze zaak verlaten?';

  @override
  String get leaveBody => 'Je keuzes tot nu toe worden niet bewaard.';

  @override
  String get leaveStay => 'Verder spelen';

  @override
  String get leaveConfirm => 'Verlaten';

  @override
  String homeBestScore(int points, int maximum) {
    return 'Beste resultaat: $points van $maximum';
  }

  @override
  String get saveFailedTitle => 'Je resultaat is niet opgeslagen';

  @override
  String get saveFailedBody =>
      'Je kunt de nabespreking gewoon lezen. Probeer opnieuw op te slaan voordat je weggaat.';

  @override
  String get saveRetry => 'Opnieuw proberen';

  @override
  String get navHome => 'Home';

  @override
  String get navCity => 'Stad';

  @override
  String get navCases => 'Zaken';

  @override
  String get navProgress => 'Voortgang';

  @override
  String get homeExploreCity => 'Verken de stad';

  @override
  String get homeAllDone => 'Je hebt alle zaken afgerond';

  @override
  String get homeAllDoneHint =>
      'Speel deze opnieuw om je resultaat te verbeteren.';

  @override
  String get cityTitle => 'Verken de stad';

  @override
  String get cityHint => 'Kies een locatie om de zaken te bekijken.';

  @override
  String get casesTitle => 'Zaken';

  @override
  String locationCompleted(int completed, int total) {
    return '$completed van $total afgerond';
  }

  @override
  String locationLocked(String location) {
    return '$location, vergrendeld';
  }

  @override
  String unlockHint(String location) {
    return 'Rond eerst een zaak af op deze locatie: $location.';
  }

  @override
  String get caseNew => 'Nog niet gespeeld';

  @override
  String get caseLocked => 'Vergrendeld';

  @override
  String get nextCase => 'Volgende zaak';

  @override
  String get progressTitle => 'Je voortgang';

  @override
  String progressXp(int xp) {
    return '$xp XP';
  }

  @override
  String progressNextRank(int xp, String rank) {
    return 'Nog $xp XP tot $rank';
  }

  @override
  String get progressTopRank => 'Je hebt de hoogste rang bereikt.';

  @override
  String progressCases(int completed, int total) {
    return '$completed van $total zaken afgerond';
  }

  @override
  String get progressSkills => 'Je vaardigheden';

  @override
  String get progressSkillsEmpty =>
      'Rond een zaak af om hier je vaardigheden te zien.';

  @override
  String get progressSkillsHint =>
      'Gebaseerd op je eerste poging bij je laatste zaken.';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String reviewOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Oefen opnieuw vanaf $dateString';
  }

  @override
  String get reviewDue => 'Klaar om opnieuw te oefenen';

  @override
  String get progressDisclaimer =>
      'Deze scores gaan over verzonnen scènes. Ze meten niet hoe goed je mensen in het echt begrijpt.';

  @override
  String get rankObserver => 'Waarnemer';

  @override
  String get rankClueFinder => 'Sporenzoeker';

  @override
  String get rankContextDetective => 'Contextdetective';

  @override
  String get rankConversationExplorer => 'Gespreksverkenner';

  @override
  String get rankMasterObserver => 'Meesterwaarnemer';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsDeviceLanguage => 'Taal van het apparaat';

  @override
  String get settingsTextSize => 'Tekstgrootte';

  @override
  String get settingsTextDevice => 'Grootte van het apparaat';

  @override
  String get settingsTextLarge => 'Groot';

  @override
  String get settingsTextExtraLarge => 'Extra groot';

  @override
  String get settingsMotion => 'Beweging';

  @override
  String get settingsReduceMotion => 'Minder beweging';

  @override
  String get settingsReduceMotionHint =>
      'Scènes wachten tot je tikt en schermen wisselen zonder animatie.';

  @override
  String get settingsFailed => 'De instelling kon niet worden opgeslagen.';

  @override
  String get sceneInspect => 'Beter kijken';

  @override
  String get inspectHint => 'Zoom in met twee vingers of met de knoppen.';

  @override
  String get inspectZoomIn => 'Inzoomen';

  @override
  String get inspectZoomOut => 'Uitzoomen';

  @override
  String get close => 'Sluiten';

  @override
  String get medalsTitle => 'Je medailles';

  @override
  String medalsCount(int earned, int total) {
    return '$earned van $total behaald';
  }

  @override
  String medalNew(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nieuwe medailles: $names',
      one: 'Nieuwe medaille: $names',
    );
    return '$_temp0';
  }

  @override
  String get medalEarned => 'Behaald';

  @override
  String get medalNotEarned => 'Nog niet behaald';

  @override
  String get medalFirstCase => 'Eerste zaak';

  @override
  String get medalFirstCaseHow => 'Rond je eerste zaak af.';

  @override
  String get medalCafe => 'Vaste gast';

  @override
  String get medalCafeHow => 'Rond alle zaken in het café af.';

  @override
  String get medalOffice => 'Kantoorkenner';

  @override
  String get medalOfficeHow => 'Rond alle zaken op kantoor af.';

  @override
  String get medalPark => 'Parkwandelaar';

  @override
  String get medalParkHow => 'Rond alle zaken in het park af.';

  @override
  String get medalObservation => 'Scherpe blik';

  @override
  String get medalObservationHow =>
      'Haal in een zaak alle punten voor observeren.';

  @override
  String get medalUncertainty => 'Open blik';

  @override
  String get medalUncertaintyHow =>
      'Haal in een zaak alle punten voor een open blik.';

  @override
  String get medalContext => 'Contextzoeker';

  @override
  String get medalContextHow => 'Haal in een zaak alle punten voor context.';

  @override
  String get medalResponse => 'Vriendelijk woord';

  @override
  String get medalResponseHow =>
      'Haal in een zaak alle punten voor respectvol reageren.';

  @override
  String get medalAllCases => 'Stadskenner';

  @override
  String get medalAllCasesHow => 'Rond alle zaken in de stad af.';
}
