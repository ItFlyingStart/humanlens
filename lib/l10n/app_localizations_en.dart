// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Human Lens';

  @override
  String get tagline => 'Observe. Understand. Connect.';

  @override
  String get homeNextCase => 'Your next case';

  @override
  String get homeNoCases => 'The first case is still being prepared.';

  @override
  String get homeStartCase => 'Start case';

  @override
  String get contentError =>
      'The cases could not be loaded. Please reinstall the app.';

  @override
  String caseLabel(int number, String location) {
    return 'Case $number • $location';
  }

  @override
  String get locationCafe => 'Café';

  @override
  String get locationOffice => 'Office';

  @override
  String get locationPark => 'Park';

  @override
  String get back => 'Back';

  @override
  String get continueButton => 'Continue';

  @override
  String get briefingWatch => 'Watch the scene';

  @override
  String get sceneTitle => 'Watch closely';

  @override
  String sceneProgress(int current, int total) {
    return 'Moment $current of $total';
  }

  @override
  String get sceneNext => 'Next moment';

  @override
  String get scenePause => 'Pause';

  @override
  String get scenePlay => 'Play automatically';

  @override
  String get sceneDone => 'I have seen enough';

  @override
  String get sceneReturn => 'Back to my answers';

  @override
  String get sceneReplay => 'Replay scene';

  @override
  String get observeTitle => 'What did you observe?';

  @override
  String get observeHint => 'Select only what you could see happen.';

  @override
  String get interpretTitle => 'Consider the context';

  @override
  String get interpretQuestion => 'What might explain this?';

  @override
  String get interpretHint => 'Select everything that seems possible.';

  @override
  String get contextQuestion => 'What would help you find out?';

  @override
  String get chooseOneHint => 'Choose one.';

  @override
  String get respondTitle => 'How would you respond?';

  @override
  String get respondHint => 'Imagine you are there with them. Choose one.';

  @override
  String get submitButton => 'See what happened';

  @override
  String get debriefTitle => 'Case debrief';

  @override
  String get debriefReveal => 'What happened?';

  @override
  String get debriefLearning => 'Learning point';

  @override
  String get debriefObservations => 'What you observed';

  @override
  String get debriefInterpretations => 'What you considered';

  @override
  String get debriefContext => 'How you would find out';

  @override
  String get debriefResponse => 'How you would respond';

  @override
  String get debriefAlso => 'Also worth considering';

  @override
  String get debriefPoints => 'Your points';

  @override
  String get skillObservation => 'Observation';

  @override
  String get skillUncertainty => 'Open mind';

  @override
  String get skillContext => 'Context';

  @override
  String get skillResponse => 'Respectful response';

  @override
  String get pointsTotal => 'Total';

  @override
  String pointsOf(int points, int maximum) {
    return '$points of $maximum';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get finishButton => 'Finish';

  @override
  String get leaveTitle => 'Leave this case?';

  @override
  String get leaveBody => 'Your choices so far will not be saved.';

  @override
  String get leaveStay => 'Keep playing';

  @override
  String get leaveConfirm => 'Leave';

  @override
  String homeBestScore(int points, int maximum) {
    return 'Best result: $points of $maximum';
  }

  @override
  String get saveFailedTitle => 'Your result was not saved';

  @override
  String get saveFailedBody =>
      'You can still read the debrief. Try saving again before you leave.';

  @override
  String get saveRetry => 'Try again';

  @override
  String get navHome => 'Home';

  @override
  String get navCity => 'City';

  @override
  String get navCases => 'Cases';

  @override
  String get navProgress => 'Progress';

  @override
  String get homeExploreCity => 'Explore the city';

  @override
  String get homeAllDone => 'You have completed every case';

  @override
  String get homeAllDoneHint => 'Play this one again to improve your result.';

  @override
  String get cityTitle => 'Explore the city';

  @override
  String get cityHint => 'Choose a location to see its cases.';

  @override
  String get casesTitle => 'Cases';

  @override
  String locationCompleted(int completed, int total) {
    return '$completed of $total completed';
  }

  @override
  String locationLocked(String location) {
    return '$location, locked';
  }

  @override
  String unlockHint(String location) {
    return 'Complete a case at this location first: $location.';
  }

  @override
  String get caseNew => 'Not played yet';

  @override
  String get caseLocked => 'Locked';

  @override
  String get nextCase => 'Next case';

  @override
  String get progressTitle => 'Your progress';

  @override
  String progressXp(int xp) {
    return '$xp XP';
  }

  @override
  String progressNextRank(int xp, String rank) {
    return '$xp XP until $rank';
  }

  @override
  String get progressTopRank => 'You have reached the highest rank.';

  @override
  String progressCases(int completed, int total) {
    return '$completed of $total cases completed';
  }

  @override
  String get progressSkills => 'Your skills';

  @override
  String get progressSkillsEmpty => 'Complete a case to see your skills here.';

  @override
  String get progressSkillsHint =>
      'Based on your first try at your latest cases.';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String reviewOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Practise again from $dateString';
  }

  @override
  String get reviewDue => 'Ready to practise again';

  @override
  String get progressDisclaimer =>
      'These scores are about fictional scenes. They do not measure how well you understand people in real life.';

  @override
  String get rankObserver => 'Observer';

  @override
  String get rankClueFinder => 'Clue Finder';

  @override
  String get rankContextDetective => 'Context Detective';

  @override
  String get rankConversationExplorer => 'Conversation Explorer';

  @override
  String get rankMasterObserver => 'Master Observer';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsDeviceLanguage => 'Same as device';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsTextDevice => 'Same as device';

  @override
  String get settingsTextLarge => 'Large';

  @override
  String get settingsTextExtraLarge => 'Extra large';

  @override
  String get settingsMotion => 'Motion';

  @override
  String get settingsReduceMotion => 'Reduce motion';

  @override
  String get settingsReduceMotionHint =>
      'Scenes wait for you to tap, and screens change without animation.';

  @override
  String get settingsFailed => 'The setting could not be saved.';
}
