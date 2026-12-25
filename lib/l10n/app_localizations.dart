import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('nl'),
  ];

  /// Product name; do not translate.
  ///
  /// In en, this message translates to:
  /// **'Human Lens'**
  String get appTitle;

  /// Shown under the product name on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Observe. Understand. Connect.'**
  String get tagline;

  /// Heading above the next case card.
  ///
  /// In en, this message translates to:
  /// **'Your next case'**
  String get homeNextCase;

  /// Shown when no playable case is available.
  ///
  /// In en, this message translates to:
  /// **'The first case is still being prepared.'**
  String get homeNoCases;

  /// Button that opens the next case.
  ///
  /// In en, this message translates to:
  /// **'Start case'**
  String get homeStartCase;

  /// Shown when bundled content is missing or invalid.
  ///
  /// In en, this message translates to:
  /// **'The cases could not be loaded. Please reinstall the app.'**
  String get contentError;

  /// Small label above a case title.
  ///
  /// In en, this message translates to:
  /// **'Case {number} • {location}'**
  String caseLabel(int number, String location);

  /// No description provided for @locationCafe.
  ///
  /// In en, this message translates to:
  /// **'Café'**
  String get locationCafe;

  /// No description provided for @locationOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get locationOffice;

  /// No description provided for @locationPark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get locationPark;

  /// Tooltip of the back button inside a case.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Moves to the next step of a case.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Button that starts the scene.
  ///
  /// In en, this message translates to:
  /// **'Watch the scene'**
  String get briefingWatch;

  /// Heading while the scene plays.
  ///
  /// In en, this message translates to:
  /// **'Watch closely'**
  String get sceneTitle;

  /// Position within the scene.
  ///
  /// In en, this message translates to:
  /// **'Moment {current} of {total}'**
  String sceneProgress(int current, int total);

  /// Button that advances the scene.
  ///
  /// In en, this message translates to:
  /// **'Next moment'**
  String get sceneNext;

  /// No description provided for @scenePause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get scenePause;

  /// No description provided for @scenePlay.
  ///
  /// In en, this message translates to:
  /// **'Play automatically'**
  String get scenePlay;

  /// Button after the last moment, on first viewing.
  ///
  /// In en, this message translates to:
  /// **'I have seen enough'**
  String get sceneDone;

  /// Button after the last moment, during a replay.
  ///
  /// In en, this message translates to:
  /// **'Back to my answers'**
  String get sceneReturn;

  /// No description provided for @sceneReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay scene'**
  String get sceneReplay;

  /// No description provided for @observeTitle.
  ///
  /// In en, this message translates to:
  /// **'What did you observe?'**
  String get observeTitle;

  /// No description provided for @observeHint.
  ///
  /// In en, this message translates to:
  /// **'Select only what you could see happen.'**
  String get observeHint;

  /// No description provided for @interpretTitle.
  ///
  /// In en, this message translates to:
  /// **'Consider the context'**
  String get interpretTitle;

  /// No description provided for @interpretQuestion.
  ///
  /// In en, this message translates to:
  /// **'What might explain this?'**
  String get interpretQuestion;

  /// No description provided for @interpretHint.
  ///
  /// In en, this message translates to:
  /// **'Select everything that seems possible.'**
  String get interpretHint;

  /// No description provided for @contextQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would help you find out?'**
  String get contextQuestion;

  /// No description provided for @chooseOneHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one.'**
  String get chooseOneHint;

  /// No description provided for @respondTitle.
  ///
  /// In en, this message translates to:
  /// **'How would you respond?'**
  String get respondTitle;

  /// No description provided for @respondHint.
  ///
  /// In en, this message translates to:
  /// **'Imagine you are there with them. Choose one.'**
  String get respondHint;

  /// Submits the answers and opens the debrief.
  ///
  /// In en, this message translates to:
  /// **'See what happened'**
  String get submitButton;

  /// No description provided for @debriefTitle.
  ///
  /// In en, this message translates to:
  /// **'Case debrief'**
  String get debriefTitle;

  /// No description provided for @debriefReveal.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get debriefReveal;

  /// No description provided for @debriefLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning point'**
  String get debriefLearning;

  /// No description provided for @debriefObservations.
  ///
  /// In en, this message translates to:
  /// **'What you observed'**
  String get debriefObservations;

  /// No description provided for @debriefInterpretations.
  ///
  /// In en, this message translates to:
  /// **'What you considered'**
  String get debriefInterpretations;

  /// No description provided for @debriefContext.
  ///
  /// In en, this message translates to:
  /// **'How you would find out'**
  String get debriefContext;

  /// No description provided for @debriefResponse.
  ///
  /// In en, this message translates to:
  /// **'How you would respond'**
  String get debriefResponse;

  /// Introduces good options the player did not choose.
  ///
  /// In en, this message translates to:
  /// **'Also worth considering'**
  String get debriefAlso;

  /// No description provided for @debriefPoints.
  ///
  /// In en, this message translates to:
  /// **'Your points'**
  String get debriefPoints;

  /// No description provided for @skillObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get skillObservation;

  /// Score dimension for considering several explanations.
  ///
  /// In en, this message translates to:
  /// **'Open mind'**
  String get skillUncertainty;

  /// No description provided for @skillContext.
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get skillContext;

  /// No description provided for @skillResponse.
  ///
  /// In en, this message translates to:
  /// **'Respectful response'**
  String get skillResponse;

  /// No description provided for @pointsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pointsTotal;

  /// No description provided for @pointsOf.
  ///
  /// In en, this message translates to:
  /// **'{points} of {maximum}'**
  String pointsOf(int points, int maximum);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// Closes the debrief.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishButton;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this case?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your choices so far will not be saved.'**
  String get leaveBody;

  /// No description provided for @leaveStay.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get leaveStay;

  /// No description provided for @leaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveConfirm;

  /// Highest score for a case.
  ///
  /// In en, this message translates to:
  /// **'Best result: {points} of {maximum}'**
  String homeBestScore(int points, int maximum);

  /// No description provided for @saveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your result was not saved'**
  String get saveFailedTitle;

  /// No description provided for @saveFailedBody.
  ///
  /// In en, this message translates to:
  /// **'You can still read the debrief. Try saving again before you leave.'**
  String get saveFailedBody;

  /// No description provided for @saveRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get saveRetry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get navCity;

  /// No description provided for @navCases.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get navCases;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @homeExploreCity.
  ///
  /// In en, this message translates to:
  /// **'Explore the city'**
  String get homeExploreCity;

  /// No description provided for @homeAllDone.
  ///
  /// In en, this message translates to:
  /// **'You have completed every case'**
  String get homeAllDone;

  /// No description provided for @homeAllDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Play this one again to improve your result.'**
  String get homeAllDoneHint;

  /// No description provided for @cityTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore the city'**
  String get cityTitle;

  /// No description provided for @cityHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a location to see its cases.'**
  String get cityHint;

  /// No description provided for @casesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get casesTitle;

  /// No description provided for @locationCompleted.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} completed'**
  String locationCompleted(int completed, int total);

  /// No description provided for @locationLocked.
  ///
  /// In en, this message translates to:
  /// **'{location}, locked'**
  String locationLocked(String location);

  /// No description provided for @unlockHint.
  ///
  /// In en, this message translates to:
  /// **'Complete a case at this location first: {location}.'**
  String unlockHint(String location);

  /// No description provided for @caseNew.
  ///
  /// In en, this message translates to:
  /// **'Not played yet'**
  String get caseNew;

  /// No description provided for @caseLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get caseLocked;

  /// No description provided for @nextCase.
  ///
  /// In en, this message translates to:
  /// **'Next case'**
  String get nextCase;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// No description provided for @progressXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String progressXp(int xp);

  /// No description provided for @progressNextRank.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP until {rank}'**
  String progressNextRank(int xp, String rank);

  /// No description provided for @progressTopRank.
  ///
  /// In en, this message translates to:
  /// **'You have reached the highest rank.'**
  String get progressTopRank;

  /// No description provided for @progressCases.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} cases completed'**
  String progressCases(int completed, int total);

  /// No description provided for @progressSkills.
  ///
  /// In en, this message translates to:
  /// **'Your skills'**
  String get progressSkills;

  /// No description provided for @progressSkillsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Complete a case to see your skills here.'**
  String get progressSkillsEmpty;

  /// No description provided for @progressSkillsHint.
  ///
  /// In en, this message translates to:
  /// **'Based on your first try at your latest cases.'**
  String get progressSkillsHint;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @reviewOn.
  ///
  /// In en, this message translates to:
  /// **'Practise again from {date}'**
  String reviewOn(DateTime date);

  /// No description provided for @reviewDue.
  ///
  /// In en, this message translates to:
  /// **'Ready to practise again'**
  String get reviewDue;

  /// No description provided for @progressDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These scores are about fictional scenes. They do not measure how well you understand people in real life.'**
  String get progressDisclaimer;

  /// No description provided for @rankObserver.
  ///
  /// In en, this message translates to:
  /// **'Observer'**
  String get rankObserver;

  /// No description provided for @rankClueFinder.
  ///
  /// In en, this message translates to:
  /// **'Clue Finder'**
  String get rankClueFinder;

  /// No description provided for @rankContextDetective.
  ///
  /// In en, this message translates to:
  /// **'Context Detective'**
  String get rankContextDetective;

  /// No description provided for @rankConversationExplorer.
  ///
  /// In en, this message translates to:
  /// **'Conversation Explorer'**
  String get rankConversationExplorer;

  /// No description provided for @rankMasterObserver.
  ///
  /// In en, this message translates to:
  /// **'Master Observer'**
  String get rankMasterObserver;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsDeviceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get settingsDeviceLanguage;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @settingsTextDevice.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get settingsTextDevice;

  /// No description provided for @settingsTextLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get settingsTextLarge;

  /// No description provided for @settingsTextExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get settingsTextExtraLarge;

  /// No description provided for @settingsMotion.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get settingsMotion;

  /// No description provided for @settingsReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReduceMotion;

  /// No description provided for @settingsReduceMotionHint.
  ///
  /// In en, this message translates to:
  /// **'Scenes wait for you to tap, and screens change without animation.'**
  String get settingsReduceMotionHint;

  /// No description provided for @settingsFailed.
  ///
  /// In en, this message translates to:
  /// **'The setting could not be saved.'**
  String get settingsFailed;

  /// Opens the picture of the current moment full screen.
  ///
  /// In en, this message translates to:
  /// **'Look closer'**
  String get sceneInspect;

  /// No description provided for @inspectHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch or use the buttons to zoom in.'**
  String get inspectHint;

  /// No description provided for @inspectZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get inspectZoomIn;

  /// No description provided for @inspectZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get inspectZoomOut;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @medalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your medals'**
  String get medalsTitle;

  /// No description provided for @medalsCount.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} earned'**
  String medalsCount(int earned, int total);

  /// Shown in the debrief when medals were earned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New medal: {names}} other{New medals: {names}}}'**
  String medalNew(int count, String names);

  /// No description provided for @medalEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get medalEarned;

  /// No description provided for @medalNotEarned.
  ///
  /// In en, this message translates to:
  /// **'Not earned yet'**
  String get medalNotEarned;

  /// No description provided for @medalFirstCase.
  ///
  /// In en, this message translates to:
  /// **'First case'**
  String get medalFirstCase;

  /// No description provided for @medalFirstCaseHow.
  ///
  /// In en, this message translates to:
  /// **'Complete your first case.'**
  String get medalFirstCaseHow;

  /// No description provided for @medalCafe.
  ///
  /// In en, this message translates to:
  /// **'Café regular'**
  String get medalCafe;

  /// No description provided for @medalCafeHow.
  ///
  /// In en, this message translates to:
  /// **'Complete every case in the café.'**
  String get medalCafeHow;

  /// No description provided for @medalOffice.
  ///
  /// In en, this message translates to:
  /// **'Office insider'**
  String get medalOffice;

  /// No description provided for @medalOfficeHow.
  ///
  /// In en, this message translates to:
  /// **'Complete every case at the office.'**
  String get medalOfficeHow;

  /// No description provided for @medalPark.
  ///
  /// In en, this message translates to:
  /// **'Park stroller'**
  String get medalPark;

  /// No description provided for @medalParkHow.
  ///
  /// In en, this message translates to:
  /// **'Complete every case in the park.'**
  String get medalParkHow;

  /// No description provided for @medalObservation.
  ///
  /// In en, this message translates to:
  /// **'Sharp eye'**
  String get medalObservation;

  /// No description provided for @medalObservationHow.
  ///
  /// In en, this message translates to:
  /// **'Earn all points for observation in a case.'**
  String get medalObservationHow;

  /// No description provided for @medalUncertainty.
  ///
  /// In en, this message translates to:
  /// **'Open mind'**
  String get medalUncertainty;

  /// No description provided for @medalUncertaintyHow.
  ///
  /// In en, this message translates to:
  /// **'Earn all points for an open mind in a case.'**
  String get medalUncertaintyHow;

  /// No description provided for @medalContext.
  ///
  /// In en, this message translates to:
  /// **'Context seeker'**
  String get medalContext;

  /// No description provided for @medalContextHow.
  ///
  /// In en, this message translates to:
  /// **'Earn all points for context in a case.'**
  String get medalContextHow;

  /// No description provided for @medalResponse.
  ///
  /// In en, this message translates to:
  /// **'Kind words'**
  String get medalResponse;

  /// No description provided for @medalResponseHow.
  ///
  /// In en, this message translates to:
  /// **'Earn all points for a respectful response in a case.'**
  String get medalResponseHow;

  /// No description provided for @medalAllCases.
  ///
  /// In en, this message translates to:
  /// **'City expert'**
  String get medalAllCases;

  /// No description provided for @medalAllCasesHow.
  ///
  /// In en, this message translates to:
  /// **'Complete every case in the city.'**
  String get medalAllCasesHow;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
