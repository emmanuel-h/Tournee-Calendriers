import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// The app's name: title bar, task switcher, placeholder home.
  ///
  /// In fr, this message translates to:
  /// **'Tournée des calendriers'**
  String get appTitle;

  /// Title of the create-a-sector screen (PLAN §5.2).
  ///
  /// In fr, this message translates to:
  /// **'Nouveau secteur'**
  String get screenCreate;

  /// Title of the join screen (PLAN §5.2).
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre un secteur'**
  String get screenJoin;

  /// Title of the waiting-for-approval screen (PLAN §5.2).
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get screenJoinPending;

  /// Placeholder title of the street screen; the real one shows the street's name (PLAN §5.6).
  ///
  /// In fr, this message translates to:
  /// **'Rue'**
  String get screenStreet;

  /// Title of the street edit mode (PLAN §5.5).
  ///
  /// In fr, this message translates to:
  /// **'Modifier la rue'**
  String get screenEditStreet;

  /// Title of the Secteur screen (PLAN §5.8, §5.14) before its sector is read.
  ///
  /// In fr, this message translates to:
  /// **'Secteur'**
  String get screenSector;

  /// Title of the settings screen (PLAN §5.9).
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get screenSettings;

  /// Title of the trash screen (PLAN §5.11).
  ///
  /// In fr, this message translates to:
  /// **'Corbeille'**
  String get screenTrash;

  /// Screen-reader name of a house still to visit.
  ///
  /// In fr, this message translates to:
  /// **'à faire'**
  String get tileStatusToDo;

  /// Screen-reader name of a visited house.
  ///
  /// In fr, this message translates to:
  /// **'fait'**
  String get tileStatusDone;

  /// Screen-reader name of a house or door whose residents did not want a calendar (status « Refusé », #113); also the word of the snackbar « N° 9 : refusé » and of the map legend.
  ///
  /// In fr, this message translates to:
  /// **'refusé'**
  String get tileStatusRefused;

  /// Screen-reader name of a house where nobody answered.
  ///
  /// In fr, this message translates to:
  /// **'personne'**
  String get tileStatusNobodyHome;

  /// Screen-reader name of a house or door to visit again later (status « Repasser »), or of a building with its own « repasser ».
  ///
  /// In fr, this message translates to:
  /// **'repasser'**
  String get tileStatusComeBack;

  /// Screen-reader label of a house tile, e.g. « Numéro 3bis, fait ».
  ///
  /// In fr, this message translates to:
  /// **'Numéro {number}, {status}'**
  String houseTileSemantics(String number, String status);

  /// Screen-reader label of a partly visited building tile; « ouvrir » says a tap opens its grid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro {number}, immeuble, {done} sur {total} faits, ouvrir'**
  String buildingTileSemantics(String number, int done, int total);

  /// Screen-reader label of a building tile with no door done, every door done, or its own « repasser », e.g. « Numéro 8, immeuble, fait, ouvrir ».
  ///
  /// In fr, this message translates to:
  /// **'Numéro {number}, immeuble, {status}, ouvrir'**
  String buildingStatusTileSemantics(String number, String status);

  /// Name of the status « to do », on its button and in the title of the status picker.
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get statusToDo;

  /// Name of the status « done », on its button and in the title of the status picker.
  ///
  /// In fr, this message translates to:
  /// **'Fait'**
  String get statusDone;

  /// Name of the status « refused » (no calendar wanted, #113), on its button and in the title of the status picker.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get statusRefused;

  /// Name of the status « nobody home », on its button and in the title of the status picker.
  ///
  /// In fr, this message translates to:
  /// **'Personne'**
  String get statusNobodyHome;

  /// Name of the status « come back later », on its button and in the title of the status picker.
  ///
  /// In fr, this message translates to:
  /// **'Repasser'**
  String get statusComeBack;

  /// Next to the status glyph of a tile or a door tried two times or more with nobody home (#80), e.g. « ×3 ».
  ///
  /// In fr, this message translates to:
  /// **'×{count}'**
  String tileTries(int count);

  /// Screen-reader end of the label of a house or door « personne » tried two times or more: « Numéro 7, personne, 3e passage ».
  ///
  /// In fr, this message translates to:
  /// **'{count}e passage'**
  String tileTriesNobodyHome(int count);

  /// How many times nobody was home, in a house or door sheet (#80), and at the end of the screen-reader label of a tile done or « repasser » tried two times or more: « Numéro 7, fait, 2 passages sans personne ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} passage sans personne} other{{count} passages sans personne}}'**
  String nobodyHomeTries(int count);

  /// « ✗ Personne » of the status picker on a house or door « personne » or « repasser » already tried with nobody home (#80, HouseNobody mockup): one more try, the status « Personne ».
  ///
  /// In fr, this message translates to:
  /// **'De nouveau personne'**
  String get nobodyHomeAgain;

  /// Snackbar once the status picker of a house closed on a status it stored (PLAN §5.6), with « Annuler »: « N° 7 : personne ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} : {status}'**
  String houseStatusStored(String number, String status);

  /// Snackbar once the status picker made a house « personne » tried two times or more (#80): « N° 3bis : personne (3e passage) ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} : {status} ({count}e passage)'**
  String houseStatusStoredTries(String number, String status, int count);

  /// Snackbar once the status picker of a door of the building grid stored a status: « Porte 51 : fait ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} : {status}'**
  String doorStatusStored(String label, String status);

  /// Snackbar once the status picker made a door « personne » tried two times or more: « Porte 51 : personne (3e passage) ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} : {status} ({count}e passage)'**
  String doorStatusStoredTries(String label, String status, int count);

  /// Hint at the bottom of the street screen while no snackbar shows (PLAN §5.6): a tap on a house opens its status picker.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur une maison pour changer son statut'**
  String get streetHint;

  /// Hint under the doors of the building grid (PLAN §5.7): a tap on a door opens its status picker.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur une porte pour changer son statut'**
  String get gridHint;

  /// Screen-reader label of a house tile of the street screen, which opens the status picker: « Numéro 7, à faire, changer le statut ».
  ///
  /// In fr, this message translates to:
  /// **'Numéro {number}, {status}, changer le statut'**
  String houseTilePickSemantics(String number, String status);

  /// Title of the status picker of a house (House mockup), its status in grey beside it.
  ///
  /// In fr, this message translates to:
  /// **'N° {number}'**
  String statusPickerHouse(String number);

  /// Title of the status picker of a door of the building grid (Building mockup): « Porte 51 · Fait ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} · {status}'**
  String statusPickerDoor(String label, String status);

  /// Title of the step of the status picker that asks when to come back, after « Repasser » (HouseComeBack mockup): « N° 5 · quand repasser ? », « Porte 51 · quand repasser ? ».
  ///
  /// In fr, this message translates to:
  /// **'{subject} · quand repasser ?'**
  String statusPickerComeBack(String subject);

  /// Button that closes the « quand repasser ? » step of the status picker; each day and hour is already stored.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get statusPickerValidate;

  /// How many calendars a house or door done took, in its status picker (#114, RunStreet mockup), and at the end of the screen-reader label of a tile or door with two or more: « Numéro 9, fait, 2 calendriers ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} calendrier} other{{count} calendriers}}'**
  String houseCalendars(int count);

  /// Screen-reader name and tooltip of the « − » beside « 2 calendriers » in the status picker (#114); disabled at one calendar. Never changes a don.
  ///
  /// In fr, this message translates to:
  /// **'Enlever un calendrier'**
  String get removeCalendar;

  /// Screen-reader name and tooltip of the ✕ of the status picker: closes it, nothing more stored.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get statusPickerClose;

  /// Tooltip of the ✏ button of the street screen, which opens the edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la rue'**
  String get editStreetAction;

  /// Toggle of the street screen that hides the done houses.
  ///
  /// In fr, this message translates to:
  /// **'Masquer faits'**
  String get hideDone;

  /// Header of the column of odd numbers.
  ///
  /// In fr, this message translates to:
  /// **'Côté impair'**
  String get oddSide;

  /// Header of the column of even numbers.
  ///
  /// In fr, this message translates to:
  /// **'Côté pair'**
  String get evenSide;

  /// Screen-reader label of the counts of the street screen (« 31/42 · ⊘ 2 · ✗ 3 · ↻ 1 »); « faits » counts the done and refused houses together (#113). French puts 0 and 1 in the singular.
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total} faits, {refused, plural, one{{refused} refusé} other{{refused} refusés}}, {nobodyHome} personne, {comeBack} à repasser'**
  String streetCountsSemantics(
    int done,
    int total,
    int refused,
    int nobodyHome,
    int comeBack,
  );

  /// Street screen opened for a street that is not on the phone or is in the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Cette rue n\'est plus sur ce téléphone.'**
  String get streetGone;

  /// Screen-reader name of the group of status buttons of the status picker of a house or door (PLAN §5.6).
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get houseStatusGroup;

  /// Box of the building's own « Repasser » sheet: the residents asked the team to come back later.
  ///
  /// In fr, this message translates to:
  /// **'Repasser'**
  String get comeBack;

  /// Title of the block of the house, door and building sheets that says when to come back: day chips, an hour list and a summary line (HouseComeBack mockup, #81). Greyed unless the status is « Repasser ».
  ///
  /// In fr, this message translates to:
  /// **'Quand repasser ?'**
  String get comeBackWhenLabel;

  /// Screen-reader name of the row of day chips of « Quand repasser ? ».
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get comeBackDayGroup;

  /// Day chip of « Quand repasser ? »: today.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get comeBackToday;

  /// Day chip of « Quand repasser ? »: tomorrow.
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get comeBackTomorrow;

  /// Screen-reader name of the round 📅 button after « Aujourd'hui » and « Demain » in « Quand repasser ? »: it opens the calendar for any other day (#82).
  ///
  /// In fr, this message translates to:
  /// **'Autre jour'**
  String get comeBackOtherDay;

  /// What a screen reader says for the 📅 button of « Quand repasser ? » when the day chosen is neither today nor tomorrow (picked in the calendar, gone, or set by a teammate): « Autre jour, dimanche 15 novembre ».
  ///
  /// In fr, this message translates to:
  /// **'Autre jour, {day}'**
  String comeBackOtherDaySemantics(DateTime day);

  /// Label of the hour list of « Quand repasser ? ».
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get comeBackHourLabel;

  /// First choice of the hour list of « Quand repasser ? »: the day only.
  ///
  /// In fr, this message translates to:
  /// **'Pas d\'heure'**
  String get comeBackNoHour;

  /// An hour of the list of « Quand repasser ? », 8 to 21.
  ///
  /// In fr, this message translates to:
  /// **'{hour} h'**
  String comeBackHour(int hour);

  /// Summary line of « Quand repasser ? » while no day is chosen.
  ///
  /// In fr, this message translates to:
  /// **'Aucun jour sélectionné'**
  String get comeBackNoDay;

  /// Summary line of « Quand repasser ? »: today, without hour.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get comeBackOnToday;

  /// Summary line of « Quand repasser ? »: today at about an hour.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui vers {hour} h'**
  String comeBackOnTodayAt(int hour);

  /// Summary line of « Quand repasser ? »: tomorrow, without hour.
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get comeBackOnTomorrow;

  /// Summary line of « Quand repasser ? »: tomorrow at about an hour.
  ///
  /// In fr, this message translates to:
  /// **'Demain vers {hour} h'**
  String comeBackOnTomorrowAt(int hour);

  /// Summary line of « Quand repasser ? » when the day chosen was yesterday: it is past.
  ///
  /// In fr, this message translates to:
  /// **'C\'était hier'**
  String get comeBackOnYesterday;

  /// Summary line of « Quand repasser ? » when the time chosen was yesterday at about an hour: it is past.
  ///
  /// In fr, this message translates to:
  /// **'C\'était hier vers {hour} h'**
  String comeBackOnYesterdayAt(int hour);

  /// Summary line of « Quand repasser ? »: a day after tomorrow, without hour (« Le samedi 24 oct. »).
  ///
  /// In fr, this message translates to:
  /// **'Le {day}'**
  String comeBackOnDay(DateTime day);

  /// Summary line of « Quand repasser ? »: a day after tomorrow at about an hour (« Le samedi 24 oct. vers 18 h », mockup HouseComeBack).
  ///
  /// In fr, this message translates to:
  /// **'Le {day} vers {hour} h'**
  String comeBackOnDayAt(DateTime day, int hour);

  /// Summary line of « Quand repasser ? » when the day chosen is before yesterday: it is past (« C'était le mercredi 14 oct. »).
  ///
  /// In fr, this message translates to:
  /// **'C\'était le {day}'**
  String comeBackPastDay(DateTime day);

  /// Summary line of « Quand repasser ? » when the time chosen is before yesterday at about an hour: it is past.
  ///
  /// In fr, this message translates to:
  /// **'C\'était le {day} vers {hour} h'**
  String comeBackPastDayAt(DateTime day, int hour);

  /// Last change of a house, made today, by nobody the phone can name.
  ///
  /// In fr, this message translates to:
  /// **'Modifié à {time}'**
  String houseChangedToday(DateTime time);

  /// Last change of a house, made before today: « Modifié le 3 oct. à 14:02 ».
  ///
  /// In fr, this message translates to:
  /// **'Modifié le {day} à {time}'**
  String houseChangedOn(DateTime day, DateTime time);

  /// Last change of a house, made today by a member: « Modifié par Léa · 14:02 » (PLAN §5.7).
  ///
  /// In fr, this message translates to:
  /// **'Modifié par {name} · {time}'**
  String houseChangedByToday(String name, DateTime time);

  /// Last change of a house, made before today by a member: « Modifié par Léa · 3 oct. à 14:02 ».
  ///
  /// In fr, this message translates to:
  /// **'Modifié par {name} · {day} à {time}'**
  String houseChangedByOn(String name, DateTime day, DateTime time);

  /// The name of the member on the phone in « Modifié par vous · 14:02 ».
  ///
  /// In fr, this message translates to:
  /// **'vous'**
  String get houseChangedByMe;

  /// House sheet of a number that was removed meanwhile, or whose street went to the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro n\'est plus dans cette rue.'**
  String get houseGone;

  /// Button of the number sheet of edit mode that opens « Décrire l'immeuble » (PLAN §5.5).
  ///
  /// In fr, this message translates to:
  /// **'Transformer en immeuble…'**
  String get transformToBuilding;

  /// Button that closes a confirmation without doing anything.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// Title of the sheet that lays a building out (« Transformer en immeuble… », « Modifier les étages », PLAN §5.7).
  ///
  /// In fr, this message translates to:
  /// **'Décrire l\'immeuble'**
  String get buildingSetupTitle;

  /// Stepper of the building setup: how many staircases.
  ///
  /// In fr, this message translates to:
  /// **'Escaliers'**
  String get setupStaircases;

  /// Stepper of the building setup: the floors, from the RdC up.
  ///
  /// In fr, this message translates to:
  /// **'Étages'**
  String get setupFloors;

  /// Stepper of the building setup: doors on each floor.
  ///
  /// In fr, this message translates to:
  /// **'Portes par étage'**
  String get setupDoorsPerFloor;

  /// Screen-reader name of the − button of the staircases stepper.
  ///
  /// In fr, this message translates to:
  /// **'Un escalier de moins'**
  String get setupFewerStaircases;

  /// Screen-reader name of the + button of the staircases stepper.
  ///
  /// In fr, this message translates to:
  /// **'Un escalier de plus'**
  String get setupMoreStaircases;

  /// Screen-reader name of the − button of the floors stepper.
  ///
  /// In fr, this message translates to:
  /// **'Un étage de moins'**
  String get setupFewerFloors;

  /// Screen-reader name of the + button of the floors stepper.
  ///
  /// In fr, this message translates to:
  /// **'Un étage de plus'**
  String get setupMoreFloors;

  /// Screen-reader name of the − button of the doors stepper.
  ///
  /// In fr, this message translates to:
  /// **'Une porte de moins'**
  String get setupFewerDoors;

  /// Screen-reader name of the + button of the doors stepper.
  ///
  /// In fr, this message translates to:
  /// **'Une porte de plus'**
  String get setupMoreDoors;

  /// Screen-reader label of the value of a stepper, read again after each tap.
  ///
  /// In fr, this message translates to:
  /// **'{label} : {value}'**
  String setupStepperSemantics(String label, String value);

  /// Box of the building setup: ticked, one « Étages » and one « Portes par étage » stepper set every staircase alike; unticked, each staircase has its own.
  ///
  /// In fr, this message translates to:
  /// **'Même chose pour chaque escalier'**
  String get setupSameForEach;

  /// Header above the steppers of one staircase in the building setup, shown in capitals (« ESC. A »).
  ///
  /// In fr, this message translates to:
  /// **'Esc. {letter}'**
  String setupStaircaseHeader(String letter);

  /// Screen-reader name of a stepper or of its (−)/(+) when each staircase has its own: « Étages, escalier B ».
  ///
  /// In fr, this message translates to:
  /// **'{text}, escalier {letter}'**
  String setupForStaircase(String text, String letter);

  /// Value of the floors stepper when the floors are unknown: the doors make one « Logements » row.
  ///
  /// In fr, this message translates to:
  /// **'Inconnus'**
  String get setupFloorsUnknown;

  /// Value of the floors stepper: from the RdC to the top floor.
  ///
  /// In fr, this message translates to:
  /// **'RdC–{top}'**
  String setupFloorsRange(String top);

  /// Choice of how the doors are labelled.
  ///
  /// In fr, this message translates to:
  /// **'Numéros des portes'**
  String get setupLabelStyle;

  /// Door labels: floor then door number.
  ///
  /// In fr, this message translates to:
  /// **'51, 52…'**
  String get labelStyleNumber;

  /// Door labels: floor then a letter.
  ///
  /// In fr, this message translates to:
  /// **'5A, 5B…'**
  String get labelStyleLetter;

  /// Door labels typed by hand later (placeholders 1, 2, 3… until then).
  ///
  /// In fr, this message translates to:
  /// **'Libres'**
  String get labelStyleFree;

  /// Header of the preview of the building setup.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu · {count, plural, =1{1 logement} other{{count} logements}}'**
  String setupPreviewTitle(int count);

  /// Start of the part of the preview line of one staircase, when the staircases differ.
  ///
  /// In fr, this message translates to:
  /// **'Esc. {letter} : '**
  String setupPreviewStaircaseOne(String letter);

  /// Start of the preview line when the building has two staircases.
  ///
  /// In fr, this message translates to:
  /// **'Esc. {first} et {last} : '**
  String setupPreviewStaircasesTwo(String first, String last);

  /// Start of the preview line when the building has three staircases or more.
  ///
  /// In fr, this message translates to:
  /// **'Esc. {first} à {last} : '**
  String setupPreviewStaircasesMany(String first, String last);

  /// The labels of the first and last doors of a floor, in the preview.
  ///
  /// In fr, this message translates to:
  /// **'{first}–{last}'**
  String setupPreviewRange(String first, String last);

  /// Under the preview of the building setup.
  ///
  /// In fr, this message translates to:
  /// **'Chaque étage pourra être modifié par la suite (porte en plus ou en moins).'**
  String get setupPreviewHint;

  /// Lays the building out as described.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get setupValidate;

  /// Refusal of the staircases stepper below one.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 1 escalier.'**
  String get setupNoStaircase;

  /// Refusal of the staircases stepper above the limit.
  ///
  /// In fr, this message translates to:
  /// **'{max} escaliers au plus (A à Z).'**
  String setupTooManyStaircases(int max);

  /// Refusal of the floors stepper below « Inconnus ».
  ///
  /// In fr, this message translates to:
  /// **'Les sous-sols ne sont pas comptés.'**
  String get setupBelowGroundFloor;

  /// Refusal of the floors stepper above the limit.
  ///
  /// In fr, this message translates to:
  /// **'{max} étages au plus.'**
  String setupTooManyFloors(int max);

  /// Refusal of the doors stepper below one.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 1 porte par étage.'**
  String get setupNoDoor;

  /// Refusal of the letter labels (or of one more door with them) past Z.
  ///
  /// In fr, this message translates to:
  /// **'{max} portes par étage au plus avec 5A, 5B…'**
  String setupTooManyDoorsForLetters(int max);

  /// Refusal of a stepper that would pass the most dwellings of a building.
  ///
  /// In fr, this message translates to:
  /// **'{max} logements au plus par immeuble.'**
  String setupTooManyDwellings(int max);

  /// Title of the confirmation when a new layout drops doors that have marks.
  ///
  /// In fr, this message translates to:
  /// **'Modifier les étages ?'**
  String get setupConfirmTitle;

  /// Body of the confirmation when a new layout drops doors that have marks.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 porte marquée n\'existe plus dans ce plan : son statut et son « repasser » seront perdus.} other{{count} portes marquées n\'existent plus dans ce plan : leurs statuts et « repasser » seront perdus.}}'**
  String setupConfirmBody(int count);

  /// Confirms a new layout that drops doors with marks.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get setupConfirmAction;

  /// Screen-reader name and tooltip of the ✕ of the edit mode, which leaves it (the name is kept, as with OK).
  ///
  /// In fr, this message translates to:
  /// **'Quitter la modification'**
  String get editStreetClose;

  /// Button of the edit mode's top bar that keeps the name and leaves (PLAN §5.5).
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get editStreetOk;

  /// Label of the name field of the edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la rue'**
  String get streetNameLabel;

  /// Under the name field when it holds only spaces; the old name is kept.
  ///
  /// In fr, this message translates to:
  /// **'Le nom de la rue ne peut pas être vide.'**
  String get streetNameBlank;

  /// Under the name field when the name is too long; the old name is kept.
  ///
  /// In fr, this message translates to:
  /// **'Nom limité à {max} caractères.'**
  String streetNameTooLong(int max);

  /// Screen-reader name of a number in edit mode; a tap opens its sheet.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le numéro {number}'**
  String editTileSemantics(String number);

  /// Screen-reader name of a building in edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le numéro {number}, immeuble'**
  String editBuildingTileSemantics(String number);

  /// Screen-reader name of the ✕ of a number in edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le numéro {number}'**
  String removeNumberSemantics(String number);

  /// Button under each column of the edit mode; opens « Ajouter des numéros ».
  ///
  /// In fr, this message translates to:
  /// **'+ numéros'**
  String get addNumbersButton;

  /// Under the numbers of the edit mode; ✏ is the grey pen after each number.
  ///
  /// In fr, this message translates to:
  /// **'Touchez ✏ pour renommer un numéro ou le transformer en immeuble.'**
  String get editHint;

  /// Bottom button of the edit mode: sends the street to the Corbeille after a confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la rue'**
  String get deleteStreetAction;

  /// Undo snackbar after ✕ on a number.
  ///
  /// In fr, this message translates to:
  /// **'N° {number} supprimé'**
  String numberRemoved(String number);

  /// Undo snackbar after a number was changed (3 → 3bis). The « → » is drawn as a vector arrow; screen readers hear the text as written.
  ///
  /// In fr, this message translates to:
  /// **'N° {from} → {to}'**
  String numberRenamed(String from, String to);

  /// Undo snackbar after a building was turned back into a single house.
  ///
  /// In fr, this message translates to:
  /// **'N° {number} changé en maison'**
  String backToHouseDone(String number);

  /// Start of the undo snackbar after a ✓ house was turned into a building during a tournée and its dons left the tournée (PLAN §5.21, #171), followed by « · son don de 20 € en espèces est retiré de la tournée ». Not shown when no don left.
  ///
  /// In fr, this message translates to:
  /// **'N° {number} changé en immeuble'**
  String houseToBuildingDone(String number);

  /// Confirms a removal (a number, a street).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// Title of the confirmation before removing a number that has marks.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le n° {number} ?'**
  String confirmRemoveTitle(String number);

  /// Body of the confirmation before removing a number that has marks (PLAN §5.5).
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro a déjà été marqué comme fait (statut, « repasser » ou portes marquées). Ces statuts seront supprimés également.'**
  String get confirmRemoveBody;

  /// Title of the confirmation of « Supprimer la rue ».
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la rue ?'**
  String get confirmDeleteStreetTitle;

  /// Body of the confirmation of « Supprimer la rue ».
  ///
  /// In fr, this message translates to:
  /// **'« {name} » part à la Corbeille avec ses numéros et leurs statuts pour toute l\'équipe.'**
  String confirmDeleteStreetBody(String name);

  /// Title of the sheet opened by « + numéros » (PLAN §5.5); also the screen-reader name of that button.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des numéros'**
  String get addNumbersTitle;

  /// Label of the field of « Ajouter des numéros ».
  ///
  /// In fr, this message translates to:
  /// **'Numéros'**
  String get numbersLabel;

  /// Placeholder of the field of « Ajouter des numéros »: an example.
  ///
  /// In fr, this message translates to:
  /// **'12bis, 21-25'**
  String get numbersPlaceholder;

  /// Under the field of « Ajouter des numéros ».
  ///
  /// In fr, this message translates to:
  /// **'Un numéro, une liste ou une plage (21-25).'**
  String get numbersHelper;

  /// Header of the preview of « Ajouter des numéros ».
  ///
  /// In fr, this message translates to:
  /// **'Aperçu · {count, plural, =1{1 numéro} other{{count} numéros}}'**
  String numbersPreviewTitle(int count);

  /// In the preview: numbers the street already shows, which are skipped.
  ///
  /// In fr, this message translates to:
  /// **'Déjà dans la rue : {numbers}'**
  String numbersAlreadyThere(String numbers);

  /// In the preview: numbers in the Corbeille, which come back with their marks.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Revient de la Corbeille avec ses marques : {numbers}} other{Reviennent de la Corbeille avec leurs marques : {numbers}}}'**
  String numbersFromCorbeille(int count, String numbers);

  /// Adds the numbers typed in « Ajouter des numéros ».
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get addNumbersConfirm;

  /// An item with a dash that is not a range of two plain numbers.
  ///
  /// In fr, this message translates to:
  /// **'« {token} » : une plage relie deux numéros simples, comme 21-25.'**
  String numbersInvalidRange(String token);

  /// The field gives more numbers than allowed at once.
  ///
  /// In fr, this message translates to:
  /// **'{max} numéros au plus à la fois.'**
  String numbersTooMany(int max);

  /// The number field is blank.
  ///
  /// In fr, this message translates to:
  /// **'Tapez un numéro.'**
  String get numberEmpty;

  /// What was typed does not start with a number.
  ///
  /// In fr, this message translates to:
  /// **'« {text} » n\'est pas un numéro.'**
  String numberMalformed(String text);

  /// The number is above the largest house number.
  ///
  /// In fr, this message translates to:
  /// **'« {text} » : {max} au plus.'**
  String numberTooLarge(String text, int max);

  /// What follows the number is not a valid suffix.
  ///
  /// In fr, this message translates to:
  /// **'« {text} » : après le numéro, un complément en lettres sans accent (12bis, 3A).'**
  String numberInvalidSuffix(String text);

  /// The suffix after the number is too long.
  ///
  /// In fr, this message translates to:
  /// **'« {text} » : complément de {max} caractères au plus.'**
  String numberSuffixTooLong(String text, int max);

  /// Label of the number field of a number's sheet in edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Numéro'**
  String get numberLabel;

  /// Gives the house the number typed (3 → 3bis), its marks kept.
  ///
  /// In fr, this message translates to:
  /// **'Changer le numéro'**
  String get renumberAction;

  /// The number typed is shown by another house.
  ///
  /// In fr, this message translates to:
  /// **'Le {number} est déjà dans la rue.'**
  String renumberTaken(String number);

  /// The number typed belongs to a house in the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Le {number} est dans la Corbeille : ajoutez-le avec « + numéros » pour le récupérer, ou choisissez un autre numéro.'**
  String renumberInCorbeille(String number);

  /// Choice of the « Gérer l'immeuble » menu of the building grid: the building becomes a single house again.
  ///
  /// In fr, this message translates to:
  /// **'Changer en maison'**
  String get backToHouseAction;

  /// Title of the confirmation when the doors of the building have marks.
  ///
  /// In fr, this message translates to:
  /// **'Changer en maison ?'**
  String get confirmBackToHouseTitle;

  /// Body of the confirmation when the doors of the building have marks.
  ///
  /// In fr, this message translates to:
  /// **'Les portes de l\'immeuble et leurs marques (statuts, « repasser ») seront perdues.'**
  String get confirmBackToHouseBody;

  /// The ground floor (rez-de-chaussée), in the grid and the setup.
  ///
  /// In fr, this message translates to:
  /// **'RdC'**
  String get floorGround;

  /// The first floor.
  ///
  /// In fr, this message translates to:
  /// **'1er'**
  String get floorFirst;

  /// A floor from the second up: 2e, 3e…
  ///
  /// In fr, this message translates to:
  /// **'{level}e'**
  String floorNth(int level);

  /// The single row of a building whose floors are unknown.
  ///
  /// In fr, this message translates to:
  /// **'Logements'**
  String get floorUnknown;

  /// Screen-reader name of the staircase control of the building grid.
  ///
  /// In fr, this message translates to:
  /// **'Escalier'**
  String get staircaseGroup;

  /// A button of the staircase control: its letter, doors done / doors.
  ///
  /// In fr, this message translates to:
  /// **'Esc. {letter} · {done}/{total}'**
  String staircaseTab(String letter, int done, int total);

  /// Screen-reader name of a button of the staircase control.
  ///
  /// In fr, this message translates to:
  /// **'Escalier {letter}, {done} sur {total} faits'**
  String staircaseTabSemantics(String letter, int done, int total);

  /// A staircase, in the screen-reader name of a door: « Escalier A, 5e, porte 51, fait ».
  ///
  /// In fr, this message translates to:
  /// **'Escalier {letter}'**
  String staircaseSpoken(String letter);

  /// A staircase, in the title of a door sheet: « Esc. A · 5e ».
  ///
  /// In fr, this message translates to:
  /// **'Esc. {letter}'**
  String staircaseShort(String letter);

  /// A door, in the screen-reader name of a door: « Escalier A, 5e, porte 51, fait ».
  ///
  /// In fr, this message translates to:
  /// **'porte {label}'**
  String doorSpoken(String label);

  /// Screen-reader name of the count of the building grid (« ◐ 15/24 »).
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total} logements faits'**
  String buildingCountSemantics(int done, int total);

  /// Screen-reader name and tooltip of the ✕ left of the building grid's number, which closes the grid like a swipe down (PLAN §5.7).
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get gridClose;

  /// Choice of the « Gérer l'immeuble » menu of the building grid that lays the building out again.
  ///
  /// In fr, this message translates to:
  /// **'Modifier les étages'**
  String get editFloors;

  /// Button under the building grid, and title of the menu it opens: Modifier les étages, Modifier les portes, Changer en maison.
  ///
  /// In fr, this message translates to:
  /// **'Gérer l\'immeuble'**
  String get manageBuilding;

  /// Button of a building's sheet in edit mode that opens its grid, where the building is changed.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir l\'immeuble'**
  String get openBuilding;

  /// Button under the building grid that opens the building's own « repasser » and its hint.
  ///
  /// In fr, this message translates to:
  /// **'Repasser'**
  String get buildingDetails;

  /// Building grid or sheet of a number that is no longer a building of the street.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro n\'est plus un immeuble de cette rue.'**
  String get buildingGone;

  /// Door sheet of a door that a new layout removed.
  ///
  /// In fr, this message translates to:
  /// **'Cette porte n\'est plus dans l\'immeuble.'**
  String get doorGone;

  /// Choice of the « Gérer l'immeuble » menu of the building grid, and title of the screen that adds, removes and renames doors floor by floor (PLAN §5.7).
  ///
  /// In fr, this message translates to:
  /// **'Modifier les portes'**
  String get adjustDoorsAction;

  /// Screen-reader name and tooltip of the ✕ of « Modifier les portes », which leaves it (every change is already stored).
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get adjustDoorsClose;

  /// Under the floors of « Modifier les portes ».
  ///
  /// In fr, this message translates to:
  /// **'Touchez une porte pour la renommer (« Gauche », « 5A »…).'**
  String get adjustDoorsHint;

  /// Screen-reader name of a door of « Modifier les portes »: a tap opens its rename sheet.
  ///
  /// In fr, this message translates to:
  /// **'Renommer la porte {label}'**
  String renameDoorSemantics(String label);

  /// Screen-reader name and tooltip of the ✕ of a door.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la porte {label}'**
  String removeDoorSemantics(String label);

  /// Screen-reader name of the « + » at the end of a floor from the 1er up.
  ///
  /// In fr, this message translates to:
  /// **'Une porte de plus au {floor}'**
  String addDoorSemantics(String floor);

  /// Screen-reader name of the « + » at the end of the RdC.
  ///
  /// In fr, this message translates to:
  /// **'Une porte de plus au rez-de-chaussée'**
  String get addDoorGroundSemantics;

  /// Screen-reader name of the « + » of the « Logements » row (floors unknown).
  ///
  /// In fr, this message translates to:
  /// **'Une porte de plus'**
  String get addDoorUnknownFloorSemantics;

  /// Undo snackbar after ✕ on a door.
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} supprimée'**
  String doorRemoved(String label);

  /// Undo snackbar after « + » at the end of a floor.
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} ajoutée'**
  String doorAdded(String label);

  /// Undo snackbar after a door was renamed (11 → Gauche). The « → » is drawn as a vector arrow; screen readers hear the text as written.
  ///
  /// In fr, this message translates to:
  /// **'Porte {from} → {to}'**
  String doorRenamed(String from, String to);

  /// Title of the confirmation before removing a door that has a mark.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la porte {label} ?'**
  String confirmRemoveDoorTitle(String label);

  /// Body of the confirmation before removing a door that has a mark.
  ///
  /// In fr, this message translates to:
  /// **'Elle a déjà une marque (fait, personne ou repasser), qui partira avec elle. « Annuler » la ramène juste après.'**
  String get confirmRemoveDoorBody;

  /// Closes a confirmation, keeping what it was about to remove.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get keep;

  /// ✕ on the only door left in a building: a building keeps at least one door.
  ///
  /// In fr, this message translates to:
  /// **'C\'est la dernière porte de l\'immeuble. Pour le transformer en maison, revenez à l\'immeuble : « Gérer l\'immeuble », puis « Changer en maison ».'**
  String get lastDoorRefused;

  /// Title of the rename sheet of a door, and what « … · quand repasser ? » is about in its status picker.
  ///
  /// In fr, this message translates to:
  /// **'Porte {label}'**
  String doorTitle(String label);

  /// Label of the field of the rename sheet of a door.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la porte'**
  String get doorNameLabel;

  /// Gives the door the name typed, its marks kept.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get renameDoorAction;

  /// Another door of the same floor has the name typed.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est déjà pris à cet étage.'**
  String get doorLabelTaken;

  /// The name typed for a door is empty.
  ///
  /// In fr, this message translates to:
  /// **'Le nom de la porte ne peut pas être vide.'**
  String get doorLabelBlank;

  /// The name typed for a door is too long.
  ///
  /// In fr, this message translates to:
  /// **'Nom limité à {max} caractères.'**
  String doorLabelTooLong(int max);

  /// Placeholder and screen-reader name of the field that filters a list of streets by name.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer les rues…'**
  String get filterStreetsHint;

  /// Title of the panel of Accueil with no secteur open (PLAN §5.0, NoSector mockup).
  ///
  /// In fr, this message translates to:
  /// **'Aucun secteur ouvert'**
  String get noSectorTitle;

  /// Accueil with no secteur open, under « Aucun secteur ouvert »: what to do (PLAN §5.0).
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez le secteur de votre équipe avec le code qu\'on vous a donné.'**
  String get noSectorBody;

  /// Line at the bottom of Accueil's panel while changes made on this phone wait to be sent (PLAN §5.3, §7), after a cloud glyph. Firestore tells only which streets have writes waiting, so it counts streets, not changes. Never shown for 0.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Modifications d\'une rue en attente d\'envoi} other{Modifications de {count} rues en attente d\'envoi}}'**
  String pendingSyncLine(int count);

  /// Shown when the street filter keeps no street.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rue ne correspond à « {filter} ».'**
  String filterNoMatch(String filter);

  /// Progress of a street in the start list: doors done / doors.
  ///
  /// In fr, this message translates to:
  /// **'{done}/{total}'**
  String streetProgress(int done, int total);

  /// Screen-reader label of a street row of the start list.
  ///
  /// In fr, this message translates to:
  /// **'{name}, {done} sur {total} faits'**
  String streetRowSemantics(String name, int done, int total);

  /// Screen-reader label of a street row whose doors are all done.
  ///
  /// In fr, this message translates to:
  /// **'{name}, terminée, {total} sur {total} faits'**
  String streetRowCompleteSemantics(String name, int total);

  /// Label of the commune field of the import screen.
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get communeLabel;

  /// Placeholder of the commune field of the import screen.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la commune'**
  String get communeHint;

  /// A commune suggestion, or the chosen commune, with its postcode.
  ///
  /// In fr, this message translates to:
  /// **'{name} ({postcode})'**
  String communeWithPostcode(String name, String postcode);

  /// A commune with several postcodes: the first, then an ellipsis.
  ///
  /// In fr, this message translates to:
  /// **'{name} ({postcode}…)'**
  String communeWithPostcodes(String name, String postcode);

  /// The commune search found nothing.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commune ne porte ce nom.'**
  String get communeNoneFound;

  /// The commune search could not reach the service.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessayez la recherche de commune quand le téléphone capte à nouveau.'**
  String get communeSearchNoNetwork;

  /// Both commune searches (geo.api.gouv.fr, then the Géoplateforme) failed while the phone has a connection: refused, an error or an unreadable answer (#137).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de chercher les communes pour l\'instant. Réessayez plus tard.'**
  String get communeSearchServiceError;

  /// While the streets of the chosen commune are being listed.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des rues…'**
  String get streetsLoading;

  /// The address base (BAN) could not be reached.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessayez quand le téléphone capte.'**
  String get addressNoNetwork;

  /// The address base (BAN) refused the connection or answered with an error, while the phone has a connection (#137).
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ajouter des rues pour l\'instant. Réessayez plus tard.'**
  String get addressServiceError;

  /// The address base (BAN) does not know the commune or a street.
  ///
  /// In fr, this message translates to:
  /// **'La base d\'adresses ne connaît pas cette commune ou certaines de ses rues.'**
  String get addressNotFound;

  /// Button that tries a failed network call again.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// Above the import checklist: the commune's streets and how many are ticked.
  ///
  /// In fr, this message translates to:
  /// **'{total, plural, =1{1 rue} other{{total} rues}} · {checked, plural, =0{0 cochée} =1{1 cochée} other{{checked} cochées}}'**
  String importStreetCount(int total, int checked);

  /// Ticks every street the filter shows.
  ///
  /// In fr, this message translates to:
  /// **'Tout cocher'**
  String get checkAll;

  /// Unticks every street the filter shows.
  ///
  /// In fr, this message translates to:
  /// **'Tout décocher'**
  String get uncheckAll;

  /// How many house numbers the address base lists for a street.
  ///
  /// In fr, this message translates to:
  /// **'{count} n°'**
  String streetNumberCount(int count);

  /// How many house numbers the part chosen for a ticked street of « Liste » keeps, of all its numbers (PLAN §5.15).
  ///
  /// In fr, this message translates to:
  /// **'{kept} n° sur {total}'**
  String streetNumberCountOf(int kept, int total);

  /// A street of the import checklist imported before and now in the Corbeille: ticking it brings it back with its marks.
  ///
  /// In fr, this message translates to:
  /// **'dans la Corbeille'**
  String get inCorbeille;

  /// Message on the start screen after an import that only brought streets back from the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rue restaurée} other{{count} rues restaurées}}'**
  String importRestored(int count);

  /// Title of the debug-only component gallery, and of the button opening it.
  ///
  /// In fr, this message translates to:
  /// **'Composants'**
  String get galleryTitle;

  /// Gallery section: buttons.
  ///
  /// In fr, this message translates to:
  /// **'Boutons'**
  String get galleryButtons;

  /// Gallery sample label of a primary button.
  ///
  /// In fr, this message translates to:
  /// **'Bouton principal'**
  String get galleryPrimaryButton;

  /// Gallery sample label of a disabled button.
  ///
  /// In fr, this message translates to:
  /// **'Bouton désactivé'**
  String get galleryDisabledButton;

  /// Gallery sample label of a secondary button.
  ///
  /// In fr, this message translates to:
  /// **'Bouton secondaire'**
  String get gallerySecondaryButton;

  /// Gallery sample label of a 52 dp button.
  ///
  /// In fr, this message translates to:
  /// **'Bouton compact'**
  String get galleryCompactButton;

  /// Gallery section: status tiles.
  ///
  /// In fr, this message translates to:
  /// **'Tuiles de statut'**
  String get galleryStatusTiles;

  /// Gallery section: bottom sheet and snackbar.
  ///
  /// In fr, this message translates to:
  /// **'Feuille et message'**
  String get gallerySheetAndSnackBar;

  /// Gallery button that opens the sample bottom sheet.
  ///
  /// In fr, this message translates to:
  /// **'Afficher la feuille'**
  String get galleryShowSheet;

  /// Title of the sample bottom sheet.
  ///
  /// In fr, this message translates to:
  /// **'Rue des Lilas'**
  String get gallerySheetTitle;

  /// Body of the sample bottom sheet.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu de la feuille se place ici.'**
  String get gallerySheetBody;

  /// Gallery button that shows the sample snackbar.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le message'**
  String get galleryShowSnackBar;

  /// Sample snackbar message, as after marking a house.
  ///
  /// In fr, this message translates to:
  /// **'7 → Personne'**
  String get gallerySnackBarMessage;

  /// Action that reverts the last change (snackbar).
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get undo;

  /// Title of the dialog shown over any screen when the phone could not write a change (its storage is full).
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement impossible'**
  String get saveFailedTitle;

  /// Body of that dialog. The change still shows and is kept at the next write of the street that succeeds; it is lost if the app closes first.
  ///
  /// In fr, this message translates to:
  /// **'Le téléphone n\'a pas pu enregistrer le dernier changement : sa mémoire est peut-être pleine. Libérez de la place avant de fermer l\'application.'**
  String get saveFailedBody;

  /// Button that closes that dialog.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get saveFailedOk;

  /// Title of the open sector on the start screen (PLAN §5.3) and of a row of « Mes secteurs ».
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} · {year}'**
  String sectorTitle(String number, String year);

  /// Screen-reader label of Accueil's title, a button that opens Secteur (PLAN §5.14, #135); with the join requests waiting, which its red dot shows.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{{title}, {centre}} =1{{title}, {centre}, 1 demande en attente} other{{title}, {centre}, {count} demandes en attente}}'**
  String sectorTitleSemantics(int count, String title, String centre);

  /// Title of the sheet listing the member's sectors (PLAN §5.3), and of its row in Paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Mes secteurs'**
  String get mySectorsTitle;

  /// « Mes secteurs » when the phone knows no sector yet.
  ///
  /// In fr, this message translates to:
  /// **'Aucun secteur pour l\'instant.'**
  String get mySectorsEmpty;

  /// Second line of a sector the member asked to join, not accepted yet (Switcher mockup).
  ///
  /// In fr, this message translates to:
  /// **'{centre} · votre demande est en attente'**
  String mySectorsPending(String centre);

  /// Screen-reader label of the open sector in « Mes secteurs ».
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, secteur ouvert'**
  String mySectorsOpenSemantics(String title, String centre);

  /// Screen-reader label of another sector in « Mes secteurs »: a tap opens it.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, ouvrir'**
  String mySectorsClosedSemantics(String title, String centre);

  /// Second line of a sector not open where join requests wait for an answer, beside a red dot (Switcher mockup).
  ///
  /// In fr, this message translates to:
  /// **'{centre} · {count, plural, =1{1 demande en attente} other{{count} demandes en attente}}'**
  String mySectorsWaiting(String centre, int count);

  /// Screen-reader label of a sector not open where join requests wait: the dot, said.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, {count, plural, =1{1 demande en attente} other{{count} demandes en attente}}, ouvrir'**
  String mySectorsWaitingSemantics(String title, String centre, int count);

  /// Screen-reader label of a sector the member asked to join, not accepted yet.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, votre demande est en attente'**
  String mySectorsPendingSemantics(String title, String centre);

  /// Section header of Paramètres: the member's own settings (PLAN §5.9).
  ///
  /// In fr, this message translates to:
  /// **'Vous'**
  String get settingsYou;

  /// Muted line of Paramètres under « Mes secteurs »: the sector downloads itself for offline use, unseen (PLAN §5.9, §7).
  ///
  /// In fr, this message translates to:
  /// **'L\'application fonctionne sans réseau ; les modifications sont envoyées dès qu\'il revient.'**
  String get settingsOfflineLine;

  /// Section header of Paramètres: the app's settings.
  ///
  /// In fr, this message translates to:
  /// **'Application'**
  String get settingsApplication;

  /// Row of Paramètres that changes the member's first name.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get settingsName;

  /// Value of the « Mes secteurs » row of Paramètres: the open sector.
  ///
  /// In fr, this message translates to:
  /// **'{number} · {year}'**
  String settingsMySectorsValue(String number, String year);

  /// Row of Paramètres that picks the theme, and title of its sheet.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// Theme that follows the phone's setting.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get themeSystem;

  /// Light theme.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get themeLight;

  /// Dark theme.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get themeDark;

  /// Row of Paramètres that opens the privacy page, and its title.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get settingsPrivacy;

  /// Row of Paramètres between Confidentialité and Version: opens the phone's mail app on a new message to the developer (PLAN §5.9, #118).
  ///
  /// In fr, this message translates to:
  /// **'Écrire au développeur'**
  String get settingsContact;

  /// What screen readers say for the row that opens the mail app to write to the developer.
  ///
  /// In fr, this message translates to:
  /// **'Écrire au développeur, ouvre votre messagerie'**
  String get settingsContactSemantics;

  /// Subject of the new message to the developer, in the phone's mail app (PLAN §5.9, #118). Nothing else is prefilled.
  ///
  /// In fr, this message translates to:
  /// **'Tournée Calendriers {version} : idée'**
  String contactSubject(String version);

  /// Snackbar when no mail app opened from « Écrire au développeur »; its action copies the address.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la messagerie. Écrivez à {email}'**
  String contactFailed(String email);

  /// Action of the snackbar when no mail app opened: copies the developer's address to the clipboard.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get contactCopy;

  /// Row of Paramètres with the app's version; a tap opens « Nouveautés ».
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// Screen-reader label of the version row: a tap opens « Nouveautés ».
  ///
  /// In fr, this message translates to:
  /// **'Version {version}, voir les nouveautés'**
  String settingsVersionSemantics(String version);

  /// Row of Paramètres under the version: opens the licences of the packages and bundled fonts.
  ///
  /// In fr, this message translates to:
  /// **'Licences'**
  String get settingsLicences;

  /// Title of the page opened by the version row of Paramètres: what changed in each version (Changelog mockup).
  ///
  /// In fr, this message translates to:
  /// **'Nouveautés'**
  String get changelogTitle;

  /// The day a version came out, next to its number in « Nouveautés ».
  ///
  /// In fr, this message translates to:
  /// **'{date}'**
  String changelogDate(DateTime date);

  /// Screen-reader label of a version's heading in « Nouveautés ».
  ///
  /// In fr, this message translates to:
  /// **'{version} · {date}'**
  String changelogHeading(String version, DateTime date);

  /// « Nouveautés », version 0.1.0: what it brings, one short line for the members.
  ///
  /// In fr, this message translates to:
  /// **'Première version de test.'**
  String get release010First;

  /// Line of « Nouveautés » for 0.24.0.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour de la carte, sans changement visible.'**
  String get release0240Map;

  /// Line of « Nouveautés » for 0.25.0.
  ///
  /// In fr, this message translates to:
  /// **'« Écrire au développeur » dans Paramètres : envoyez une idée ou un souci par mail.'**
  String get release0250Contact;

  /// Line of « Nouveautés » for 0.25.0.
  ///
  /// In fr, this message translates to:
  /// **'Une maison faite changée en immeuble retire ses dons de la tournée ; « Annuler » les remet.'**
  String get release0250Building;

  /// « Nouveautés » of 0.30.0.
  ///
  /// In fr, this message translates to:
  /// **'Couverture : une rue ajoutée à un secteur a tout de suite son tracé sur la carte.'**
  String get release0300Line;

  /// « Nouveautés » of 0.30.0.
  ///
  /// In fr, this message translates to:
  /// **'« Partie de la rue », depuis la page du centre : les parties tenues par les autres secteurs sont hachurées.'**
  String get release0300Hatching;

  /// Line of Nouveautés for 0.29.0.
  ///
  /// In fr, this message translates to:
  /// **'Page du centre de secours : « Terminer » l\'année pour tous ses secteurs, puis « Démarrer » la suivante.'**
  String get release0290Centre;

  /// Line of Nouveautés for 0.29.0.
  ///
  /// In fr, this message translates to:
  /// **'Une fois l\'année terminée, plus de tournée ni de maison à marquer ; seuls les administrateurs modifient les rues.'**
  String get release0290Ended;

  /// Line of Nouveautés for 0.29.0.
  ///
  /// In fr, this message translates to:
  /// **'« Couverture » : les rues sans secteur, celles dans deux secteurs, et les rues « Hors CS ».'**
  String get release0290Coverage;

  /// Line of Nouveautés for 0.29.0.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter, déplacer ou retirer une rue d\'un secteur depuis la page du centre ou la modification de la rue.'**
  String get release0290Organise;

  /// Line of Nouveautés for 0.28.0.
  ///
  /// In fr, this message translates to:
  /// **'« Nouveau secteur » : le centre de secours se choisit dans une liste, et l\'année est celle du centre.'**
  String get release0280Centre;

  /// Line of Nouveautés for 0.28.0.
  ///
  /// In fr, this message translates to:
  /// **'Icône de l\'application retouchée.'**
  String get release0280Icon;

  /// Line of « Nouveautés » for 0.27.0.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle icône de l\'application, nouvel écran de démarrage et nouvelle icône des rappels.'**
  String get release0270Icon;

  /// Line of « Nouveautés » for 0.27.0.
  ///
  /// In fr, this message translates to:
  /// **'Les administrateurs sont nommés depuis l\'application, chacun avec ses droits par centre de secours.'**
  String get release0270Admins;

  /// Line of « Nouveautés » for 0.26.0.
  ///
  /// In fr, this message translates to:
  /// **'Les administrateurs agissent seulement dans les centres de secours et avec les droits qui leur sont donnés.'**
  String get release0260Permissions;

  /// Line of « Nouveautés » for 0.26.0.
  ///
  /// In fr, this message translates to:
  /// **'« Supprimer le secteur » demande de taper le numéro du secteur pour confirmer.'**
  String get release0260Delete;

  /// Line of « Nouveautés » for 0.25.1.
  ///
  /// In fr, this message translates to:
  /// **'Avec les boutons Retour, Accueil et Applis en bas de l\'écran, les fiches et leurs boutons ne passent plus dessous.'**
  String get release0251NavBar;

  /// Line of « Nouveautés » for 0.23.0.
  ///
  /// In fr, this message translates to:
  /// **'En corrigeant une tournée, la confirmation montre aussi les calendriers offerts quand leur nombre change.'**
  String get release0230FreeCalendars;

  /// Line of « Nouveautés » for 0.22.0.
  ///
  /// In fr, this message translates to:
  /// **'Pendant une tournée, une maison qui n\'est plus ✓ Fait retire aussi son don de la tournée ; « Annuler » le remet.'**
  String get release0220TakenOut;

  /// Line of « Nouveautés » for 0.21.0.
  ///
  /// In fr, this message translates to:
  /// **'Collecte : une tournée validée garde la liste de ses dons, et chaque membre peut la corriger, don par don ou par ses totaux.'**
  String get release0210Correct;

  /// Line of « Nouveautés » for 0.21.0.
  ///
  /// In fr, this message translates to:
  /// **'Une maison oubliée se marque ✓ depuis Collecte après la correction, même sans tournée en cours.'**
  String get release0210Forgotten;

  /// Line of « Nouveautés » for 0.20.0.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des rues : toucher une rue déjà dans le secteur affiche sa fiche, pour la modifier ou la supprimer.'**
  String get release0200Card;

  /// Line of « Nouveautés » for 0.19.0.
  ///
  /// In fr, this message translates to:
  /// **'Le tracé des rues vient maintenant de l\'IGN : chaque rue est dessinée sur sa vraie route, même quand la carte se trompe de nom.'**
  String get release0190Lines;

  /// Line of « Nouveautés » for 0.19.0.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des rues : toucher une route choisit la rue du côté du doigt, même quand deux rues portent presque le même nom.'**
  String get release0190Tap;

  /// Line of « Nouveautés » for 0.18.0.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la rue : un ✏ sur chaque numéro montre qu\'on peut le toucher pour le renommer ou le transformer en immeuble.'**
  String get release0180Pen;

  /// Line of « Nouveautés » for 0.17.0.
  ///
  /// In fr, this message translates to:
  /// **'« Quand repasser ? » : « Aujourd\'hui », « Demain » ou un calendrier pour choisir un autre jour, jusqu\'à deux mois.'**
  String get release0170Day;

  /// Line of « Nouveautés » for 0.16.1.
  ///
  /// In fr, this message translates to:
  /// **'Une tournée restée en cours dans un secteur quitté ou supprimé ne bloque plus : « Commencer une tournée » l\'efface et en démarre une nouvelle.'**
  String get release0161Stuck;

  /// Line of « Nouveautés » for 0.16.0.
  ///
  /// In fr, this message translates to:
  /// **'« À repasser » dans l\'accueil : toutes les maisons à repasser du secteur, jour par jour ; un appui ouvre la rue sur la maison.'**
  String get release0160ComeBacks;

  /// Line of « Nouveautés » for 0.16.0.
  ///
  /// In fr, this message translates to:
  /// **'Rappels : une notification 15 min avant l\'heure de vos « repasser », ou à 9 h le jour dit quand il n\'y a pas d\'heure. Réglable dans Paramètres.'**
  String get release0160Reminders;

  /// Line of « Nouveautés » for 0.16.0.
  ///
  /// In fr, this message translates to:
  /// **'Quelques textes reformulés.'**
  String get release0160Words;

  /// Line of « Nouveautés » for 0.15.0.
  ///
  /// In fr, this message translates to:
  /// **'Une tournée validée reste sur le téléphone jusqu\'à son envoi ; la Collecte montre celles pas encore envoyées.'**
  String get release0150Unsent;

  /// Line of « Nouveautés » for 0.15.0.
  ///
  /// In fr, this message translates to:
  /// **'Un prénom par secteur, unique dans le secteur, modifiable dans Paramètres.'**
  String get release0150Names;

  /// Line of « Nouveautés » for 0.15.0.
  ///
  /// In fr, this message translates to:
  /// **'Retirer un membre peut aussi changer le code du secteur.'**
  String get release0150Code;

  /// Line of « Nouveautés » for 0.15.0.
  ///
  /// In fr, this message translates to:
  /// **'Une rue illisible apparaît dans l\'accueil au lieu de disparaître.'**
  String get release0150Unreadable;

  /// Line of « Nouveautés » for 0.15.0.
  ///
  /// In fr, this message translates to:
  /// **'Les données d\'un secteur quitté sont effacées du téléphone, et l\'app n\'est plus sauvegardée par Android.'**
  String get release0150Phone;

  /// Line of « Nouveautés » for 0.14.0.
  ///
  /// In fr, this message translates to:
  /// **'« Partie de la rue » : un secteur peut ne couvrir qu\'une partie d\'une rue, un côté ou entre deux numéros.'**
  String get release0140Part;

  /// Line of « Nouveautés » for 0.14.0.
  ///
  /// In fr, this message translates to:
  /// **'La partie se choisit en ajoutant des rues, ou plus tard en modifiant la rue.'**
  String get release0140Choose;

  /// Line of « Nouveautés » for 0.14.0.
  ///
  /// In fr, this message translates to:
  /// **'Les numéros déjà couverts par un autre secteur sont signalés, sans bloquer.'**
  String get release0140Others;

  /// Line of « Nouveautés » for 0.14.0.
  ///
  /// In fr, this message translates to:
  /// **'La carte ne trace que la portion de rue couverte par le secteur.'**
  String get release0140Map;

  /// Line of « Nouveautés » for 0.13.0.
  ///
  /// In fr, this message translates to:
  /// **'Une rue mal orthographiée sur la carte se coche quand même.'**
  String get release0130Names;

  /// Line of « Nouveautés » for 0.13.0.
  ///
  /// In fr, this message translates to:
  /// **'La recherche de communes passe par un second service si le premier ne répond pas.'**
  String get release0130Communes;

  /// Line of « Nouveautés » for 0.13.0.
  ///
  /// In fr, this message translates to:
  /// **'Quand un service ne répond pas, l\'app le dit au lieu d\'annoncer « Pas de réseau ».'**
  String get release0130Messages;

  /// Line of « Nouveautés » for 0.13.0.
  ///
  /// In fr, this message translates to:
  /// **'La carte garde la zone tracée et la dernière rue cochée au-dessus du panneau ; la coche se pose sur la rue.'**
  String get release0130InView;

  /// Line of « Nouveautés » for 0.12.0.
  ///
  /// In fr, this message translates to:
  /// **'Le titre de l\'accueil ouvre le Secteur ; « Changer de secteur » s\'y trouve.'**
  String get release0120Title;

  /// Line of « Nouveautés » for 0.12.0.
  ///
  /// In fr, this message translates to:
  /// **'« Ajouter des rues » reste ouvert après l\'ajout pour continuer.'**
  String get release0120StayOpen;

  /// Line of « Nouveautés » for 0.12.0.
  ///
  /// In fr, this message translates to:
  /// **'Une zone se trace à tout zoom ; deux doigts déplacent la carte.'**
  String get release0120Zone;

  /// Line of « Nouveautés » for 0.12.0.
  ///
  /// In fr, this message translates to:
  /// **'Toucher une rue coche bien la rue sous le doigt.'**
  String get release0120Tap;

  /// Line of « Nouveautés » for 0.12.0.
  ///
  /// In fr, this message translates to:
  /// **'Une tournée commencée par erreur peut être abandonnée depuis le bilan.'**
  String get release0120Abandon;

  /// Line of « Nouveautés » for 0.11.0.
  ///
  /// In fr, this message translates to:
  /// **'Plus de rues attribuées : toute l\'équipe couvre tout le secteur.'**
  String get release0110Sector;

  /// Line of « Nouveautés » for 0.11.0.
  ///
  /// In fr, this message translates to:
  /// **'Le bouton 🗺 ouvre le Secteur, d\'où l\'on ajoute des rues.'**
  String get release0110SectorButton;

  /// Line of « Nouveautés » for 0.11.0.
  ///
  /// In fr, this message translates to:
  /// **'Les maisons se marquent seulement pendant une tournée.'**
  String get release0110MarkInRound;

  /// Line of « Nouveautés » for 0.11.0.
  ///
  /// In fr, this message translates to:
  /// **'Pendant une tournée, un bandeau en haut montre la durée, les dons et « Terminer ».'**
  String get release0110Band;

  /// Line of « Nouveautés » for 0.11.0.
  ///
  /// In fr, this message translates to:
  /// **'Sur la carte, cochez plusieurs rues et ajoutez-les d\'un coup.'**
  String get release0110SeveralStreets;

  /// Line of « Nouveautés » for 0.11.0.
  ///
  /// In fr, this message translates to:
  /// **'Tracez une zone sur la carte pour ajouter toutes ses rues.'**
  String get release0110Zone;

  /// Line of « Nouveautés » for 0.10.1.
  ///
  /// In fr, this message translates to:
  /// **'Sans secteur ouvert, l\'accueil propose de rejoindre un secteur (ou d\'en créer un, pour un administrateur) : les rues n\'existent plus que dans un secteur.'**
  String get release0101NoSector;

  /// Line of « Nouveautés » for 0.10.0: the team's area is now « secteur » on every screen (#115); « tournée » now names one outing (PLAN §2).
  ///
  /// In fr, this message translates to:
  /// **'La zone de l\'équipe s\'appelle maintenant un « secteur » ; une « tournée » est une sortie dans ce secteur.'**
  String get release0100Sector;

  /// Line of « Nouveautés » for 0.10.0: the status picker replaces the tap cycle and the hold (#107).
  ///
  /// In fr, this message translates to:
  /// **'Rue : touchez une maison ou une porte, puis choisissez son statut. Plus de cycle ni d\'appui long.'**
  String get release0100Picker;

  /// Line of « Nouveautés » for 0.10.0: the fifth status « ⊘ Refusé », counted with the done houses (#113).
  ///
  /// In fr, this message translates to:
  /// **'Nouveau statut « Refusé » pour une maison ou une porte qui ne veut pas de calendrier : elle compte comme faite.'**
  String get release0100Refused;

  /// Line of « Nouveautés » for 0.10.0: the privacy text covers the tournées and calendars (#112).
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité : le texte dit aussi ce qui est gardé des tournées, des dons et des calendriers.'**
  String get release0100Privacy;

  /// Line of « Nouveautés » for 0.10.0: calendars per house, the « − » and the badge (#114).
  ///
  /// In fr, this message translates to:
  /// **'Une maison faite garde son nombre de calendriers : « + Ajouter un don » en ajoute un, « − » en retire un, et la tuile affiche le nombre à partir de 2.'**
  String get release0100Calendars;

  /// Line of « Nouveautés » for 0.10.0: the tournées on screen (#109).
  ///
  /// In fr, this message translates to:
  /// **'Tournées : « Commencer une tournée » sur l\'accueil, le montant de chaque don après « Fait », la liste des dons et le bilan à valider en fin de tournée.'**
  String get release0100Rounds;

  /// Line of « Nouveautés » for 0.10.0: the collecte of the secteur in Équipe (#111).
  ///
  /// In fr, this message translates to:
  /// **'Équipe : « Collecte 2026 » montre l\'argent récolté par le secteur, tournée par tournée, jamais par membre.'**
  String get release0100Collecte;

  /// Line of « Nouveautés » for 0.9.0.
  ///
  /// In fr, this message translates to:
  /// **'Équipe : chaque membre montre le nombre de rues qu\'il couvre ; touchez ce nombre pour voir leurs noms.'**
  String get release090Streets;

  /// Line of « Nouveautés » for 0.9.0.
  ///
  /// In fr, this message translates to:
  /// **'Équipe : « Quitter le secteur » et « Supprimer le secteur » restent en bas de l\'écran.'**
  String get release090Buttons;

  /// Line of « Nouveautés » for 0.9.0.
  ///
  /// In fr, this message translates to:
  /// **'Une longue rue ajoutée juste avant de fermer l\'application est complétée au démarrage suivant, même sans réseau.'**
  String get release090CaughtUp;

  /// Line of « Nouveautés » for 0.8.0.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle icône, et un écran de démarrage aux couleurs de l\'application.'**
  String get release080Icon;

  /// Line of « Nouveautés » for 0.8.0.
  ///
  /// In fr, this message translates to:
  /// **'Le thème sombre est revu, et les écrans restent lisibles avec une grande taille de texte.'**
  String get release080Dark;

  /// Line of « Nouveautés » for 0.8.0.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité : un nouveau texte, et un lien vers la politique complète en ligne.'**
  String get release080Privacy;

  /// « Nouveautés », version 0.7.0: the sector is kept for offline use by itself.
  ///
  /// In fr, this message translates to:
  /// **'Le secteur ouvert reste disponible sans réseau : la carte et les rues sont gardées sur le téléphone, toutes seules.'**
  String get release070Offline;

  /// « Nouveautés », version 0.7.0: sectors that cannot open offline are greyed.
  ///
  /// In fr, this message translates to:
  /// **'Sans réseau, un secteur jamais ouvert sur ce téléphone apparaît en gris dans « Mes secteurs ».'**
  String get release070Greyed;

  /// « Nouveautés », version 0.7.0: the line in Paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres rappelle que l\'application fonctionne sans réseau.'**
  String get release070Settings;

  /// « Nouveautés », version 0.6.0: « libre » lines stand out.
  ///
  /// In fr, this message translates to:
  /// **'Les rues libres se voient mieux sur la carte : tirets gris foncé sur un liseré blanc.'**
  String get release060FreeLines;

  /// « Nouveautés », version 0.6.0: a ✕ on the street card.
  ///
  /// In fr, this message translates to:
  /// **'La fiche d\'une rue sur la carte se ferme avec ✕.'**
  String get release060CloseCard;

  /// « Nouveautés », version 0.6.0: streets of ex-members are free.
  ///
  /// In fr, this message translates to:
  /// **'Les rues d\'un membre qui a quitté l\'équipe redeviennent libres.'**
  String get release060LeftTeam;

  /// « Nouveautés », version 0.5.1: street lines from the map tiles.
  ///
  /// In fr, this message translates to:
  /// **'Les rues du secteur apparaissent enfin sur la carte : leur tracé vient du fond de carte, et les rues déjà ajoutées reçoivent le leur.'**
  String get release051Lines;

  /// « Nouveautés », version 0.5.1: adding a street no longer waits.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une rue depuis la carte est immédiat, et la route touchée s\'allume tout de suite.'**
  String get release051AddAtOnce;

  /// « Nouveautés », version 0.5.1: take a street from the list.
  ///
  /// In fr, this message translates to:
  /// **'Une rue des « Autres rues du secteur » s\'ouvre sur la carte pour se l\'attribuer.'**
  String get release051TakeFromList;

  /// « Nouveautés », version 0.5.0: the sector's map on Accueil.
  ///
  /// In fr, this message translates to:
  /// **'Accueil montre la carte du secteur : ses rues, ses maisons, une légende et le panneau « Mes rues ».'**
  String get release050Map;

  /// « Nouveautés », version 0.5.0: communes and adding streets.
  ///
  /// In fr, this message translates to:
  /// **'Un secteur a ses communes ; « Ajouter des rues » s\'ouvre dessus, en carte ou en liste : touchez une route, cherchez-la ou saisissez-la.'**
  String get release050AddStreets;

  /// « Nouveautés », version 0.5.0: who covers a street.
  ///
  /// In fr, this message translates to:
  /// **'Chaque rue dit qui la couvre ; on la prend ou la libère.'**
  String get release050Assignees;

  /// « Nouveautés », version 0.5.0: tries with nobody home and when to come back.
  ///
  /// In fr, this message translates to:
  /// **'« Repassé, toujours personne » compte les passages sans réponse, et on choisit le jour et l\'heure où repasser.'**
  String get release050Tries;

  /// « Nouveautés », version 0.4.0: who made the last change.
  ///
  /// In fr, this message translates to:
  /// **'Les fiches des maisons et des portes disent qui les a modifiées en dernier : « Modifié par Léa · 14:02 ».'**
  String get release040LastChangeBy;

  /// « Nouveautés », version 0.4.0: a revoked admin is told.
  ///
  /// In fr, this message translates to:
  /// **'Un administrateur dont les droits ont été retirés en est averti : « Vous n\'êtes plus administrateur. »'**
  String get release040AdminRevoked;

  /// « Nouveautés », version 0.3.0: the whole device identifier.
  ///
  /// In fr, this message translates to:
  /// **'L\'identifiant de l\'appareil s\'affiche en entier dans Paramètres et sur l\'écran de bienvenue.'**
  String get release030DeviceId;

  /// « Nouveautés », version 0.2.0: only admins create a sector.
  ///
  /// In fr, this message translates to:
  /// **'Seuls les administrateurs créent un secteur ; les autres le rejoignent avec un code.'**
  String get release020Admins;

  /// « Nouveautés », version 0.2.0: admins see and manage every sector.
  ///
  /// In fr, this message translates to:
  /// **'Les administrateurs voient tous les secteurs, les gèrent et peuvent les rejoindre directement.'**
  String get release020AllSectors;

  /// « Nouveautés », version 0.2.0: Équipe actions for admins, anyone may leave.
  ///
  /// In fr, this message translates to:
  /// **'Équipe : « Nouveau code », « Retirer » et « Supprimer » sont réservés aux administrateurs ; chacun peut quitter le secteur.'**
  String get release020Team;

  /// « Nouveautés », version 0.2.0: the device identifier in Paramètres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres affiche l\'identifiant de l\'appareil, à donner pour devenir administrateur.'**
  String get release020DeviceId;

  /// Attribution of the map and address data at the bottom of Paramètres (PLAN §8.3).
  ///
  /// In fr, this message translates to:
  /// **'Carte © contributeurs OpenStreetMap, OpenFreeMap. Tracé des rues : IGN (BD TOPO). Adresses : Base Adresse Nationale.'**
  String get settingsCredits;

  /// Screen-reader label of a row of Paramètres with a value, e.g. « Thème, Système ».
  ///
  /// In fr, this message translates to:
  /// **'{label}, {value}'**
  String settingsRowSemantics(String label, String value);

  /// Label of the first-name field (Paramètres → Prénom).
  ///
  /// In fr, this message translates to:
  /// **'Votre prénom'**
  String get nameFieldLabel;

  /// Button that keeps the first name typed.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get nameSave;

  /// Refusal under the first-name field when it holds nothing but spaces.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez votre prénom.'**
  String get nameBlank;

  /// Shown when an edit would make the first name too long.
  ///
  /// In fr, this message translates to:
  /// **'Prénom limité à {max} caractères.'**
  String nameTooLong(int max);

  /// Privacy page: section about the account.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get privacyAccountTitle;

  /// Privacy page: the account (PLAN §8.3): its section of PRIVACY.md, word for word.
  ///
  /// In fr, this message translates to:
  /// **'L\'appli ne demande ni adresse e-mail ni numéro de téléphone. Au premier lancement, elle crée un compte anonyme. Vos coéquipiers voient seulement le prénom que vous avez tapé. Un administrateur est enregistré avec le nom que lui donne le super administrateur et les centres de secours où il agit, lisibles par tout compte de l\'appli : ses coéquipiers voient « admin » à côté de son prénom. Quand un administrateur termine l\'année d\'une campagne, l\'identifiant de son compte et la date sont enregistrés avec cette année, lisibles par les membres du secteur et les administrateurs de son centre de secours ; rouvrir l\'année les efface. Quand un administrateur met une rue « hors CS », l\'identifiant de son compte et la date sont enregistrés avec la rue, lisibles par les administrateurs de son centre de secours qui gèrent ses rues ; rétablir la rue les efface. Si vous écrivez au développeur depuis Paramètres, votre messagerie lui envoie votre adresse e-mail ; elle sert seulement à vous répondre.'**
  String get privacyAccountBody;

  /// Privacy page: section about the data stored.
  ///
  /// In fr, this message translates to:
  /// **'Données enregistrées'**
  String get privacyDataTitle;

  /// Privacy page: what is stored (PLAN §8.3): its section of PRIVACY.md, word for word.
  ///
  /// In fr, this message translates to:
  /// **'Pour chaque rue du secteur : les numéros, leur place sur la carte, ce qui s\'est passé à chaque porte (fait, refusé, personne, à repasser), le jour et l\'heure où repasser, combien de calendriers la maison a pris, et le prénom de qui l\'a noté. Quand un administrateur déplace une rue vers un autre secteur de son centre de secours, ce qui a été noté à chaque porte la suit, avec qui l\'a noté : les membres du nouveau secteur le voient comme « un membre ». Pour chaque tournée validée : son début et sa fin, le nombre de maisons visitées, le nombre et le total des dons par moyen de paiement, et les calendriers offerts, sans le prénom de qui l\'a faite. Un don n\'est jamais lié à une maison en dehors du téléphone : avec chaque tournée validée est gardée la liste de ses dons, le moyen de paiement et le montant de chacun, sans maison, sans heure et sans membre, visible du secteur qui peut la corriger. Pendant une tournée, seul votre téléphone sait de quelle maison vient chaque don, pour le retirer de la tournée si la maison n\'est finalement pas faite ; il l\'oublie dès que la tournée est validée et ne l\'envoie jamais. Quels numéros de chaque rue un secteur couvre, avec le numéro du secteur et son centre de secours, est visible des membres de tous les secteurs : cela évite que deux secteurs passent aux mêmes portes. Rien d\'autre : pas de nom d\'habitant, pas de note.'**
  String get privacyDataBody;

  /// Privacy page: section about the phone's position.
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get privacyLocationTitle;

  /// Privacy page: the phone's position (PLAN §8.3): its section of PRIVACY.md, word for word.
  ///
  /// In fr, this message translates to:
  /// **'La position du téléphone sert seulement à vous placer sur la carte, quand vous touchez le bouton. Rien n\'est sauvegardé en dehors de votre téléphone.'**
  String get privacyLocationBody;

  /// Privacy page: section about where the data is kept.
  ///
  /// In fr, this message translates to:
  /// **'Hébergement'**
  String get privacyHostingTitle;

  /// Privacy page: where the data is kept (PLAN §8.3): its section of PRIVACY.md, word for word.
  ///
  /// In fr, this message translates to:
  /// **'Les secteurs sont stockés chez Google Firebase, dans l\'Union européenne. Les cartes viennent d\'OpenFreeMap et de l\'IGN, les adresses de la Base Adresse Nationale : comme tout site web, ces services voient l\'adresse IP du téléphone quand ils lui envoient des données.'**
  String get privacyHostingBody;

  /// Privacy page: section about deleting the data.
  ///
  /// In fr, this message translates to:
  /// **'Suppression'**
  String get privacyDeletionTitle;

  /// Privacy page: how data is deleted (PLAN §8.3): its section of PRIVACY.md, word for word.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le secteur efface tout ce qu\'il contient. Quand une nouvelle campagne commence, chaque secteur ne garde de ses années passées, en lecture seule, que la dernière où une tournée a été validée (ses rues et ses tournées), et toutes les autres sont effacées ; celle-ci l\'est à son tour au début d\'une campagne suivante, dès qu\'une année plus récente a eu une tournée validée. Quitter un secteur, en être retiré ou le supprimer efface ses rues du téléphone à un prochain démarrage de l\'appli avec du réseau. Désinstaller l\'appli efface ce qui est sur le téléphone, y compris les dons d\'une tournée pas encore validée, et rien n\'en est copié dans la sauvegarde Android ; ce qui est partagé avec l\'équipe reste jusqu\'à la suppression du secteur.'**
  String get privacyDeletionBody;

  /// Last row of the privacy page, under a divider: opens PRIVACY.md of the repository in the browser (PLAN §5.9, #36).
  ///
  /// In fr, this message translates to:
  /// **'Politique complète en ligne'**
  String get privacyOnline;

  /// What screen readers say for the row that opens the online privacy policy.
  ///
  /// In fr, this message translates to:
  /// **'Politique complète en ligne, s\'ouvre dans le navigateur'**
  String get privacyOnlineSemantics;

  /// Snackbar when the browser could not be opened for the online privacy policy.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir le navigateur. La politique est à l\'adresse {url}'**
  String privacyOnlineFailed(String url);

  /// Title of Équipe (Team mockup).
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number}'**
  String teamTitle(String number);

  /// Line under the title of Équipe.
  ///
  /// In fr, this message translates to:
  /// **'{centre} · campagne {campaign}'**
  String teamSubtitle(String centre, String campaign);

  /// Label above the join code in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get teamCodeLabel;

  /// Screen-reader name of the QR code of Équipe.
  ///
  /// In fr, this message translates to:
  /// **'QR code du secteur, code {code}'**
  String teamQrSemantics(String code);

  /// Button of Équipe that opens the phone's share sheet with the join code.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get teamShare;

  /// Text shared by « Partager » in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} · {centre}\nRejoignez-le dans l\'app Tournée Calendriers avec le code {code}.'**
  String teamShareText(String number, String centre, String code);

  /// Screen-reader name and tooltip of the copy button right of the join code (Équipe, « Nouveau secteur »).
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get teamCopyCode;

  /// Short message once the join code is on the clipboard.
  ///
  /// In fr, this message translates to:
  /// **'Code copié'**
  String get teamCodeCopied;

  /// Admin-only button of Équipe: replaces the join code (PLAN §5.8, §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code'**
  String get teamNewCode;

  /// Header of the join requests in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'En attente ({count})'**
  String teamWaitingHeader(int count);

  /// Line under a request's name in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'a demandé à rejoindre · {when}'**
  String teamRequestAsked(String when);

  /// Button of a join request in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get teamAccept;

  /// Screen-reader name of « Accepter » on the request of {name}.
  ///
  /// In fr, this message translates to:
  /// **'Accepter {name}'**
  String teamAcceptSemantics(String name);

  /// Button of a join request in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get teamRefuse;

  /// Screen-reader name of « Refuser » on the request of {name}.
  ///
  /// In fr, this message translates to:
  /// **'Refuser {name}'**
  String teamRefuseSemantics(String name);

  /// Header of the members in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Membres ({count})'**
  String teamMembersHeader(int count);

  /// The member using the phone in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'{name} (vous)'**
  String teamMemberYou(String name);

  /// An administrator of the app in Équipe (PLAN §5.12; {name} may already read « Manu (vous) »).
  ///
  /// In fr, this message translates to:
  /// **'{name} · admin'**
  String teamMemberAdmin(String name);

  /// Screen-reader name of the ⋮ of a member (admins only).
  ///
  /// In fr, this message translates to:
  /// **'Options pour {name}'**
  String teamMemberOptions(String name);

  /// Item of a member's ⋮ menu, and the confirm button.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get teamRemove;

  /// Title of the confirmation before removing a member.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} ?'**
  String teamRemoveTitle(String name);

  /// Body of the confirmation before removing a member (PLAN §5.8).
  ///
  /// In fr, this message translates to:
  /// **'{name} n\'aura plus accès au secteur. Ses marques restent dans les rues.'**
  String teamRemoveBody(String name);

  /// First row of Secteur, which opens « Mes secteurs » (PLAN §5.8, #135).
  ///
  /// In fr, this message translates to:
  /// **'Changer de secteur'**
  String get teamChangeSector;

  /// Row of « Rues » in Secteur that opens the Corbeille (PLAN §5.11, §5.14).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Corbeille · vide} =1{Corbeille · 1 élément} other{Corbeille · {count} éléments}}'**
  String teamCorbeille(int count);

  /// Section header of Secteur over « Ajouter des rues » and the Corbeille, with the secteur's street count (PLAN §5.14).
  ///
  /// In fr, this message translates to:
  /// **'Rues ({count})'**
  String teamStreetsHeader(int count);

  /// The same header while the streets are being read from the phone.
  ///
  /// In fr, this message translates to:
  /// **'Rues'**
  String get teamStreetsHeaderCounting;

  /// Second line of « Ajouter des rues » in Secteur (PLAN §5.14).
  ///
  /// In fr, this message translates to:
  /// **'Sur la carte ou depuis la liste des communes'**
  String get teamAddStreetsHint;

  /// Button of Équipe for every member, admins and the creator included (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Quitter le secteur'**
  String get teamLeave;

  /// Title of the confirmation before leaving.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le secteur {number} ?'**
  String teamLeaveTitle(String number);

  /// Body of the confirmation before leaving.
  ///
  /// In fr, this message translates to:
  /// **'Pour revenir, il faudra le code et l\'accord d\'un membre.'**
  String get teamLeaveBody;

  /// Confirm button of the confirmation before leaving.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get teamLeaveConfirm;

  /// Button of Équipe for an admin with « Secteurs » in the secteur's CS (PLAN §5.12, §5.23).
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le secteur'**
  String get teamDelete;

  /// Title of the confirmation before deleting the sector.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le secteur {number} ?'**
  String teamDeleteTitle(String number);

  /// Body of the confirmation before deleting the sector (PLAN §8.3, TeamDelete mockup).
  ///
  /// In fr, this message translates to:
  /// **'Ses rues, ses tournées et son équipe seront effacées pour tout le monde. Impossible de revenir en arrière.'**
  String get teamDeleteBody;

  /// Label of the field of « Supprimer le secteur 49 ? »: « Supprimer » stays off until the secteur's number is typed (PLAN §5.23, TeamDelete mockup).
  ///
  /// In fr, this message translates to:
  /// **'Tapez {number} pour confirmer'**
  String teamDeleteTypeNumber(String number);

  /// Confirm button of the confirmation before deleting the sector.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get teamDeleteConfirm;

  /// Équipe when no sector is open.
  ///
  /// In fr, this message translates to:
  /// **'Aucun secteur ouvert.'**
  String get teamNoSector;

  /// Équipe when the sector cannot be read (removed, deleted, never read offline).
  ///
  /// In fr, this message translates to:
  /// **'L\'équipe ne peut pas être affichée : le secteur n\'est pas sur ce téléphone, ou vous n\'en faites plus partie.'**
  String get teamUnavailable;

  /// Snackbar of Équipe when a command was refused because a teammate acted first.
  ///
  /// In fr, this message translates to:
  /// **'L\'équipe a changé entre-temps.'**
  String get teamChanged;

  /// Snackbar of Équipe when a new code, joining as an admin or deleting the sector needs the network.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessayez une fois connecté.'**
  String get teamOffline;

  /// Less than a minute ago.
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get recentJustNow;

  /// Minutes ago, 1 to 59.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} min'**
  String recentMinutes(int count);

  /// Hours ago, the same day.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} h'**
  String recentHours(int count);

  /// The day before today.
  ///
  /// In fr, this message translates to:
  /// **'hier'**
  String get recentYesterday;

  /// A day before yesterday: « 3 oct. ».
  ///
  /// In fr, this message translates to:
  /// **'{day}'**
  String recentDay(DateTime day);

  /// Text under the title of the Corbeille (Trash mockup).
  ///
  /// In fr, this message translates to:
  /// **'Les rues et numéros supprimés sont gardés 30 jours avec leurs statuts, puis supprimés définitivement.'**
  String get corbeilleIntro;

  /// The Corbeille with nothing in it.
  ///
  /// In fr, this message translates to:
  /// **'La corbeille est vide.'**
  String get corbeilleEmpty;

  /// A removed number in the Corbeille: « 14ter Rue des Lilas ».
  ///
  /// In fr, this message translates to:
  /// **'{number} {street}'**
  String corbeilleNumberTitle(String number, String street);

  /// The numbers of a deleted street in the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun numéro} =1{1 numéro} other{{count} numéros}}'**
  String corbeilleStreetNumbers(int count);

  /// Who deleted a street (la rue), in the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'supprimée par {name}'**
  String corbeilleStreetDeletedBy(String name);

  /// Who removed a number (le numéro), in the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'supprimé par {name}'**
  String corbeilleNumberDeletedBy(String name);

  /// Stands for a member no longer in the team, in « supprimée par … ».
  ///
  /// In fr, this message translates to:
  /// **'un membre'**
  String get corbeilleSomeone;

  /// Button of an item of the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer'**
  String get corbeilleRestore;

  /// Screen-reader name of « Restaurer » on {item}.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer {item}'**
  String corbeilleRestoreSemantics(String item);

  /// Line under the app's name on « Bienvenue » (PLAN §5.1, Welcome mockup).
  ///
  /// In fr, this message translates to:
  /// **'Notez chaque porte de votre secteur et suivez l\'avancement de l\'équipe en direct.'**
  String get welcomeIntro;

  /// Hint under « Votre prénom » on « Bienvenue ».
  ///
  /// In fr, this message translates to:
  /// **'Visible par votre équipe.'**
  String get welcomeNameHelp;

  /// Button of « Bienvenue » and « Mes secteurs » that opens « Nouveau secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Créer un secteur'**
  String get createSectorAction;

  /// Button of « Bienvenue » and « Mes secteurs » that opens « Rejoindre un secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre un secteur'**
  String get joinSectorAction;

  /// Screen-reader label of the app's name as the title of the start screen with no sector open: a button that opens « Mes secteurs ».
  ///
  /// In fr, this message translates to:
  /// **'{title}. Mes secteurs'**
  String appTitleSemantics(String title);

  /// Line of « Nouveau secteur » and « Rejoindre » while the phone gets its account.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au serveur…'**
  String get accountSigningIn;

  /// Line of « Nouveau secteur » and « Rejoindre » when the phone could not get its account, with « Réessayer ».
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne : créer ou rejoindre un secteur demande le réseau.'**
  String get accountOffline;

  /// Label of the centre de secours field of « Nouveau secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Centre de secours'**
  String get createCentreLabel;

  /// The centre de secours field of « Nouveau secteur » while none is picked; a tap opens the sheet of centres.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un centre de secours'**
  String get createCentreChoose;

  /// Last row of the sheet (after a +) and title of the window where its name is typed.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau centre de secours'**
  String get createCentreNew;

  /// Label of the name field of « Nouveau centre de secours ».
  ///
  /// In fr, this message translates to:
  /// **'Nom du centre'**
  String get createCentreNewName;

  /// Under the name of « Nouveau centre de secours » when the app already knows that station.
  ///
  /// In fr, this message translates to:
  /// **'{name} existe déjà.'**
  String createCentreKnown(String name);

  /// Button of « Nouveau centre de secours »: picks the centre typed.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get createCentreNewAdd;

  /// Under the centre de secours field when the name is too long.
  ///
  /// In fr, this message translates to:
  /// **'Nom limité à {max} caractères.'**
  String createCentreTooLong(int max);

  /// « Année » of « Nouveau secteur » once the centre picked has secteurs: the year they work on, not to be changed.
  ///
  /// In fr, this message translates to:
  /// **'{year} (celle du CS)'**
  String createYearOfCentre(String year);

  /// Label of the number field of « Nouveau secteur ».
  ///
  /// In fr, this message translates to:
  /// **'N° de secteur'**
  String get createNumberLabel;

  /// Under the number field when what is typed is not a sector number.
  ///
  /// In fr, this message translates to:
  /// **'Un numéro de 1 à {max}.'**
  String createNumberInvalid(int max);

  /// Label of the year field of « Nouveau secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get createYearLabel;

  /// Under the year field when what is typed is not a campaign year.
  ///
  /// In fr, this message translates to:
  /// **'Une année de {first} à {last}.'**
  String createYearInvalid(int first, int last);

  /// Main button of « Nouveau secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get createAction;

  /// Warning of « Nouveau secteur » when the number is taken in that centre (CreateTaken mockup).
  ///
  /// In fr, this message translates to:
  /// **'Le secteur {number} du {centre} existe déjà.'**
  String createTakenTitle(String number, String centre);

  /// Under the warning of a sector that exists already.
  ///
  /// In fr, this message translates to:
  /// **'Demandez le code ou le QR code à la personne qui l\'a créée.'**
  String get createTakenBody;

  /// Button under the warning: opens « Rejoindre un secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre avec un code'**
  String get createJoinWithCode;

  /// Under « Créer » or « Demander à rejoindre » when the server could not be reached.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessayez une fois connecté.'**
  String get onboardingOffline;

  /// Above the QR code of a sector just created.
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} · {centre} est prêt. Montrez ce code à l\'équipe.'**
  String createReady(String number, String centre);

  /// Bottom button of « Nouveau secteur » once created: opens the start screen on the new sector.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get createContinue;

  /// Button of « Rejoindre » that opens the camera, and the title of the camera screen.
  ///
  /// In fr, this message translates to:
  /// **'Scanner le QR code'**
  String get joinScan;

  /// Between « Scanner le QR code » and the code boxes.
  ///
  /// In fr, this message translates to:
  /// **'ou saisir le code'**
  String get joinOrType;

  /// Screen-reader name of the second box of the code.
  ///
  /// In fr, this message translates to:
  /// **'Code, suite'**
  String get joinCodeSecondSemantics;

  /// Under the code boxes when a character no code has is typed.
  ///
  /// In fr, this message translates to:
  /// **'Un code n\'a que des lettres et des chiffres, sans 0, O, 1, I ni L.'**
  String get joinInvalidCharacter;

  /// Under the code boxes when the QR code scanned is not a sector's.
  ///
  /// In fr, this message translates to:
  /// **'Ce QR code n\'est pas celui d\'un secteur.'**
  String get joinScanRefused;

  /// When no sector has the code typed or scanned.
  ///
  /// In fr, this message translates to:
  /// **'Aucun secteur n\'a ce code. Vérifiez-le auprès de la personne qui vous l\'a donné.'**
  String get joinUnknownCode;

  /// When the sector of the code cannot be read for lack of network, with « Réessayer ».
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau : le secteur ne peut pas être affiché.'**
  String get joinLookupOffline;

  /// The sector a join code shows, and the subtitle of « Demande envoyée ».
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} · {centre}'**
  String joinPreviewTitle(String number, String centre);

  /// Under the sector a join code shows.
  ///
  /// In fr, this message translates to:
  /// **'Campagne {year}'**
  String joinPreviewCampaign(String year);

  /// Main button of « Rejoindre un secteur »: sends the request.
  ///
  /// In fr, this message translates to:
  /// **'Demander à rejoindre'**
  String get joinRequest;

  /// When the sector of the code is already one of the member's.
  ///
  /// In fr, this message translates to:
  /// **'Ce secteur est déjà dans « Mes secteurs ».'**
  String get joinAlreadyJoined;

  /// Over the camera of « Scanner le QR code ».
  ///
  /// In fr, this message translates to:
  /// **'Visez le QR code du secteur.'**
  String get scannerHint;

  /// On the camera screen when the camera is refused or missing.
  ///
  /// In fr, this message translates to:
  /// **'L\'appareil photo n\'est pas disponible. Saisissez le code à la main.'**
  String get scannerUnavailable;

  /// Text of « Demande envoyée » (PLAN §5.2, JoinPending mockup).
  ///
  /// In fr, this message translates to:
  /// **'Un membre du secteur doit vous accepter. Demandez-le à la personne qui vous a donné le code.'**
  String get joinPendingBody;

  /// Note of « Demande envoyée ».
  ///
  /// In fr, this message translates to:
  /// **'Cet écran s\'ouvrira tout seul sur le secteur dès que vous serez accepté.'**
  String get joinPendingOpensItself;

  /// Screen-reader label of the clock of « Demande envoyée ».
  ///
  /// In fr, this message translates to:
  /// **'Demande en attente'**
  String get joinPendingSemantics;

  /// Button of « Demande envoyée »: withdraws the request.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la demande'**
  String get joinPendingCancel;

  /// Message once the member's request was refused.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée'**
  String get joinRefused;

  /// Message over the next screen once the server said an admin removed the member from a sector, which the phone then forgot (PLAN §5.3).
  ///
  /// In fr, this message translates to:
  /// **'Vous avez été retiré du secteur {number}.'**
  String sectorRemoved(String number);

  /// Message over the next screen once the server said a sector of the member was deleted, which the phone then forgot (PLAN §5.3).
  ///
  /// In fr, this message translates to:
  /// **'Le secteur {number} a été supprimé.'**
  String sectorDeleted(String number);

  /// Message over the next screen once the server said the phone is no longer an admin, so a sector it only visited was forgotten (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes plus administrateur : le secteur {number} est retiré de Mes secteurs.'**
  String sectorAdminRevoked(String number);

  /// Last row of Paramètres › Application: the phone's uid (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Identifiant de l\'appareil'**
  String get deviceIdLabel;

  /// Paramètres, under the phone's uid when it holds a permission as an admin, in a CS or to create one (PLAN §5.12, §5.23). Shown on that phone only.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get deviceIdIsAdmin;

  /// Paramètres, under the phone's uid when it holds the global « admins » permission (PLAN §5.23, SettingsSuper mockup). Shown on that phone only: nothing else in the app reveals the role.
  ///
  /// In fr, this message translates to:
  /// **'Super administrateur'**
  String get deviceIdIsSuperAdmin;

  /// Screen-reader name and tooltip of the copy button of the phone's uid.
  ///
  /// In fr, this message translates to:
  /// **'Copier l\'identifiant de l\'appareil'**
  String get deviceIdCopy;

  /// Snackbar once the phone's uid is on the clipboard.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant copié'**
  String get deviceIdCopied;

  /// Paramètres row of the phone's uid when the phone has no account and is offline.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte : connectez-vous au réseau.'**
  String get deviceIdNoAccount;

  /// Admin-only link of « Mes secteurs » to every sector of the app, and that screen's title (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Tous les secteurs'**
  String get mySectorsAll;

  /// Second line of a sector an admin opened without being in its team (Switcher mockup).
  ///
  /// In fr, this message translates to:
  /// **'{centre} · administrateur'**
  String mySectorsVisited(String centre);

  /// Screen-reader label of a visited sector not open in « Mes secteurs ».
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, administrateur, ouvrir'**
  String mySectorsVisitedSemantics(String title, String centre);

  /// Screen-reader label of the open sector in « Mes secteurs » when the admin only visits it.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, administrateur, secteur ouvert'**
  String mySectorsVisitedOpenSemantics(String title, String centre);

  /// Second line of a sector greyed in « Mes secteurs » while offline: it was never downloaded on this phone, so it cannot open (Switcher mockup, PLAN §5.3).
  ///
  /// In fr, this message translates to:
  /// **'{centre} · Disponible avec réseau'**
  String mySectorsUnavailable(String centre);

  /// Screen-reader label of a sector greyed in « Mes secteurs » while offline (announced as disabled too).
  ///
  /// In fr, this message translates to:
  /// **'{title}, {centre}, disponible avec réseau'**
  String mySectorsUnavailableSemantics(String title, String centre);

  /// Under the title of « Tous les secteurs » (AllSectors mockup).
  ///
  /// In fr, this message translates to:
  /// **'Administrateur · {count, plural, =0{aucun secteur} =1{1 secteur} other{{count} secteurs}}'**
  String allSectorsSubtitle(int count);

  /// Second line of a sector of « Tous les secteurs »: its active members (« Aucun membre » in red).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun membre} =1{1 membre} other{{count} membres}}'**
  String allSectorsMembers(int count);

  /// Second line of a sector the admin is an active member of.
  ///
  /// In fr, this message translates to:
  /// **'{members} · vous en êtes membre'**
  String allSectorsMine(String members);

  /// Second line of a sector where join requests wait, beside a red dot.
  ///
  /// In fr, this message translates to:
  /// **'{details} · {count, plural, =1{1 demande en attente} other{{count} demandes en attente}}'**
  String allSectorsWaiting(String details, int count);

  /// Screen-reader label of a sector of « Tous les secteurs »: the dot is said in the details.
  ///
  /// In fr, this message translates to:
  /// **'{title}, {details}, ouvrir'**
  String allSectorsRowSemantics(String title, String details);

  /// « Tous les secteurs » when the server cannot be reached; « Réessayer » under it.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau : la liste ne peut pas être affichée.'**
  String get allSectorsOffline;

  /// Under « Créer », in « Toutes les sectors », or in a snackbar of Équipe and of the admin banner, when the server refused an admin's command because the phone's admins/{uid} was removed (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes plus administrateur.'**
  String get notAdminAnyMore;

  /// Under the list of « Tous les secteurs » (AllSectors mockup).
  ///
  /// In fr, this message translates to:
  /// **'« Gérer le CS » : la campagne de tous ses secteurs. Ouvrez un secteur pour son code, son équipe, ses rues.'**
  String get allSectorsHint;

  /// « Tous les secteurs » when the app has none.
  ///
  /// In fr, this message translates to:
  /// **'Aucun secteur pour l\'instant.'**
  String get allSectorsEmpty;

  /// Banner on Accueil when an admin opened a sector they are not in (HomeAdmin mockup).
  ///
  /// In fr, this message translates to:
  /// **'Administrateur · pas membre'**
  String get adminBannerTitle;

  /// Second line of the banner of an admin who is not in the sector.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes pas dans l\'équipe de ce secteur.'**
  String get adminBannerBody;

  /// Button of the banner: the admin joins the team at once (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get adminBannerJoin;

  /// Button of Équipe for an admin who only visits the sector: forgets it on the phone, writes nothing (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'Retirer de Mes secteurs'**
  String get teamForgetVisit;

  /// « supprimée par un administrateur »: an admin of the app who is not in the team (PLAN §5.12).
  ///
  /// In fr, this message translates to:
  /// **'un administrateur'**
  String get corbeilleAdmin;

  /// What screen readers say for the map (Accueil, Ajouter des rues).
  ///
  /// In fr, this message translates to:
  /// **'Carte du secteur'**
  String get mapLabel;

  /// Round button over the map that centres it on the phone's position (PLAN §5.3); said by screen readers and shown as its tooltip.
  ///
  /// In fr, this message translates to:
  /// **'Me localiser'**
  String get mapLocateMe;

  /// Snackbar after « Me localiser » when the phone's location service (GPS) is off.
  ///
  /// In fr, this message translates to:
  /// **'La localisation du téléphone est désactivée.'**
  String get mapLocationServiceOff;

  /// Snackbar after « Me localiser » when the user refused the system's location dialog; the next tap asks again.
  ///
  /// In fr, this message translates to:
  /// **'Autorisez la localisation pour vous situer sur la carte.'**
  String get mapLocationRefused;

  /// Snackbar after « Me localiser » when the location access was refused for good; its action opens the phone's settings.
  ///
  /// In fr, this message translates to:
  /// **'La localisation est refusée pour l\'application. Autorisez-la dans les réglages.'**
  String get mapLocationRefusedForever;

  /// Action of the snackbar above: opens the app's page of the phone's settings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get mapLocationSettings;

  /// Snackbar after « Me localiser » when the phone gives no position (no GPS fix yet).
  ///
  /// In fr, this message translates to:
  /// **'Position introuvable pour l\'instant. Réessayez dans un moment.'**
  String get mapPositionUnavailable;

  /// Gallery section: the map widget, and the title of its debug screen.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get galleryMap;

  /// Gallery button opening the debug screen of the map widget.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la carte'**
  String get galleryOpenMap;

  /// Debug map screen: shows or hides the highlighted « selected road ».
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une route'**
  String get galleryMapSelectRoad;

  /// Debug map screen: a street of the sample was tapped.
  ///
  /// In fr, this message translates to:
  /// **'Rue touchée : {street}'**
  String galleryMapStreetTapped(String street);

  /// Debug map screen: the map was tapped outside the sample streets.
  ///
  /// In fr, this message translates to:
  /// **'Touché en {latitude}, {longitude}'**
  String galleryMapTapped(String latitude, String longitude);

  /// Label of the communes of « Nouveau secteur » (#78), and header of the communes in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Communes'**
  String get communesLabel;

  /// Placeholder of the field that searches a commune to add to a sector (« Nouveau secteur », Équipe).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une commune…'**
  String get communeAddHint;

  /// Screen-reader label and tooltip of the ✕ of a commune chip or row.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name}'**
  String communeRemove(String name);

  /// Header of the sector's communes in Équipe.
  ///
  /// In fr, this message translates to:
  /// **'Communes ({count})'**
  String teamCommunesHeader(int count);

  /// Button under the communes of Équipe, and title of the sheet it opens.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une commune'**
  String get teamAddCommune;

  /// Snackbar of Équipe: the commune picked is already one of the sector's.
  ///
  /// In fr, this message translates to:
  /// **'Cette commune est déjà dans le secteur.'**
  String get teamCommuneAlreadyIn;

  /// Snackbar of Équipe: the sector covers as many communes as it may.
  ///
  /// In fr, this message translates to:
  /// **'Un secteur a au plus {max} communes.'**
  String teamTooManyCommunes(int max);

  /// Row of « Rues » in Secteur, and title of the screen it opens (PLAN §5.4, §5.14).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des rues'**
  String get addStreetsTitle;

  /// Screen-reader name of the « Carte | Liste » tabs of « Ajouter des rues ».
  ///
  /// In fr, this message translates to:
  /// **'Ajouter depuis'**
  String get addStreetsModes;

  /// Tab of « Ajouter des rues »: the map.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get addStreetsMapTab;

  /// Tab of « Ajouter des rues »: the checklist of a commune's streets.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get addStreetsListTab;

  /// Right of a street of the « Liste » tab that the sector already has.
  ///
  /// In fr, this message translates to:
  /// **'déjà dans le secteur'**
  String get alreadyInSector;

  /// Button of the « Liste » tab: adds the ticked streets to the sector.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Ajouter} =1{Ajouter 1 rue} other{Ajouter {count} rues}}'**
  String addButton(int count);

  /// In place of the button of the « Liste » tab while streets are added.
  ///
  /// In fr, this message translates to:
  /// **'Ajout en cours… {done}/{total}'**
  String addProgress(int done, int total);

  /// Snackbar once every street ticked in the « Liste » tab is in the sector.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune nouvelle rue} =1{1 rue ajoutée au secteur} other{{count} rues ajoutées au secteur}}'**
  String addDone(int count);

  /// Snackbar once the streets ticked are in the sector, some back from the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'{added, plural, =1{1 rue ajoutée} other{{added} rues ajoutées}}, {restored, plural, =1{1 restaurée} other{{restored} restaurées}}'**
  String addDoneAndRestored(int added, int restored);

  /// Under the checklist of the « Liste » tab when some streets could not be added.
  ///
  /// In fr, this message translates to:
  /// **'{added, plural, =0{Aucune rue ajoutée} =1{1 rue ajoutée} other{{added} rues ajoutées}}, {failed, plural, =1{1 en échec} other{{failed} en échec}}. {reason} Les rues encore cochées restent à ajouter.'**
  String addPartial(int added, int failed, String reason);

  /// Header of Accueil's panel (PLAN §5.14): the doors done of every street of the sector, out of all their doors.
  ///
  /// In fr, this message translates to:
  /// **'Rues · {done}/{total}'**
  String homeStreets(int done, int total);

  /// What screen readers say for « Rues · 31/50 ».
  ///
  /// In fr, this message translates to:
  /// **'Rues, {done} sur {total} faits'**
  String homeStreetsSemantics(int done, int total);

  /// Accueil's panel when the sector has no street at all.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rue dans le secteur pour l\'instant.'**
  String get homeNoStreet;

  /// Screen-reader name of the handle of Accueil's panel: shows the whole list of streets.
  ///
  /// In fr, this message translates to:
  /// **'Afficher toute la liste'**
  String get homePanelExpand;

  /// Screen-reader name of the handle of Accueil's panel once it shows the whole list: brings back the map.
  ///
  /// In fr, this message translates to:
  /// **'Réduire la liste'**
  String get homePanelReduce;

  /// The map's legend once folded: a small chip that unfolds it.
  ///
  /// In fr, this message translates to:
  /// **'Légende'**
  String get mapLegend;

  /// Screen-reader name of the folded legend chip.
  ///
  /// In fr, this message translates to:
  /// **'Afficher la légende'**
  String get mapLegendShow;

  /// Screen-reader name of the unfolded legend: a tap folds it.
  ///
  /// In fr, this message translates to:
  /// **'Masquer la légende'**
  String get mapLegendHide;

  /// Legend of the map: a street with every door done (green line).
  ///
  /// In fr, this message translates to:
  /// **'faite'**
  String get mapLegendStreetDone;

  /// Legend of the map: a street partly visited (orange line).
  ///
  /// In fr, this message translates to:
  /// **'en partie'**
  String get mapLegendStreetPartial;

  /// Legend of the map: a street with nothing visited yet (blue line).
  ///
  /// In fr, this message translates to:
  /// **'à faire'**
  String get mapLegendStreetToDo;

  /// Placeholder and screen-reader name of the search box of « Ajouter des rues » (Pick mockup).
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une rue'**
  String get addStreetsSearchHint;

  /// Tooltip of the ✕ of the search box: empties it and closes the results.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get addStreetsSearchClear;

  /// Under the search box when the BAN finds no street of that name in the sector's communes.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rue trouvée.'**
  String get addStreetsSearchNone;

  /// Under the search box when the phone is offline.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour chercher une rue.'**
  String get addStreetsSearchNoNetwork;

  /// Under the search box when the address service failed while the phone has a connection (#137).
  ///
  /// In fr, this message translates to:
  /// **'Impossible de chercher une rue pour l\'instant. Réessayez plus tard.'**
  String get addStreetsSearchError;

  /// Screen-reader name and tooltip of the ✕ at the top right of the street card, which closes it like a tap elsewhere on the map or the back gesture (PLAN §5.3, §5.4).
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get streetCardClose;

  /// Chip of the card of a street of the sector: its doors done.
  ///
  /// In fr, this message translates to:
  /// **'{done}/{total} faits'**
  String streetCardProgress(int done, int total);

  /// What screen readers say for « 31/42 faits ».
  ///
  /// In fr, this message translates to:
  /// **'{done} sur {total} faits'**
  String streetCardProgressSemantics(int done, int total);

  /// Button of the card of a street of the sector: opens the street.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get streetCardOpen;

  /// Chip of the card of a street of the sector tapped on « Ajouter des rues » (PLAN §5.19): the street is in the sector already, so it is changed or deleted, not ticked.
  ///
  /// In fr, this message translates to:
  /// **'Dans le secteur'**
  String get streetCardInSector;

  /// Title of the manual street form (PLAN §5.5, Manual mockup).
  ///
  /// In fr, this message translates to:
  /// **'Rue à la main'**
  String get manualTitle;

  /// Label of the name field of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Nom de la rue'**
  String get manualName;

  /// Label of the commune of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get manualCommune;

  /// Over the commune search of « Rue à la main » for a sector without commune nor street.
  ///
  /// In fr, this message translates to:
  /// **'Le secteur n\'a pas encore de commune : cherchez celle de la rue.'**
  String get manualNoCommune;

  /// Label of the first number of the range of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Du n°'**
  String get manualFrom;

  /// Label of the last number of the range of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Au n°'**
  String get manualTo;

  /// Screen-reader name of « Les deux | Impairs | Pairs ».
  ///
  /// In fr, this message translates to:
  /// **'Côtés'**
  String get manualSides;

  /// Both sides of the street.
  ///
  /// In fr, this message translates to:
  /// **'Les deux'**
  String get manualBothSides;

  /// Odd numbers only.
  ///
  /// In fr, this message translates to:
  /// **'Impairs'**
  String get manualOddSide;

  /// Even numbers only.
  ///
  /// In fr, this message translates to:
  /// **'Pairs'**
  String get manualEvenSide;

  /// Label of the extra numbers of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Numéros en plus'**
  String get manualExtras;

  /// Under the extra numbers field.
  ///
  /// In fr, this message translates to:
  /// **'Séparés par des virgules.'**
  String get manualExtrasHelper;

  /// Under the preview of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Fonctionne sans réseau. La rue n\'aura pas de tracé sur la carte.'**
  String get manualOffline;

  /// Button of « Rue à la main ».
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la rue'**
  String get manualAdd;

  /// Snackbar once a street typed in by hand is added.
  ///
  /// In fr, this message translates to:
  /// **'« {name} » ajoutée au secteur.'**
  String manualAdded(String name);

  /// Outlined button under the totals of Accueil's panel (RunStart mockup), for an active member of the open secteur while no tournée is on (PLAN §5.13).
  ///
  /// In fr, this message translates to:
  /// **'Commencer une tournée'**
  String get roundStart;

  /// Snackbar of Accueil when « Commencer une tournée » is tapped while a tournée started in another secteur is still on: one tournée at a time on a phone.
  ///
  /// In fr, this message translates to:
  /// **'Une tournée est déjà en cours dans un autre secteur.'**
  String get roundAlreadyOnElsewhere;

  /// Snackbar of the street screen and the building grid when a house, a door or the building's « Repasser » is tapped while no tournée is on (StreetIdle mockup, PLAN §5.14): houses are marked only during a tournée.
  ///
  /// In fr, this message translates to:
  /// **'Commencez une tournée pour marquer les maisons.'**
  String get markingNeedsRound;

  /// Action of the « Commencez une tournée… » snackbar: starts the tournée (offline too) and stays on the street.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get markingStartRound;

  /// Snackbar, with no action, when an admin visiting the secteur (never in a tournée) taps a house, a door or the building's « Repasser » (PLAN §5.14).
  ///
  /// In fr, this message translates to:
  /// **'Seuls les membres en tournée marquent les maisons.'**
  String get markingMembersOnly;

  /// How long the tournée has been on, in its first minute: « En tournée · moins d'une minute » (PLAN §5.13, §5.14).
  ///
  /// In fr, this message translates to:
  /// **'moins d\'une minute'**
  String get roundElapsedJustStarted;

  /// How long the tournée has been on, under an hour: « 20 min ».
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String roundElapsedMinutes(int minutes);

  /// How long the tournée has been on: « 1 h 20 »; minutes with two digits.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes}'**
  String roundElapsedHours(int hours, String minutes);

  /// How long the tournée has been on, on a whole hour: « 2 h ».
  ///
  /// In fr, this message translates to:
  /// **'{hours} h'**
  String roundElapsedWholeHours(int hours);

  /// First line of the « En tournée » band on top of Accueil, the street screen and the building grid (RunHome, RunStreet mockups, PLAN §5.14): « En tournée · 1 h 20 ».
  ///
  /// In fr, this message translates to:
  /// **'En tournée · {elapsed}'**
  String roundBandSince(String elapsed);

  /// Second line of the « En tournée » band, which opens « Dons de la tournée »: « 19 dons · 280 € › ».
  ///
  /// In fr, this message translates to:
  /// **'{totals} ›'**
  String roundBandTotals(String totals);

  /// What screen readers hear for the left part of the « En tournée » band, a button that opens « Dons de la tournée »: « En tournée depuis 1 h 20, 19 dons, 280 €. Voir les dons ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{En tournée depuis {elapsed}, {count} don, {amount}. Voir les dons} other{En tournée depuis {elapsed}, {count} dons, {amount}. Voir les dons}}'**
  String roundBandSpoken(String elapsed, int count, String amount);

  /// The paid dons of the tournée and their money (PLAN §5.13): « 19 dons · 280 € », « 1 don · 10 € », « 0 don · 0 € ». A free calendar is not a don of money.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} don · {amount}} other{{count} dons · {amount}}}'**
  String roundTotals(int count, String amount);

  /// The ink pill (■) at the right of the « En tournée » band, which opens « Bilan de la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get roundFinish;

  /// What screen readers hear for « ■ Terminer ».
  ///
  /// In fr, this message translates to:
  /// **'Terminer la tournée'**
  String get roundFinishSpoken;

  /// An amount in whole euros: « 10 € », « 1 280 € ».
  ///
  /// In fr, this message translates to:
  /// **'{euros} €'**
  String amountEuros(int euros);

  /// An amount with cents: « 7,50 € ».
  ///
  /// In fr, this message translates to:
  /// **'{euros},{cents} €'**
  String amountEurosCents(int euros, String cents);

  /// An amount with cents as « Montant » shows it, prefilled in « Modifier le don »: « 7,50 ».
  ///
  /// In fr, this message translates to:
  /// **'{euros},{cents}'**
  String amountInputCents(int euros, String cents);

  /// Title of the step of the status picker after « Fait » during a tournée, or « + Ajouter un don » (PLAN §5.6, RunStreet mockup).
  ///
  /// In fr, this message translates to:
  /// **'Montant du don'**
  String get donationStepTitle;

  /// Screen-reader name and tooltip of the ✕ of « Montant du don » after « Fait » on a house: no calendar was handed over, the house goes back as it was.
  ///
  /// In fr, this message translates to:
  /// **'Annuler : la maison reprend son statut'**
  String get donationCancelHouse;

  /// The same on a door of a building.
  ///
  /// In fr, this message translates to:
  /// **'Annuler : la porte reprend son statut'**
  String get donationCancelDoor;

  /// Screen-reader name of the choice « Espèces | Chèque | Carte ».
  ///
  /// In fr, this message translates to:
  /// **'Moyen de paiement'**
  String get paymentMethodGroup;

  /// A payment method: on the choice, in « Dons de la tournée » and in the « Bilan ».
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get paymentCash;

  /// A payment method, on the choice and in « Dons de la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'Chèque'**
  String get paymentCheque;

  /// A payment method, on the choice (short).
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get paymentCard;

  /// A payment method in « Dons de la tournée » and in the « Bilan ».
  ///
  /// In fr, this message translates to:
  /// **'Carte bancaire'**
  String get paymentCardLong;

  /// The cheques line of « ARGENT RÉCOLTÉ » in the « Bilan ».
  ///
  /// In fr, this message translates to:
  /// **'Chèques'**
  String get paymentCheques;

  /// Button of « Montant du don », and title of the step it opens, where the amount is typed.
  ///
  /// In fr, this message translates to:
  /// **'Autre montant'**
  String get donationOtherAmount;

  /// Button of « Montant du don » (a calendar given for free), and such a don in « Dons de la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'Calendrier offert'**
  String get donationFreeCalendar;

  /// Label of the amount field of « Autre montant », « Nouveau don » and « Modifier le don ».
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get amountLabel;

  /// After the amount typed in « Montant ».
  ///
  /// In fr, this message translates to:
  /// **'€'**
  String get amountSuffix;

  /// Under the amount field of « Autre montant ».
  ///
  /// In fr, this message translates to:
  /// **'Par exemple 7,50'**
  String get amountHint;

  /// Under « Montant » when « Valider » is tapped with nothing typed.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez un montant.'**
  String get amountEmpty;

  /// Under « Montant » when what is typed is not a number, or 0.
  ///
  /// In fr, this message translates to:
  /// **'Entrez un montant valide.'**
  String get amountNotValid;

  /// Under « Montant » when three digits follow the comma.
  ///
  /// In fr, this message translates to:
  /// **'Deux chiffres après la virgule au plus.'**
  String get amountTooManyDecimals;

  /// Under « Montant » past 1 000 €.
  ///
  /// In fr, this message translates to:
  /// **'1 000 € au plus par don.'**
  String get amountTooLarge;

  /// Button of « Autre montant », « Nouveau don » and « Modifier le don »: the don is kept.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get donationValidate;

  /// What a paid don is in a snackbar: « 10 € en espèces ».
  ///
  /// In fr, this message translates to:
  /// **'{amount} en {method}'**
  String donationPaid(String amount, String method);

  /// The cash method inside a sentence: « 10 € en espèces ».
  ///
  /// In fr, this message translates to:
  /// **'espèces'**
  String get paymentCashWord;

  /// The cheque method inside a sentence: « 5 € en chèque ».
  ///
  /// In fr, this message translates to:
  /// **'chèque'**
  String get paymentChequeWord;

  /// The card method inside a sentence: « 10 € en carte ».
  ///
  /// In fr, this message translates to:
  /// **'carte'**
  String get paymentCardWord;

  /// A free calendar inside a sentence: « N° 7 fait · calendrier offert ».
  ///
  /// In fr, this message translates to:
  /// **'calendrier offert'**
  String get donationFreeWord;

  /// Snackbar once « Fait » and its don are stored during a tournée (PLAN §5.6), with « Annuler », which takes the don back too: « N° 7 fait · 10 € en espèces ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} fait · {donation}'**
  String houseDoneWithDonation(String number, String donation);

  /// The same for a door of a building: « Porte 51 : fait · 10 € en espèces ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} : fait · {donation}'**
  String doorDoneWithDonation(String label, String donation);

  /// Snackbar once « + Ajouter un don » gave a don for a house already done: « N° 9 · 5 € en chèque ajouté ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} · {donation} ajouté'**
  String houseDonationAdded(String number, String donation);

  /// The same for a door: « Porte 51 · 5 € en chèque ajouté ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} · {donation} ajouté'**
  String doorDonationAdded(String label, String donation);

  /// Snackbar once « + Ajouter un don » gave a don, but the house took no calendar (no longer done, changed meanwhile by a teammate; #155): the money is still the tournée's.
  ///
  /// In fr, this message translates to:
  /// **'N° {number} · {donation} ajouté, calendrier non compté'**
  String houseDonationAddedNoCalendar(String number, String donation);

  /// The same for a door.
  ///
  /// In fr, this message translates to:
  /// **'Porte {label} · {donation} ajouté, calendrier non compté'**
  String doorDonationAddedNoCalendar(String label, String donation);

  /// Snackbar once a ✓ was taken back during a tournée and its own dons left the tournée (PLAN §5.21), with « Annuler », which puts the house and its dons back: « N° 3 : personne · son don de 20 € en espèces est retiré de la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'{marked} · {takenOut}'**
  String markedWithDonationsTakenOut(String marked, String takenOut);

  /// After « N° 3 : personne · »: the one paid don noted from that house left the tournée (PLAN §5.21).
  ///
  /// In fr, this message translates to:
  /// **'son don de {donation} est retiré de la tournée'**
  String donationTakenOutPaid(String donation);

  /// After « N° 4 : personne · »: the one free calendar noted from that house left the tournée (PLAN §5.21).
  ///
  /// In fr, this message translates to:
  /// **'son calendrier offert est retiré de la tournée'**
  String get donationTakenOutFree;

  /// After « N° 9 : personne · »: two dons or more noted from that house left the tournée, with the money of the paid ones (PLAN §5.21): « ses 2 dons (15 €) sont retirés de la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'ses {count} dons ({amount}) sont retirés de la tournée'**
  String donationsTakenOut(int count, String amount);

  /// « + Ajouter un don » of the status picker on a house done during a tournée (RunStreet mockup), and the button of « Dons de la tournée » (RunDons mockup).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un don'**
  String get addDonation;

  /// Title of the list of the tournée's dons (RunDons mockup).
  ///
  /// In fr, this message translates to:
  /// **'Dons de la tournée'**
  String get donsTitle;

  /// « Dons de la tournée » before the first don.
  ///
  /// In fr, this message translates to:
  /// **'Aucun don pour l\'instant.'**
  String get donsEmpty;

  /// Title of the sheet « Ajouter un don » of « Dons de la tournée » opens: money from someone with no house.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau don'**
  String get donationNewTitle;

  /// Title of the sheet a don of « Dons de la tournée » opens (RunDon mockup).
  ///
  /// In fr, this message translates to:
  /// **'Modifier le don'**
  String get donationEditTitle;

  /// Link of « Modifier le don »: the don leaves the tournée.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce don'**
  String get donationRemove;

  /// Title of the screen « Terminer » opens (RunRecap mockup).
  ///
  /// In fr, this message translates to:
  /// **'Bilan de la tournée'**
  String get recapTitle;

  /// Under « Bilan de la tournée »: « samedi 24 octobre, de 14 h 05 à 18 h 20 » (shown with a capital first letter).
  ///
  /// In fr, this message translates to:
  /// **'{day}, de {start} à {end}'**
  String recapWhen(DateTime day, String start, String end);

  /// A time of day: « 14 h 05 »; minutes with two digits.
  ///
  /// In fr, this message translates to:
  /// **'{hour} h {minute}'**
  String clockTime(int hour, String minute);

  /// A time of day on the hour: « 18 h ».
  ///
  /// In fr, this message translates to:
  /// **'{hour} h'**
  String clockTimeWhole(int hour);

  /// Under the first figure of the « Bilan » (« 23 maisons visitées »).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{maison visitée} other{maisons visitées}}'**
  String recapHouses(int count);

  /// Under the second figure of the « Bilan » (« 19 dons »).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{don} other{dons}}'**
  String recapDons(int count);

  /// Under the third figure of the « Bilan » (« 2 calendriers offerts »).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{calendrier offert} other{calendriers offerts}}'**
  String recapFree(int count);

  /// Section header of the « Bilan » (shown in capitals).
  ///
  /// In fr, this message translates to:
  /// **'Argent récolté'**
  String get recapMoney;

  /// How many dons of a method, in the « Bilan »: « 15 dons », « 1 don », « 0 don ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} don} other{{count} dons}}'**
  String donCount(int count);

  /// Last line of « ARGENT RÉCOLTÉ ».
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get recapTotal;

  /// Row of the « Bilan » that opens « Dons de la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'Voir les dons'**
  String get recapSeeDons;

  /// Red button of the « Bilan »: asks, then sends the summary.
  ///
  /// In fr, this message translates to:
  /// **'Valider la tournée'**
  String get recapValidate;

  /// Button of the « Bilan »: back, the tournée goes on.
  ///
  /// In fr, this message translates to:
  /// **'Continuer la tournée'**
  String get recapContinue;

  /// Title of the dialog « Valider la tournée » opens.
  ///
  /// In fr, this message translates to:
  /// **'Valider la tournée ?'**
  String get recapConfirmTitle;

  /// Body of that dialog: a validated tournée is never changed.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pourrez plus la modifier.'**
  String get recapConfirmBody;

  /// Button of that dialog that validates the tournée.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get recapConfirmOk;

  /// Red text button of the « Bilan », under « Continuer la tournée »: asks, then forgets a tournée started by mistake (#136).
  ///
  /// In fr, this message translates to:
  /// **'Abandonner la tournée'**
  String get recapAbandon;

  /// Title of the dialog « Abandonner la tournée » opens.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner la tournée ?'**
  String get recapAbandonTitle;

  /// Body of that dialog: the dons go, nothing reaches « Collecte », the marks stay.
  ///
  /// In fr, this message translates to:
  /// **'Ses dons seront perdus. Les maisons marquées restent marquées.'**
  String get recapAbandonBody;

  /// Red button of that dialog that forgets the tournée.
  ///
  /// In fr, this message translates to:
  /// **'Abandonner'**
  String get recapAbandonOk;

  /// Header of the collecte row of Équipe (shown in capitals, RunTeam mockup) and title of the Collecte screen (Cash mockup, PLAN §5.13).
  ///
  /// In fr, this message translates to:
  /// **'Collecte {campaign}'**
  String collecteTitle(String campaign);

  /// First line of the collecte row of Équipe: the money of every validated tournée of the campaign (« 600 € récoltés »). Never per member.
  ///
  /// In fr, this message translates to:
  /// **'{amount} récoltés'**
  String teamCollecteRaised(String amount);

  /// Second line of the collecte row of Équipe: « 41 dons en 4 tournées », « 1 don en 1 tournée », « 0 don en 0 tournée ».
  ///
  /// In fr, this message translates to:
  /// **'{dons} en {rounds, plural, one{{rounds} tournée} other{{rounds} tournées}}'**
  String teamCollecteDons(String dons, int rounds);

  /// What screen readers hear for the collecte row of Équipe, a button that opens the Collecte screen.
  ///
  /// In fr, this message translates to:
  /// **'{title} : {raised}, {dons}'**
  String teamCollecteSpoken(String title, String raised, String dons);

  /// Under the title of the Collecte screen.
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} · tournées validées'**
  String collecteSubtitle(String number);

  /// Section header of the Collecte screen over the totals of every validated tournée (shown in capitals): « TOTAL DES 4 TOURNÉES ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Total des tournées} =1{Total de la tournée} other{Total des {count} tournées}}'**
  String collecteTotalHeader(int count);

  /// Line of the totals of the Collecte screen: how many calendars were given for free, with no amount.
  ///
  /// In fr, this message translates to:
  /// **'Calendriers offerts'**
  String get collecteFree;

  /// Section header of the Collecte screen over the validated tournées, newest first (shown in capitals).
  ///
  /// In fr, this message translates to:
  /// **'Tournées'**
  String get collecteRoundsHeader;

  /// A validated tournée in the Collecte screen: « Sam. 24 oct. · 14:05 → 18:20 » (shown with a capital first letter). Never its member.
  ///
  /// In fr, this message translates to:
  /// **'{day} · {start} → {end}'**
  String collecteRoundWhen(DateTime day, DateTime start, DateTime end);

  /// Under a validated tournée in the Collecte screen: « 23 maisons, 19 dons ».
  ///
  /// In fr, this message translates to:
  /// **'{houses, plural, one{{houses} maison} other{{houses} maisons}}, {dons}'**
  String collecteRoundLine(int houses, String dons);

  /// What screen readers hear for a folded tournée of the Collecte screen; a tap shows its methods.
  ///
  /// In fr, this message translates to:
  /// **'{when}, {amount}, afficher le détail'**
  String collecteRoundShow(String when, String amount);

  /// What screen readers hear for an unfolded tournée of the Collecte screen; a tap folds it.
  ///
  /// In fr, this message translates to:
  /// **'{when}, {amount}, masquer le détail'**
  String collecteRoundHide(String when, String amount);

  /// At the bottom of the Collecte screen (PLAN §5.20: a validated tournée may now be corrected).
  ///
  /// In fr, this message translates to:
  /// **'Les dons ne sont jamais associés à une adresse.'**
  String get collecteFooter;

  /// Under the line of a corrected tournée of the Collecte screen, folded or not (CashCorrect mockup): « ✎ Corrigée le 15 nov. ».
  ///
  /// In fr, this message translates to:
  /// **'✎ Corrigée le {day}'**
  String collecteCorrectedOn(DateTime day);

  /// Amber badge of a tournée whose correction added dons or calendars: houses visited that nobody marked (CashCorrect mockup).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{⚠ {count} maison à marquer} other{⚠ {count} maisons à marquer}}'**
  String collecteToMark(int count);

  /// Outlined pill under « ⚠ 1 maison à marquer »: opens « Quelle maison ? ».
  ///
  /// In fr, this message translates to:
  /// **'Marquer une maison'**
  String get collecteMarkHouse;

  /// What screen readers hear for « Marquer une maison ».
  ///
  /// In fr, this message translates to:
  /// **'Marquer une maison oubliée de la tournée du {when}'**
  String collecteMarkHouseSpoken(String when);

  /// Muted text button beside « Marquer une maison »: one fewer house to mark, asked nothing.
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get collecteIgnore;

  /// What screen readers hear for « Ignorer ».
  ///
  /// In fr, this message translates to:
  /// **'Ignorer une maison à marquer de la tournée du {when}'**
  String collecteIgnoreSpoken(String when);

  /// Line of an unfolded tournée of the Collecte screen that opens its list of dons, read-only (CashCorrectOpen mockup). The count is the dons of money; a free calendar is not one.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Voir les dons} =1{Voir le don} other{Voir les {count} dons}}'**
  String collecteSeeDons(int count);

  /// Amber block of an unfolded tournée whose list of dons no longer adds up to its totals (after « Totaux » was corrected).
  ///
  /// In fr, this message translates to:
  /// **'La liste des dons ne correspond plus aux totaux.'**
  String get collecteListDiffers;

  /// Outlined pill at the end of an unfolded sent tournée of the Collecte screen: opens « Corriger la tournée ».
  ///
  /// In fr, this message translates to:
  /// **'✎ Corriger'**
  String get collecteCorrect;

  /// What screen readers hear for « ✎ Corriger ».
  ///
  /// In fr, this message translates to:
  /// **'Corriger la tournée du {when}'**
  String collecteCorrectSpoken(String when);

  /// Snackbar of the Collecte screen once a correction is saved (kept on the phone, sent when the network allows).
  ///
  /// In fr, this message translates to:
  /// **'Correction enregistrée.'**
  String get correctionSaved;

  /// Title of the screen that corrects a validated tournée (RoundCorrect mockups).
  ///
  /// In fr, this message translates to:
  /// **'Corriger la tournée'**
  String get correctTitle;

  /// Under the title « Corriger la tournée »: « Sam. 14 nov. · 14:05 → 18:20 · 23 maisons ».
  ///
  /// In fr, this message translates to:
  /// **'{when} · {houses, plural, one{{houses} maison} other{{houses} maisons}}'**
  String correctSubtitle(String when, int houses);

  /// What screen readers hear for the switch « Don par don | Totaux ».
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get correctTabsLabel;

  /// First side of the switch of « Corriger la tournée »: the list of dons.
  ///
  /// In fr, this message translates to:
  /// **'Don par don'**
  String get correctTabDons;

  /// Second side of the switch of « Corriger la tournée »: the count and amount per method.
  ///
  /// In fr, this message translates to:
  /// **'Totaux'**
  String get correctTabTotals;

  /// Above the list on « Don par don »: « 20 dons · 205 € · touchez un don pour le changer. ».
  ///
  /// In fr, this message translates to:
  /// **'{totals} · touchez un don pour le changer.'**
  String correctDonsLine(String totals);

  /// Red button at the bottom of « Corriger la tournée »; greyed while a line is wrong.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get correctSave;

  /// Label of the count of a method on « Totaux ».
  ///
  /// In fr, this message translates to:
  /// **'Dons'**
  String get correctCount;

  /// Label of the amount of a method on « Totaux ».
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get correctAmount;

  /// What screen readers hear for the count field of a method on « Totaux ».
  ///
  /// In fr, this message translates to:
  /// **'Dons en {method}'**
  String correctCountSpoken(String method);

  /// What screen readers hear for the amount field of a method on « Totaux ».
  ///
  /// In fr, this message translates to:
  /// **'Montant en {method}'**
  String correctAmountSpoken(String method);

  /// Under the total on « Totaux ».
  ///
  /// In fr, this message translates to:
  /// **'Les maisons visitées et les heures ne changent pas. La liste des dons reste telle quelle et sera signalée si elle ne correspond plus.'**
  String get correctTotalsHelp;

  /// Under a method of « Totaux » with dons and no amount: « Un montant pour 8 dons. ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Un montant pour {count} don.} other{Un montant pour {count} dons.}}'**
  String correctAmountMissing(int count);

  /// Under a method of « Totaux » with an amount and no don: « Au moins 1 don pour 20 €. ».
  ///
  /// In fr, this message translates to:
  /// **'Au moins 1 don pour {amount}.'**
  String correctCountMissing(String amount);

  /// Under a count of « Totaux » past the bound of the server.
  ///
  /// In fr, this message translates to:
  /// **'9 999 au plus.'**
  String get correctTooMany;

  /// Title of the confirmation of « Enregistrer » (RoundCorrectConfirm mockup).
  ///
  /// In fr, this message translates to:
  /// **'Corriger la tournée ?'**
  String get correctConfirmTitle;

  /// Body of the confirmation: the total before and after (« Total : 19 dons, 210 € / → 20 dons, 205 € »).
  ///
  /// In fr, this message translates to:
  /// **'Total : {before}\n→ {after}'**
  String correctConfirmBody(String before, String after);

  /// A total in the confirmation: « 19 dons, 210 € ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} don, {amount}} other{{count} dons, {amount}}}'**
  String correctConfirmTotal(int count, String amount);

  /// Line under the totals of the confirmation, only when the correction changes the free calendars (#172): « Calendriers offerts : 2 → 3 ».
  ///
  /// In fr, this message translates to:
  /// **'Calendriers offerts : {before} → {after}'**
  String correctConfirmFree(int before, int after);

  /// Muted line under the totals of the confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Tout le secteur verra les nouveaux chiffres.'**
  String get correctConfirmAside;

  /// Red button of the confirmation: saves the correction.
  ///
  /// In fr, this message translates to:
  /// **'Corriger'**
  String get correctConfirmOk;

  /// Title of the screen that finds a forgotten house (MarkForgotten mockup).
  ///
  /// In fr, this message translates to:
  /// **'Quelle maison ?'**
  String get whichHouseTitle;

  /// Under « Quelle maison ? »: « Tournée du sam. 14 nov. · 1 maison à marquer ».
  ///
  /// In fr, this message translates to:
  /// **'Tournée du {day} · {count, plural, one{{count} maison à marquer} other{{count} maisons à marquer}}'**
  String whichHouseSubtitle(DateTime day, int count);

  /// Amber line on « Quelle maison ? ».
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la rue de la maison oubliée, puis touchez la maison.'**
  String get whichHouseInfo;

  /// Under the street's name in « Touchez la maison oubliée »: « Villefranche-sur-Saône · 31/42 ».
  ///
  /// In fr, this message translates to:
  /// **'{commune} · {done}/{total}'**
  String forgottenStreetSubtitle(String commune, int done, int total);

  /// Amber line of the street, and of a building's doors, in « Touchez la maison oubliée » (MarkForgottenStreet mockup).
  ///
  /// In fr, this message translates to:
  /// **'Touchez la maison oubliée : elle sera marquée ✓ Fait.'**
  String get forgottenStreetInfo;

  /// Snackbar of a tap on a house already done in « Touchez la maison oubliée ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} : déjà marquée ✓.'**
  String forgottenHouseDone(String number);

  /// Snackbar of a tap on a house already refused in « Touchez la maison oubliée ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} : déjà marquée ⊘.'**
  String forgottenHouseRefused(String number);

  /// Snackbar of a tap on a door already done in « Touchez la maison oubliée ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {door} : déjà marquée ✓.'**
  String forgottenDoorDone(String door);

  /// Snackbar of a tap on a door already refused in « Touchez la maison oubliée ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {door} : déjà marquée ⊘.'**
  String forgottenDoorRefused(String door);

  /// Snackbar of the Collecte screen once the forgotten house is marked: « N° 3 rue des Lilas marquée ✓. » (the street's name with a small first letter).
  ///
  /// In fr, this message translates to:
  /// **'N° {number} {street} marquée ✓.'**
  String forgottenHouseMarked(String number, String street);

  /// Snackbar of the Collecte screen once the forgotten door is marked: « Porte 51 du 8 rue des Lilas marquée ✓. ».
  ///
  /// In fr, this message translates to:
  /// **'Porte {door} du {number} {street} marquée ✓.'**
  String forgottenDoorMarked(String door, String number, String street);

  /// The Collecte screen when no secteur is open or its tournées cannot be read.
  ///
  /// In fr, this message translates to:
  /// **'La collecte ne peut pas être affichée.'**
  String get collecteUnavailable;

  /// Under the totals of the Collecte screen, only while some tournées of this phone wait to reach the server (PLAN §5.16, CashUnsent mockup).
  ///
  /// In fr, this message translates to:
  /// **'Sans les tournées pas encore envoyées.'**
  String get collecteUnsentLeftOut;

  /// Section header of the Collecte screen over this phone's validated tournées the server does not have yet (shown in capitals): « PAS ENCORE ENVOYÉES (2) ».
  ///
  /// In fr, this message translates to:
  /// **'Pas encore envoyées ({count})'**
  String collecteUnsentHeader(int count);

  /// Badge of a tournée not yet sent: offline, or the server has not answered yet.
  ///
  /// In fr, this message translates to:
  /// **'⏳ En attente d\'envoi'**
  String get collecteUnsentWaiting;

  /// Badge of a tournée the server refused (the member removed, or the secteur gone); « Réessayer » and « Effacer » under it.
  ///
  /// In fr, this message translates to:
  /// **'⚠ Refusée par le serveur'**
  String get collecteUnsentRefused;

  /// What screen readers hear for a folded tournée not yet sent; a tap shows its methods.
  ///
  /// In fr, this message translates to:
  /// **'{when}, {amount}, {state}, afficher le détail'**
  String collecteUnsentShow(String when, String amount, String state);

  /// What screen readers hear for an unfolded tournée not yet sent; a tap folds it.
  ///
  /// In fr, this message translates to:
  /// **'{when}, {amount}, {state}, masquer le détail'**
  String collecteUnsentHide(String when, String amount, String state);

  /// The waiting state, as screen readers hear it in the tournée's label (without the ⏳).
  ///
  /// In fr, this message translates to:
  /// **'en attente d\'envoi'**
  String get collecteUnsentWaitingSpoken;

  /// The refused state, as screen readers hear it in the tournée's label (without the ⚠).
  ///
  /// In fr, this message translates to:
  /// **'refusée par le serveur'**
  String get collecteUnsentRefusedSpoken;

  /// What screen readers hear for « Réessayer » of a refused tournée.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer d\'envoyer la tournée du {when}'**
  String collecteRetrySpoken(String when);

  /// Red text button beside « Réessayer » of a refused tournée: asks, then the phone forgets it.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get collecteErase;

  /// What screen readers hear for « Effacer » of a refused tournée.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la tournée du {when}'**
  String collecteEraseSpoken(String when);

  /// Title of the dialog « Effacer » opens.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la tournée ?'**
  String get collecteEraseTitle;

  /// Body of that dialog: the phone forgets the tournée's summary, which never reaches the secteur.
  ///
  /// In fr, this message translates to:
  /// **'Ses chiffres seront perdus : la collecte ne la comptera jamais.'**
  String get collecteEraseBody;

  /// Red button of that dialog that forgets the tournée.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get collecteEraseOk;

  /// Snackbar once at start-up when the phone's file of tournées (the one on, those not yet sent) could not be read (#143).
  ///
  /// In fr, this message translates to:
  /// **'Les tournées gardées sur ce téléphone n\'ont pas pu être relues : leurs dons sont perdus.'**
  String get roundsUnreadable;

  /// Selection sheet of « Ajouter des rues » with nothing ticked (PLAN §5.14, Pick mockup).
  ///
  /// In fr, this message translates to:
  /// **'Touchez les rues à ajouter ou tracez une zone.'**
  String get addStreetsPickHint;

  /// Title of the selection sheet: how many streets are ticked.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rue sélectionnée} other{{count} rues sélectionnées}}'**
  String addStreetsPicked(int count);

  /// Under the name of a ticked street in the selection sheet: « Villefranche-sur-Saône · 19 numéros ».
  ///
  /// In fr, this message translates to:
  /// **'{commune} · {numbers}'**
  String addStreetsPickedFacts(String commune, String numbers);

  /// How many numbers a ticked street brings, after its commune.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun numéro} =1{1 numéro} other{{count} numéros}}'**
  String addStreetsNumbers(int count);

  /// How many numbers the part chosen for a ticked street keeps, of all its numbers (PLAN §5.15): « 5 numéros sur 8 », in the selection sheet and the zone's list.
  ///
  /// In fr, this message translates to:
  /// **'{kept, plural, =0{aucun numéro} =1{1 numéro} other{{kept} numéros}} sur {total}'**
  String addStreetsNumbersOf(int kept, int total);

  /// Screen-reader name and tooltip of the ✕ of a ticked street: unticks it.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name}'**
  String addStreetsUntick(String name);

  /// Screen-reader name of the handle of the selection sheet: leaves only its title.
  ///
  /// In fr, this message translates to:
  /// **'Réduire la sélection'**
  String get addStreetsFold;

  /// Screen-reader name of the handle of the folded selection sheet: shows the ticked streets again.
  ///
  /// In fr, this message translates to:
  /// **'Afficher la sélection'**
  String get addStreetsUnfold;

  /// In the selection sheet while the street tapped is looked up.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de la rue…'**
  String get addStreetsLookingUp;

  /// Snackbar when « Toute la rue › » finds that the street ticked is in the sector already (a teammate added it meanwhile): nothing opens.
  ///
  /// In fr, this message translates to:
  /// **'{name} est déjà dans le secteur.'**
  String addStreetsAlreadyIn(String name);

  /// Snackbar once « Supprimer la rue » on the card of « Ajouter des rues » sent the street to the Corbeille (PLAN §5.19). No « Annuler »: the Corbeille restores it.
  ///
  /// In fr, this message translates to:
  /// **'{name} supprimée'**
  String addStreetsStreetDeleted(String name);

  /// Snackbar when a road is tapped offline (PLAN §5.4).
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour ajouter une rue.'**
  String get addStreetsNoNetwork;

  /// Snackbar when the BAN knows no street at the point tapped (a private road, a new estate).
  ///
  /// In fr, this message translates to:
  /// **'Aucune rue connue ici.'**
  String get addStreetsNoStreetHere;

  /// Snackbar when the address service or the map's tiles failed for the road tapped or the zone, while the phone has a connection (#137).
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ajouter des rues pour l\'instant. Réessayez plus tard.'**
  String get addStreetsServiceError;

  /// Action of the look-up snackbars: opens « Rue à la main », which works offline.
  ///
  /// In fr, this message translates to:
  /// **'Saisir à la main'**
  String get addStreetsManualAction;

  /// Link at the bottom of the selection sheet: opens « Rue à la main », offline too.
  ///
  /// In fr, this message translates to:
  /// **'Rue absente de la carte ? Saisir à la main'**
  String get addStreetsManualLink;

  /// Above « Ajouter N rues » when some ticked streets could not be added; they stay ticked.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rue n\'a pas pu être ajoutée : la Base Adresse Nationale donne des numéros incohérents. Saisissez-la à la main.} other{{count} rues n\'ont pas pu être ajoutées : la Base Adresse Nationale donne des numéros incohérents. Saisissez-les à la main.}}'**
  String addStreetsAddFailed(int count);

  /// Above « Ajouter N rues » when the numbers of a street found in a zone could not be read offline; it and the streets after it stay ticked.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rue n\'a pas pu être ajoutée : connexion nécessaire.} other{{count} rues n\'ont pas pu être ajoutées : connexion nécessaire.}}'**
  String addStreetsAddFailedNoNetwork(int count);

  /// Above « Ajouter N rues » when the address service failed for streets found in a zone; they stay ticked.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Impossible d\'ajouter 1 rue pour l\'instant. Réessayez plus tard.} other{Impossible d\'ajouter {count} rues pour l\'instant. Réessayez plus tard.}}'**
  String addStreetsAddFailedService(int count);

  /// The pill next to the search box of « Ajouter des rues »: on, a drag on the map draws a zone (PLAN §5.14, PickZone mockup).
  ///
  /// In fr, this message translates to:
  /// **'Zone'**
  String get addStreetsZone;

  /// Screen-reader name of the « Zone » pill while it is off.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une zone'**
  String get addStreetsZoneStart;

  /// Screen-reader name of the « Zone » pill while it is on: a tap leaves the mode, the ticks stay.
  ///
  /// In fr, this message translates to:
  /// **'Zone en cours, annuler'**
  String get addStreetsZoneStop;

  /// Selection sheet with nothing ticked while « Zone » is on and no zone is drawn.
  ///
  /// In fr, this message translates to:
  /// **'Faites glisser le doigt sur la carte pour tracer une zone.'**
  String get addStreetsZoneHint;

  /// In the zone's sheet while the streets of the zone drawn are looked for.
  ///
  /// In fr, this message translates to:
  /// **'Recherche des rues de la zone…'**
  String get addStreetsZoneLooking;

  /// Title of the zone's sheet: how many streets the zone holds, greyed ones included.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune rue dans la zone} =1{1 rue dans la zone} other{{count} rues dans la zone}}'**
  String addStreetsZoneStreets(int count);

  /// Under a greyed street of the zone's list that the sector has already.
  ///
  /// In fr, this message translates to:
  /// **'Déjà dans le secteur'**
  String get addStreetsZoneInSector;

  /// Under a greyed road of the zone's list that no street of the address base is named after.
  ///
  /// In fr, this message translates to:
  /// **'Aucune adresse connue'**
  String get addStreetsZoneNoAddress;

  /// Snackbar when the zone drawn holds more streets than a zone keeps, or spans too many map tiles to read: nothing is listed.
  ///
  /// In fr, this message translates to:
  /// **'Zone trop grande : {max} rues au plus.'**
  String addStreetsZoneTooLarge(int max);

  /// The part of a street held whole (PLAN §5.15): on « Partie de la rue », the selection rows and edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Toute la rue'**
  String get streetPartWhole;

  /// The part of a street holding no number at all (« Rien » on « Partie de la rue »).
  ///
  /// In fr, this message translates to:
  /// **'Aucun numéro'**
  String get streetPartNothing;

  /// One side of a part: every odd number. Lowercase: the first letter of the whole text is capitalised in code (« Tous les impairs · pairs 2–30 »).
  ///
  /// In fr, this message translates to:
  /// **'tous les impairs'**
  String get streetPartOddAll;

  /// One side of a part: every even number (« Impairs 7–21 · tous les pairs »).
  ///
  /// In fr, this message translates to:
  /// **'tous les pairs'**
  String get streetPartEvenAll;

  /// One side of a part: the odd numbers from one to another (« Impairs 7–21 »).
  ///
  /// In fr, this message translates to:
  /// **'impairs {from}–{to}'**
  String streetPartOddRange(int from, int to);

  /// One side of a part: the even numbers from one to another (« pairs 2–30 »).
  ///
  /// In fr, this message translates to:
  /// **'pairs {from}–{to}'**
  String streetPartEvenRange(int from, int to);

  /// One side of a part holding a single odd number (« Impair 7 »).
  ///
  /// In fr, this message translates to:
  /// **'impair {number}'**
  String streetPartOddOne(int number);

  /// One side of a part holding a single even number (« Impairs 7–21 · pair 8 »).
  ///
  /// In fr, this message translates to:
  /// **'pair {number}'**
  String streetPartEvenOne(int number);

  /// A part holding some of each side: the odd side, then the even one (« Impairs 7–21 · pairs 2–30 »).
  ///
  /// In fr, this message translates to:
  /// **'{odd} · {even}'**
  String streetPartBothSides(String odd, String even);

  /// Title of the screen choosing the part of a street a secteur holds (PLAN §5.15), and label of its row in edit mode.
  ///
  /// In fr, this message translates to:
  /// **'Partie de la rue'**
  String get streetPartTitle;

  /// Tooltip of ✕ on « Partie de la rue »: leaves with nothing changed.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get streetPartClose;

  /// Under « Partie de la rue »: the street and its lowest and highest numbers.
  ///
  /// In fr, this message translates to:
  /// **'{name} · n° {lowest} à {highest}'**
  String streetPartSubtitle(String name, int lowest, int highest);

  /// Screen-reader name of « Les deux | Impairs | Pairs » on « Partie de la rue ».
  ///
  /// In fr, this message translates to:
  /// **'Côté'**
  String get streetPartSides;

  /// Side choice of « Partie de la rue »: both sides, the two marks cutting both at once.
  ///
  /// In fr, this message translates to:
  /// **'Les deux'**
  String get streetPartSideBoth;

  /// Side choice of « Partie de la rue »: the odd side, with its own two marks.
  ///
  /// In fr, this message translates to:
  /// **'Impairs'**
  String get streetPartSideOdd;

  /// Side choice of « Partie de la rue »: the even side, with its own two marks.
  ///
  /// In fr, this message translates to:
  /// **'Pairs'**
  String get streetPartSideEven;

  /// Under the part on « Partie de la rue »: how many numbers of the street it keeps.
  ///
  /// In fr, this message translates to:
  /// **'{kept, plural, =0{Aucun numéro gardé sur {total}} =1{1 numéro gardé sur {total}} other{{kept} numéros gardés sur {total}}}'**
  String streetPartKept(int kept, int total);

  /// Quick button of « Partie de la rue » on « Les deux »: keep every number.
  ///
  /// In fr, this message translates to:
  /// **'Toute la rue'**
  String get streetPartWholeAction;

  /// Quick button of « Partie de la rue » on « Les deux »: keep no number.
  ///
  /// In fr, this message translates to:
  /// **'Rien'**
  String get streetPartNothingAction;

  /// Quick button of « Partie de la rue » on « Impairs »: keep every odd number.
  ///
  /// In fr, this message translates to:
  /// **'Tous les impairs'**
  String get streetPartAllOdd;

  /// Quick button of « Partie de la rue » on « Impairs »: keep no odd number.
  ///
  /// In fr, this message translates to:
  /// **'Aucun impair'**
  String get streetPartNoOdd;

  /// Quick button of « Partie de la rue » on « Pairs »: keep every even number.
  ///
  /// In fr, this message translates to:
  /// **'Tous les pairs'**
  String get streetPartAllEven;

  /// Quick button of « Partie de la rue » on « Pairs »: keep no even number.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pair'**
  String get streetPartNoEven;

  /// Button of « Partie de la rue »: gives back the part chosen.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get streetPartValidate;

  /// Label of a mark of « Partie de la rue » between two house dots.
  ///
  /// In fr, this message translates to:
  /// **'entre {before} et {after}'**
  String streetPartBetween(int before, int after);

  /// Label of a mark of « Partie de la rue » before the first house dot along the road.
  ///
  /// In fr, this message translates to:
  /// **'avant le {number}'**
  String streetPartBefore(int number);

  /// Label of a mark of « Partie de la rue » after the last house dot along the road.
  ///
  /// In fr, this message translates to:
  /// **'après le {number}'**
  String streetPartAfter(int number);

  /// Screen-reader name of the first mark of « Partie de la rue »; swiping up or down moves it.
  ///
  /// In fr, this message translates to:
  /// **'Première marque, {place}'**
  String streetPartFirstMark(String place);

  /// Screen-reader name of the last mark of « Partie de la rue »; swiping up or down moves it.
  ///
  /// In fr, this message translates to:
  /// **'Dernière marque, {place}'**
  String streetPartLastMark(String place);

  /// Screen-reader name of the map of « Partie de la rue ».
  ///
  /// In fr, this message translates to:
  /// **'Carte de la rue'**
  String get streetPartMap;

  /// Label of the first bound of « Partie de la rue » for a street without positions.
  ///
  /// In fr, this message translates to:
  /// **'Du n°'**
  String get streetPartFrom;

  /// Label of the last bound of « Partie de la rue » for a street without positions.
  ///
  /// In fr, this message translates to:
  /// **'Au n°'**
  String get streetPartTo;

  /// Screen-reader name of the « Partie de la rue » row in edit mode, and of the part link under a ticked street of « Ajouter des rues ».
  ///
  /// In fr, this message translates to:
  /// **'Partie de la rue : {part}'**
  String streetPartRowSemantics(String part);

  /// Title of the question before a new part sends numbers with marks to the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Changer la partie de la rue ?'**
  String get streetPartConfirmTitle;

  /// Body of the question before a new part sends numbers with marks to the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 numéro a des marques. Il part avec elles à la Corbeille.} other{{count} numéros ont des marques. Ils partent avec elles à la Corbeille.}}'**
  String streetPartConfirmBody(int count);

  /// Confirm button of the question before a new part sends numbers with marks to the Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get streetPartConfirmOk;

  /// Snackbar in edit mode, or on « Ajouter des rues », when « Partie de la rue » needs the street's numbers from the BAN and the phone is offline.
  ///
  /// In fr, this message translates to:
  /// **'Connexion nécessaire pour lire les numéros de la rue.'**
  String get streetPartNoNetwork;

  /// Snackbar in edit mode, or on « Ajouter des rues », when the BAN did not give the street's numbers for « Partie de la rue ».
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lire les numéros de la rue pour l\'instant. Réessayez plus tard.'**
  String get streetPartUnavailable;

  /// Amber warning above « Valider » on « Partie de la rue » (PLAN §5.15): one number of the part is also in another secteur's. Never blocks.
  ///
  /// In fr, this message translates to:
  /// **'Le {number} est aussi dans le secteur {sector}{centre}.'**
  String streetPartSharedOne(String number, int sector, String centre);

  /// Amber warning on « Partie de la rue »: two to five numbers of the part are also in another secteur's (« Le 19 et le 21 sont aussi dans le secteur 12 (CS Villefranche). »).
  ///
  /// In fr, this message translates to:
  /// **'{numbers} et le {last} sont aussi dans le secteur {sector}{centre}.'**
  String streetPartSharedSome(
    String numbers,
    String last,
    int sector,
    String centre,
  );

  /// Amber warning on « Partie de la rue »: more than five numbers of the part are also in another secteur's.
  ///
  /// In fr, this message translates to:
  /// **'{count} numéros sont aussi dans le secteur {sector}{centre}.'**
  String streetPartSharedMany(int count, int sector, String centre);

  /// The first number named by the amber warning of « Partie de la rue » (« Le 19 »).
  ///
  /// In fr, this message translates to:
  /// **'Le {number}'**
  String streetPartSharedFirst(String number);

  /// A number between the first and the last named by the amber warning (« Le 19, le 21 et le 23 »).
  ///
  /// In fr, this message translates to:
  /// **', le {number}'**
  String streetPartSharedNext(String number);

  /// After « secteur 12 »: the other secteur's centre, said only when it is not this secteur's.
  ///
  /// In fr, this message translates to:
  /// **' ({centre})'**
  String streetPartSharedCentre(String centre);

  /// Label of another secteur's stretch, hatched on the map of « Partie de la rue ».
  ///
  /// In fr, this message translates to:
  /// **'Secteur {sector}'**
  String otherSectorLabel(int sector);

  /// Line under a street to add that another secteur holds (PLAN §5.15): « Secteur 12 : impairs 19–41 ».
  ///
  /// In fr, this message translates to:
  /// **'Secteur {sector}{centre} : {part}'**
  String otherSectorPart(int sector, String centre, String part);

  /// Red line under the name of a street of Accueil's list whose data cannot be read (PLAN §5.16, #149).
  ///
  /// In fr, this message translates to:
  /// **'Illisible'**
  String get unreadableStreetLabel;

  /// Accueil's row, and the title of its sheet, for a street whose data cannot be read, its name neither (#149).
  ///
  /// In fr, this message translates to:
  /// **'Rue illisible'**
  String get unreadableStreetNoName;

  /// What screen readers say for the row of an unreadable street whose name reads (#149).
  ///
  /// In fr, this message translates to:
  /// **'{name}, illisible'**
  String unreadableStreetSemantics(String name);

  /// Sheet of an unreadable street (PLAN §5.16, StreetUnreadableSheet mockup): why it shows so.
  ///
  /// In fr, this message translates to:
  /// **'Cette rue ne peut pas être lue : ses données sont abîmées. Elle n\'apparaît ni sur la carte ni dans les totaux.'**
  String get unreadableStreetBody;

  /// Sheet of an unreadable street: what can be done about it.
  ///
  /// In fr, this message translates to:
  /// **'Un administrateur peut la supprimer, puis l\'ajouter de nouveau.'**
  String get unreadableStreetAdminHint;

  /// Under « Supprimer la rue » in the sheet of an unreadable street, which only admins see.
  ///
  /// In fr, this message translates to:
  /// **'Administrateurs seulement'**
  String get unreadableStreetAdminsOnly;

  /// Check box of « Retirer Léa ? », ticked by default: removing also draws a new join code (#148, PLAN §5.16).
  ///
  /// In fr, this message translates to:
  /// **'Changer aussi le code'**
  String get teamRemoveRenewCode;

  /// Line under « Changer aussi le code » in « Retirer Léa ? ».
  ///
  /// In fr, this message translates to:
  /// **'{name} connaît le code actuel.'**
  String teamRemoveRenewCodeHint(String name);

  /// Snackbar when an admin's « Rejoindre » is refused: a member holds the same name there, case and accents ignored (#148).
  ///
  /// In fr, this message translates to:
  /// **'Ce prénom est déjà pris dans ce secteur. Changez-le dans Paramètres pour rejoindre.'**
  String get teamNameTaken;

  /// Alert of « Rejoindre un secteur » when the name is held by a member of the sector (#148, JoinNameTaken mockup).
  ///
  /// In fr, this message translates to:
  /// **'« {name} » est déjà pris dans ce secteur. Choisissez le nom que l\'équipe verra ici.'**
  String joinNameTaken(String name);

  /// Label of the field for the name to go by in the sector joined, once the prénom was taken there (#148).
  ///
  /// In fr, this message translates to:
  /// **'Votre nom dans ce secteur'**
  String get joinSectorNameLabel;

  /// Line under « Votre nom dans ce secteur »: the prénom stays elsewhere (#148).
  ///
  /// In fr, this message translates to:
  /// **'Vos autres secteurs gardent « {name} ».'**
  String joinOtherSectorsKeep(String name);

  /// Subtitle of the sector card once its name was taken (JoinNameTaken mockup).
  ///
  /// In fr, this message translates to:
  /// **'Code {code}'**
  String joinPreviewCode(String code);

  /// Section header of Paramètres listing the name the member goes by in each sector, shown when one differs from the prénom (#148, PLAN §5.16).
  ///
  /// In fr, this message translates to:
  /// **'Vos noms par secteur'**
  String get settingsSectorNames;

  /// Alert of « Votre prénom » for each sector where the new prénom is taken (#148, SettingsNameTaken mockup).
  ///
  /// In fr, this message translates to:
  /// **'« {name} » est déjà pris dans le secteur {number} : vous y gardez « {kept} ».'**
  String nameKeptIn(String name, String number, String kept);

  /// Last sentence of the alert of « Votre prénom » when the new prénom is taken in some sectors (#148).
  ///
  /// In fr, this message translates to:
  /// **'Il est enregistré partout ailleurs.'**
  String get nameKeptElsewhere;

  /// Label of the field for the name kept in one sector, under the alert of « Votre prénom » (#148).
  ///
  /// In fr, this message translates to:
  /// **'Votre nom dans le secteur {number}'**
  String nameSectorFieldLabel(String number);

  /// Under « Votre nom dans le secteur 49 » when the name typed is taken there too (#148).
  ///
  /// In fr, this message translates to:
  /// **'« {name} » est déjà pris dans le secteur {number}.'**
  String nameTakenThere(String name, String number);

  /// Under « Votre prénom » when the name cannot be checked in the sectors for lack of network (#148).
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessayez une fois connecté.'**
  String get nameOffline;

  /// Title of « À repasser » (#82, ComeBackList mockup) and of its row on Accueil (HomeComeBack mockup): every house, door and building of the secteur to come back to.
  ///
  /// In fr, this message translates to:
  /// **'À repasser ({count})'**
  String comeBacksTitle(int count);

  /// What a screen reader says for the row « ↻ À repasser (5) › » of Accueil.
  ///
  /// In fr, this message translates to:
  /// **'À repasser, {count, plural, one{1 maison} other{{count} maisons}}'**
  String comeBacksRowSemantics(int count);

  /// Under « À repasser (5) » on Accueil: the earliest « repasser » with a day from today on, its time in lower case (« Prochain : aujourd'hui vers 19 h »).
  ///
  /// In fr, this message translates to:
  /// **'Prochain : {when}'**
  String comeBacksNext(String when);

  /// Under the title of « À repasser », after a bell: what the bell on a row means (this phone will ring for it).
  ///
  /// In fr, this message translates to:
  /// **'vous recevrez un rappel'**
  String get comeBacksRingLegend;

  /// Last group of « À repasser » (shown in capitals): the « repasser » without a day, and those whose day is gone.
  ///
  /// In fr, this message translates to:
  /// **'À tout moment'**
  String get comeBacksAnyTime;

  /// A group of « À repasser » after tomorrow (shown in capitals, « SAMEDI 24 OCT. »).
  ///
  /// In fr, this message translates to:
  /// **'{day}'**
  String comeBacksDay(DateTime day);

  /// Under the list of « À repasser ».
  ///
  /// In fr, this message translates to:
  /// **'Touchez une maison pour la voir dans sa rue.'**
  String get comeBacksFooter;

  /// « À repasser » once every « repasser » of the secteur is gone (marked or cleared while the list showed).
  ///
  /// In fr, this message translates to:
  /// **'Plus aucune maison à repasser.'**
  String get comeBacksNone;

  /// The address of a house of « À repasser » and of a reminder (« 12 Rue Nationale »).
  ///
  /// In fr, this message translates to:
  /// **'{number} {street}'**
  String comeBackAddress(String number, String street);

  /// The address of a door of a building in « À repasser » and in a reminder (« Porte 51 · 8 Rue Pasteur »).
  ///
  /// In fr, this message translates to:
  /// **'Porte {door} · {number} {street}'**
  String comeBackDoorAddress(String door, String number, String street);

  /// Under a row of « À repasser »: the member on this phone set it.
  ///
  /// In fr, this message translates to:
  /// **'par vous'**
  String get comeBackByMe;

  /// Under a row of « À repasser »: a teammate set it (« par Léa »).
  ///
  /// In fr, this message translates to:
  /// **'par {name}'**
  String comeBackByMember(String name);

  /// Under a row of « À repasser » with a day but no hour (« par vous · pas d'heure »).
  ///
  /// In fr, this message translates to:
  /// **'pas d\'heure'**
  String get comeBackNoHourDetail;

  /// Two details of a row of « À repasser » side by side (« par vous · pas d'heure », « C'était hier vers 18 h · par Léa »).
  ///
  /// In fr, this message translates to:
  /// **'{first} · {second}'**
  String comeBackDetails(String first, String second);

  /// What a screen reader says for a row of « À repasser »: its time and its address (« Aujourd'hui vers 19 h, 12 Rue Nationale »), or its address and its past time (« 5 Rue Pasteur, c'était hier vers 18 h »).
  ///
  /// In fr, this message translates to:
  /// **'{first}, {second}'**
  String comeBackRowSemantics(String first, String second);

  /// A row of « À repasser » read aloud when this phone will ring for it (the bell).
  ///
  /// In fr, this message translates to:
  /// **'{row}, rappel prévu'**
  String comeBackRowRings(String row);

  /// The pill at the bottom of the street opened from « À repasser » or a reminder, until the first tap (StreetRing mockup): « N° 12 · repasser aujourd'hui vers 19 h ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} · repasser {when}'**
  String comeBackRingHint(String number, String when);

  /// The same pill when the day is gone: « N° 5 · c'était hier vers 18 h ».
  ///
  /// In fr, this message translates to:
  /// **'N° {number} · {when}'**
  String comeBackRingHintPast(String number, String when);

  /// The same pill when no day was set.
  ///
  /// In fr, this message translates to:
  /// **'N° {number} · à repasser'**
  String comeBackRingHintAnyTime(String number);

  /// Section of Paramètres (shown in capitals) with the reminders to come back (#82, SettingsReminders mockup).
  ///
  /// In fr, this message translates to:
  /// **'Rappels'**
  String get settingsReminders;

  /// The switch of « RAPPELS » in Paramètres: local notifications for the « repasser » this member set.
  ///
  /// In fr, this message translates to:
  /// **'Rappels pour repasser'**
  String get settingsRemindersSwitch;

  /// Under « Rappels pour repasser »: when they ring, and only for the member's own « repasser ».
  ///
  /// In fr, this message translates to:
  /// **'15 min avant l\'heure ; à 9 h quand il n\'y a pas d\'heure. Seulement les vôtres.'**
  String get settingsRemindersHelp;

  /// Under « Rappels pour repasser », in red, when Android refuses the app's notifications.
  ///
  /// In fr, this message translates to:
  /// **'Bloqués par Android'**
  String get settingsRemindersBlocked;

  /// Button beside « Bloqués par Android »: opens Android's notification settings of the app.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsRemindersOpenSettings;

  /// The name of the app's notification channel, in Android's notification settings.
  ///
  /// In fr, this message translates to:
  /// **'Rappels pour repasser'**
  String get reminderChannelName;

  /// The description of the app's notification channel, in Android's notification settings.
  ///
  /// In fr, this message translates to:
  /// **'Les maisons où repasser : 15 min avant l\'heure, ou à 9 h le jour dit.'**
  String get reminderChannelDescription;

  /// Title of the notification 15 min before the hour of a « repasser » (ComeBackNotify mockup); its text is the address.
  ///
  /// In fr, this message translates to:
  /// **'Repasser vers {hour} h'**
  String reminderAtHour(int hour);

  /// Title of the notification at 9 h for the « repasser » of the day without an hour (ComeBackNotify mockup); its text is their addresses, one a line.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 maison à repasser aujourd\'hui} other{{count} maisons à repasser aujourd\'hui}}'**
  String reminderOfDay(int count);

  /// Section of Paramètres (shown in capitals), only on the phone holding the global « admins » permission (PLAN §5.23, SettingsSuper mockup). Nothing else reveals the role.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get settingsAdministration;

  /// The row of « ADMINISTRATION » in Paramètres: opens the Administrateurs screen. Its value is the number of the other administrators, once listed.
  ///
  /// In fr, this message translates to:
  /// **'Administrateurs'**
  String get settingsAdmins;

  /// Under the title of the Administrateurs screen (Admins mockup).
  ///
  /// In fr, this message translates to:
  /// **'Ils gèrent les centres de secours qui leur sont confiés.'**
  String get adminsSubtitle;

  /// The super admin's own row in Administrateurs.
  ///
  /// In fr, this message translates to:
  /// **'{name} (vous)'**
  String adminsYou(String name);

  /// The name of an administrator added in the Firebase console without one (PLAN §5.23).
  ///
  /// In fr, this message translates to:
  /// **'Sans nom'**
  String get adminsNoName;

  /// Joins the parts under an administrator's name: « Super administrateur · CS Villefranche : tout ».
  ///
  /// In fr, this message translates to:
  /// **'{first} · {next}'**
  String adminsJoin(String first, String next);

  /// Joins the permissions of one CS: « Campagne, Rues ».
  ///
  /// In fr, this message translates to:
  /// **'{first}, {next}'**
  String adminsComma(String first, String next);

  /// One CS of an administrator holding the four permissions there.
  ///
  /// In fr, this message translates to:
  /// **'{centre} : tout'**
  String adminsCentreAll(String centre);

  /// One CS of an administrator and the permissions held there.
  ///
  /// In fr, this message translates to:
  /// **'{centre} : {permissions}'**
  String adminsCentrePermissions(String centre, String permissions);

  /// Under an administrator holding no permission in any CS.
  ///
  /// In fr, this message translates to:
  /// **'aucune permission'**
  String get adminsNoPermission;

  /// The button under the list of Administrateurs (with a + icon): opens « Nouvel administrateur ».
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un administrateur'**
  String get adminsAdd;

  /// Screen-reader name and tooltip of the ⋮ of an administrator's row.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'actions pour {name}'**
  String adminsOptions(String name);

  /// Item of the ⋮ of an administrator: opens the form with their name and CS.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get adminsChange;

  /// Item of the ⋮ of an administrator (never on the super admin's own row): asks, then removes them.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get adminsRemove;

  /// Title of the confirmation of « Retirer » (AdminRemove mockup).
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} ?'**
  String adminsRemoveTitle(String name);

  /// Body of « Retirer Léa ? »: the CS they lose, joined with « ni ». Worded so it needs no « il » / « elle ».
  ///
  /// In fr, this message translates to:
  /// **'{name} ne pourra plus gérer {centres}, mais restera membre de ses secteurs.'**
  String adminsRemoveBody(String name, String centres);

  /// Body of « Retirer Léa ? » for an administrator holding no CS.
  ///
  /// In fr, this message translates to:
  /// **'{name} perdra son accès d\'administration, mais restera membre de ses secteurs.'**
  String adminsRemoveBodyNoCentre(String name);

  /// Muted line under the body of « Retirer Léa ? » (AdminRemove mockup).
  ///
  /// In fr, this message translates to:
  /// **'Effet immédiat, même sur son téléphone hors ligne dès qu\'il se reconnecte.'**
  String get adminsRemoveAside;

  /// Joins the last CS to the others in « … ne pourra plus gérer CS Villefranche ni CS Gleizé ».
  ///
  /// In fr, this message translates to:
  /// **'{first} ni {last}'**
  String adminsNi(String first, String last);

  /// Administrateurs, or a message of its form, when the server refused because the phone no longer holds the global « admins ».
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'êtes plus super administrateur.'**
  String get adminsRefused;

  /// Under the form or in a snackbar when adding, changing or removing an administrator found no network: nothing was sent.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau : rien n\'a changé. Réessayez une fois connecté.'**
  String get adminsNoNetwork;

  /// Under « Nouvel administrateur » when the identifier is already an administrator's (the super admin's own included).
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil est déjà administrateur.'**
  String get adminsAlreadyAdmin;

  /// Under the form of « Modifier » when the administrator was removed meanwhile.
  ///
  /// In fr, this message translates to:
  /// **'Cet administrateur a été retiré entre-temps.'**
  String get adminsGone;

  /// When the app refuses to change or remove a document holding a global permission (never offered by the screen).
  ///
  /// In fr, this message translates to:
  /// **'Ce compte ne se change que dans la console Firebase.'**
  String get adminsConsoleOnly;

  /// The « campaign » permission (PLAN §5.23).
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get permissionCampaign;

  /// The « sectors » permission (PLAN §5.23).
  ///
  /// In fr, this message translates to:
  /// **'Secteurs'**
  String get permissionSectors;

  /// The « teams » permission (PLAN §5.23).
  ///
  /// In fr, this message translates to:
  /// **'Équipes'**
  String get permissionTeams;

  /// The « streets » permission (PLAN §5.23).
  ///
  /// In fr, this message translates to:
  /// **'Rues'**
  String get permissionStreets;

  /// Under « Campagne » in the administrator form (AdminEdit mockup).
  ///
  /// In fr, this message translates to:
  /// **'terminer, démarrer l\'année'**
  String get permissionCampaignHint;

  /// Under « Secteurs » in the administrator form.
  ///
  /// In fr, this message translates to:
  /// **'créer, supprimer, nouveau code'**
  String get permissionSectorsHint;

  /// Under « Équipes » in the administrator form.
  ///
  /// In fr, this message translates to:
  /// **'demandes, retirer, rejoindre sans code'**
  String get permissionTeamsHint;

  /// Under « Rues » in the administrator form.
  ///
  /// In fr, this message translates to:
  /// **'couverture, hors CS, déplacer'**
  String get permissionStreetsHint;

  /// Title of the form of « + Ajouter un administrateur » (AdminEdit mockup); « Modifier » shows the name instead.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel administrateur'**
  String get adminFormNewTitle;

  /// Under the title of the administrator form.
  ///
  /// In fr, this message translates to:
  /// **'Il ne gère que les centres cochés.'**
  String get adminFormSubtitle;

  /// Label of the identifier field of the administrator form, and of the identifier shown by « Modifier ».
  ///
  /// In fr, this message translates to:
  /// **'Identifiant de son appareil'**
  String get adminFormIdentifier;

  /// Under the identifier field: where the future administrator reads it.
  ///
  /// In fr, this message translates to:
  /// **'Sur son téléphone : Paramètres → Identifiant de l\'appareil.'**
  String get adminFormIdentifierHelp;

  /// After the help, once the identifier has the right shape; {lastFour} is shown in bold.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez ensemble les 4 derniers caractères : {lastFour}.'**
  String adminFormCheckLastFour(String lastFour);

  /// Under the identifier field when the text pasted cannot be an identifier.
  ///
  /// In fr, this message translates to:
  /// **'Ce n\'est pas un identifiant : copiez-le depuis Paramètres, sur son téléphone.'**
  String get adminFormMalformed;

  /// Screen-reader name and tooltip of the copy button of the identifier, in « Modifier ».
  ///
  /// In fr, this message translates to:
  /// **'Copier son identifiant'**
  String get adminFormCopyIdentifier;

  /// Label of the name field of the administrator form.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get adminFormName;

  /// Under the name field when it is too long.
  ///
  /// In fr, this message translates to:
  /// **'Nom limité à {max} caractères.'**
  String adminFormNameTooLong(int max);

  /// The checkbox at the right of a CS header in the administrator form: ticks or unticks its four permissions.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get adminFormAll;

  /// Screen-reader name of « Tout » of one CS.
  ///
  /// In fr, this message translates to:
  /// **'Tout pour {centre}'**
  String adminFormAllSemantics(String centre);

  /// The link under the CS of the administrator form (with a + icon): lists the CS not in the form yet.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un centre de secours'**
  String get adminFormAddCentre;

  /// The main button of « Nouvel administrateur » once a name is typed.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter {name}'**
  String adminFormAdd(String name);

  /// The main button of « Nouvel administrateur » before a name is typed (off).
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get adminFormAddNoName;

  /// The main button of the form of « Modifier ».
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get adminFormSave;

  /// Header of a centre de secours in « Tous les secteurs » (AllTournees mockup), shown in capitals: « CS VILLEFRANCHE · 2026 ». It opens the CS page.
  ///
  /// In fr, this message translates to:
  /// **'{centre} · {year}'**
  String allSectorsCentre(String centre, int year);

  /// Header of a centre de secours in « Tous les secteurs » once its year is ended, shown in capitals: « CS ANSE · 2025 · TERMINÉE ».
  ///
  /// In fr, this message translates to:
  /// **'{centre} · {year} · terminée'**
  String allSectorsCentreEnded(String centre, int year);

  /// Right of each centre's header in « Tous les secteurs », with ›: opens the CS page.
  ///
  /// In fr, this message translates to:
  /// **'Gérer le CS'**
  String get allSectorsCentreManage;

  /// Screen-reader name of a centre's header in « Tous les secteurs ».
  ///
  /// In fr, this message translates to:
  /// **'{centre}, campagne {year}, gérer le centre'**
  String allSectorsCentreSemantics(String centre, int year);

  /// Screen-reader name of a centre's header in « Tous les secteurs » once its year is ended.
  ///
  /// In fr, this message translates to:
  /// **'{centre}, campagne {year} terminée, gérer le centre'**
  String allSectorsCentreEndedSemantics(String centre, int year);

  /// Under the name of the centre on the CS page (Centre mockup).
  ///
  /// In fr, this message translates to:
  /// **'Centre de secours · {count, plural, =0{aucun secteur} =1{1 secteur} other{{count} secteurs}}'**
  String centreSubtitle(int count);

  /// Header of the CAMPAGNE card of the CS page (shown in capitals).
  ///
  /// In fr, this message translates to:
  /// **'Campagne'**
  String get centreCampaignHeader;

  /// State of the year on the CAMPAGNE card while it runs, after a green dot.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get centreRunning;

  /// State of the year on the CAMPAGNE card once ended, after a grey square.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get centreEnded;

  /// Start of the line of the CAMPAGNE card while the year runs: « 14 tournées validées » (followed by centreRoundsIn).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune tournée validée} =1{1 tournée validée} other{{count} tournées validées}}'**
  String centreRounds(int count);

  /// The line of the CAMPAGNE card while the year runs: « 14 tournées validées dans les 3 secteurs. ».
  ///
  /// In fr, this message translates to:
  /// **'{rounds} dans {count, plural, =1{le secteur} other{les {count} secteurs}}.'**
  String centreRoundsIn(String rounds, int count);

  /// On the CAMPAGNE card once the year is ended (CentreEnded mockup): who ended it and when.
  ///
  /// In fr, this message translates to:
  /// **'Par {name}, le {day}'**
  String centreEndedBy(String name, DateTime day);

  /// On the CAMPAGNE card once the year is ended, when the app does not know who ended it.
  ///
  /// In fr, this message translates to:
  /// **'Le {day}'**
  String centreEndedOn(DateTime day);

  /// On the CAMPAGNE card once the year is ended.
  ///
  /// In fr, this message translates to:
  /// **'Plus aucune maison ne peut être marquée.'**
  String get centreEndedFrozen;

  /// On the CAMPAGNE card once the year is ended, after centreEndedFrozen.
  ///
  /// In fr, this message translates to:
  /// **'Préparez les secteurs pour {year} (rues, parties, immeubles), puis démarrez : tout sera repris.'**
  String centreEndedPrepare(int year);

  /// Button of the CAMPAGNE card while the year runs (admins with « Campagne »).
  ///
  /// In fr, this message translates to:
  /// **'Terminer {year}'**
  String centreEnd(int year);

  /// Button of the CAMPAGNE card once the year is ended (admins with « Campagne »): starts the next year.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer {year}'**
  String centreStart(int year);

  /// Text button under « Démarrer » once the year is ended (admins with « Campagne »): undoes « Terminer ».
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir {year}'**
  String centreReopen(int year);

  /// Title of the confirmation of « Terminer 2026 » (CentreEnd mockup).
  ///
  /// In fr, this message translates to:
  /// **'Terminer {year} ?'**
  String centreEndTitle(int year);

  /// First paragraph of « Terminer 2026 ? ».
  ///
  /// In fr, this message translates to:
  /// **'Dans {count, plural, =1{le secteur} other{les {count} secteurs}} du {centre}, plus personne ne pourra marquer de maison ni valider de tournée.'**
  String centreEndFrozen(int count, String centre);

  /// Second paragraph of « Terminer 2026 ? ».
  ///
  /// In fr, this message translates to:
  /// **'Une tournée en cours ou pas encore envoyée sera refusée : prévenez les équipes avant.'**
  String get centreEndRefused;

  /// Third paragraph of « Terminer 2026 ? ».
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez encore modifier les rues, les parties et les secteurs.'**
  String get centreEndSetupOpen;

  /// Confirm button of « Terminer 2026 ? ».
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get centreEndConfirm;

  /// Title of the confirmation of « Démarrer 2027 » (CentreStart mockup).
  ///
  /// In fr, this message translates to:
  /// **'Démarrer {year} ?'**
  String centreStartTitle(int year);

  /// Header of what « Démarrer 2027 ? » carries over from the year left.
  ///
  /// In fr, this message translates to:
  /// **'Repris de {year}'**
  String centreStartKept(int year);

  /// A line of « Repris de 2026 », after ✓.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 secteur, ses membres et son code} other{{count} secteurs, leurs membres et leurs codes}}'**
  String centreStartKeptSectors(int count);

  /// Start of the line « 98 rues, 2 412 numéros, 14 immeubles » of « Repris de 2026 ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune rue} =1{1 rue} other{{count} rues}}'**
  String centreStartStreets(int count);

  /// Middle of the line « 98 rues, 2 412 numéros, 14 immeubles ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun numéro} =1{1 numéro} other{{count} numéros}}'**
  String centreStartNumbers(int count);

  /// End of the line « 98 rues, 2 412 numéros, 14 immeubles ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun immeuble} =1{1 immeuble} other{{count} immeubles}}'**
  String centreStartBuildings(int count);

  /// The line « 98 rues, 2 412 numéros, 14 immeubles » of « Repris de 2026 », after ✓, shown with a capital first letter.
  ///
  /// In fr, this message translates to:
  /// **'{streets}, {numbers}, {buildings}'**
  String centreStartSetup(String streets, String numbers, String buildings);

  /// Header of what « Démarrer 2027 ? » starts again.
  ///
  /// In fr, this message translates to:
  /// **'Remis à zéro'**
  String get centreStartReset;

  /// The line of « Remis à zéro », after ○.
  ///
  /// In fr, this message translates to:
  /// **'les maisons, les portes, les calendriers'**
  String get centreStartResetWhat;

  /// In « Démarrer 2027 ? »: the year left is not shown any more.
  ///
  /// In fr, this message translates to:
  /// **'Les marques de {year} ne seront plus visibles dans l\'application.'**
  String centreStartHidden(int year);

  /// Last line of « Démarrer 2027 ? », after a wifi icon.
  ///
  /// In fr, this message translates to:
  /// **'Connexion internet nécessaire.'**
  String get centreStartNetwork;

  /// Confirm button of « Démarrer 2027 ? ».
  ///
  /// In fr, this message translates to:
  /// **'Démarrer'**
  String get centreStartConfirm;

  /// Header of the secteurs of the CS page (shown in capitals).
  ///
  /// In fr, this message translates to:
  /// **'Secteurs ({count})'**
  String centreSectors(int count);

  /// A secteur of the CS page.
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number}'**
  String centreSectorTitle(int number);

  /// The streets of a secteur of the CS page, after its members: « 5 membres · 38 rues ».
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucune rue} =1{1 rue} other{{count} rues}}'**
  String centreSectorStreets(int count);

  /// Under a secteur of the CS page: « 5 membres · 38 rues ».
  ///
  /// In fr, this message translates to:
  /// **'{members} · {streets}'**
  String centreSectorDetails(String members, String streets);

  /// Last row of the secteurs of the CS page (admins with « Secteurs »): opens « Nouveau secteur » with this centre picked.
  ///
  /// In fr, this message translates to:
  /// **'+ Nouveau secteur'**
  String get centreNewSector;

  /// The CS page when the server cannot be reached; « Réessayer » under it.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau : le centre de secours ne peut pas être affiché.'**
  String get centreOffline;

  /// Under the CAMPAGNE card when « Terminer », « Démarrer » or « Rouvrir » could not reach the server: what was done stays done, trying again finishes it.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau. Réessayez une fois connecté.'**
  String get centreFailedNoNetwork;

  /// Under the CAMPAGNE card when the server refused « Terminer », « Démarrer » or « Rouvrir ».
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez plus la permission « Campagne » dans ce centre.'**
  String get centreFailedNotAllowed;

  /// Under the CAMPAGNE card when the year moved meanwhile (another admin): the page shows it as it is now.
  ///
  /// In fr, this message translates to:
  /// **'La campagne a changé entre-temps : la page est à jour.'**
  String get centreFailedChanged;

  /// Accueil, in place of « Commencer une tournée », once the centre de secours ended the year (RunEnded mockup).
  ///
  /// In fr, this message translates to:
  /// **'Campagne {year} terminée'**
  String homeCampaignEndedTitle(int year);

  /// Under « Campagne 2026 terminée » on Accueil.
  ///
  /// In fr, this message translates to:
  /// **'Merci ! Les maisons ne peuvent plus être marquées. La prochaine campagne démarrera plus tard.'**
  String get homeCampaignEndedBody;

  /// Snackbar of a tap on a house or a door once the centre de secours ended the year.
  ///
  /// In fr, this message translates to:
  /// **'Campagne {year} terminée : les maisons ne peuvent plus être marquées.'**
  String markingCampaignEnded(int year);

  /// Snackbar, once, when the phone follows the open secteur to the new year (RunNewYear mockup).
  ///
  /// In fr, this message translates to:
  /// **'La campagne {year} a commencé.'**
  String campaignStarted(int year);

  /// Title of the Couverture of a CS (Couverture mockup), pushed from COUVERTURE on the CS page.
  ///
  /// In fr, this message translates to:
  /// **'Couverture'**
  String get coverageTitle;

  /// Under « Couverture »: the CS and its year.
  ///
  /// In fr, this message translates to:
  /// **'{centre} · campagne {year}'**
  String coverageSubtitle(String centre, int year);

  /// Start of a commune's card: its streets counted (412 rues).
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune rue} =1{1 rue} other{{count} rues}}'**
  String coverageStreets(int count);

  /// On a commune's card: the streets a secteur holds, all or part.
  ///
  /// In fr, this message translates to:
  /// **'{count} dans un secteur'**
  String coverageInSector(int count);

  /// On a commune's card: the streets set aside in no secteur.
  ///
  /// In fr, this message translates to:
  /// **'{count} hors CS'**
  String coverageOutsideCount(int count);

  /// Two facts side by side (« 412 rues · 393 dans un secteur »).
  ///
  /// In fr, this message translates to:
  /// **'{first} · {second}'**
  String coverageLine(String first, String second);

  /// Header of the gaps of the Couverture (shown in capitals, after an amber « ! »).
  ///
  /// In fr, this message translates to:
  /// **'Sans secteur ({count})'**
  String coverageGapsHeader(int count);

  /// Header of the overlaps of the Couverture (shown in capitals, after an amber « ! »).
  ///
  /// In fr, this message translates to:
  /// **'Chevauchements ({count})'**
  String coverageOverlapsHeader(int count);

  /// How many numbers a gap holds.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 numéro} other{{count} numéros}}'**
  String coverageNumbers(int count);

  /// Under a gap no secteur holds any number of.
  ///
  /// In fr, this message translates to:
  /// **'Toute la rue · {numbers}'**
  String coverageWholeStreet(String numbers);

  /// Odd numbers from first to last, of a gap or an overlap.
  ///
  /// In fr, this message translates to:
  /// **'Impairs {first}–{last}'**
  String coverageSpanOdd(String first, String last);

  /// Even numbers from first to last.
  ///
  /// In fr, this message translates to:
  /// **'Pairs {first}–{last}'**
  String coverageSpanEven(String first, String last);

  /// Numbers of both sides from first to last.
  ///
  /// In fr, this message translates to:
  /// **'N° {first}–{last}'**
  String coverageSpanBoth(String first, String last);

  /// One number alone, of a gap or an overlap.
  ///
  /// In fr, this message translates to:
  /// **'N° {number}'**
  String coverageSpanOne(String number);

  /// Under the first three gaps: shows the others.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Voir l\'autre} other{Voir les {count} autres}}'**
  String coverageSeeMore(int count);

  /// Screen-reader name of the « + ▾ » button of a gap.
  ///
  /// In fr, this message translates to:
  /// **'Que faire de {street}'**
  String coverageGapActions(String street);

  /// Joins the last secteur of an overlap (« Secteur 49 et Secteur 50 »).
  ///
  /// In fr, this message translates to:
  /// **'{first} et {last}'**
  String coverageSectorsAnd(String first, String last);

  /// Row of the Couverture opening the « Hors CS » list.
  ///
  /// In fr, this message translates to:
  /// **'Hors CS ({count})'**
  String coverageOutsideRow(int count);

  /// Under « Hors CS (5) ».
  ///
  /// In fr, this message translates to:
  /// **'Rues mises de côté, plus signalées'**
  String get coverageOutsideRowDetail;

  /// Under the street's name in the sheet of a gap (CoverageGap mockup).
  ///
  /// In fr, this message translates to:
  /// **'Sans secteur · {details}'**
  String coverageGapSheetSubtitle(String details);

  /// Row of the sheet of a gap: set the street aside for the CS.
  ///
  /// In fr, this message translates to:
  /// **'Hors CS'**
  String get coverageSetAside;

  /// Under « Hors CS » in the sheet of a gap.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus la signaler (un autre CS, personne n\'y habite)'**
  String get coverageSetAsideDetail;

  /// The Couverture (or its rows on the CS page) without network.
  ///
  /// In fr, this message translates to:
  /// **'Pas de réseau : la couverture ne peut pas être calculée.'**
  String get coverageOffline;

  /// The Couverture when the BAN fails.
  ///
  /// In fr, this message translates to:
  /// **'La Base Adresse Nationale ne répond pas. Réessayez plus tard.'**
  String get coverageUnavailable;

  /// The Couverture, or a snackbar, when the server refused it: the phone no longer holds « Rues » in the CS.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez plus la permission « Rues » dans ce centre.'**
  String get coverageNotAllowed;

  /// Title of the list of the streets set aside (CoverageOutside mockup).
  ///
  /// In fr, this message translates to:
  /// **'Hors CS'**
  String get coverageOutsideTitle;

  /// Under « Hors CS ».
  ///
  /// In fr, this message translates to:
  /// **'{centre} · plus signalées dans Couverture'**
  String coverageOutsideSubtitle(String centre);

  /// Text at the top of the « Hors CS » list.
  ///
  /// In fr, this message translates to:
  /// **'Ces rues ne comptent plus comme « sans secteur ». Rétablissez-en une pour la signaler à nouveau.'**
  String get coverageOutsideIntro;

  /// The « Hors CS » list when no street is set aside.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rue n\'est hors CS.'**
  String get coverageOutsideNone;

  /// Under a street set aside: its commune, who and when.
  ///
  /// In fr, this message translates to:
  /// **'{commune} · par {name}, le {day}'**
  String coverageOutsideBy(String commune, String name, DateTime day);

  /// Under a street the admin on the phone set aside.
  ///
  /// In fr, this message translates to:
  /// **'{commune} · par vous, le {day}'**
  String coverageOutsideByMe(String commune, DateTime day);

  /// Under a street set aside by an admin whose name is not known.
  ///
  /// In fr, this message translates to:
  /// **'{commune} · le {day}'**
  String coverageOutsideOn(String commune, DateTime day);

  /// Button of a street set aside: counts it « sans secteur » again.
  ///
  /// In fr, this message translates to:
  /// **'Rétablir'**
  String get coverageRestore;

  /// Screen-reader name of « Rétablir ».
  ///
  /// In fr, this message translates to:
  /// **'Rétablir {street}'**
  String coverageRestoreSemantics(String street);

  /// Header of COUVERTURE on the CS page (shown in capitals).
  ///
  /// In fr, this message translates to:
  /// **'Couverture · {communes}'**
  String centreCoverageHeader(String communes);

  /// Header of COUVERTURE on the CS page while the communes are not known.
  ///
  /// In fr, this message translates to:
  /// **'Couverture'**
  String get centreCoverageHeaderAlone;

  /// Row of COUVERTURE on the CS page: the gaps.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rue sans secteur} other{{count} rues sans secteur}}'**
  String centreCoverageGaps(int count);

  /// Row of COUVERTURE on the CS page: the overlaps.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 chevauchement} other{{count} chevauchements}}'**
  String centreCoverageOverlaps(int count);

  /// Under « 2 chevauchements » on the CS page.
  ///
  /// In fr, this message translates to:
  /// **'des numéros dans deux secteurs'**
  String get centreCoverageOverlapsDetail;

  /// Row of COUVERTURE on the CS page with no gap and no overlap, after a ✓.
  ///
  /// In fr, this message translates to:
  /// **'Tout est couvert'**
  String get centreCoverageAllCovered;

  /// Row of COUVERTURE on the CS page while the server and the BAN are asked.
  ///
  /// In fr, this message translates to:
  /// **'Calcul de la couverture…'**
  String get centreCoverageLoading;

  /// Row of the sheet of a gap (CoverageGap mockup): the street goes to that secteur, the numbers no secteur holds.
  ///
  /// In fr, this message translates to:
  /// **'+ Ajouter au secteur {number}'**
  String coverageAddTo(int number);

  /// Row of the sheet of a gap: « Partie de la rue », then the secteur.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une partie…'**
  String get coverageAddPart;

  /// Under « Ajouter une partie… ».
  ///
  /// In fr, this message translates to:
  /// **'Choisir les numéros, puis le secteur'**
  String get coverageAddPartDetail;

  /// Under the street's name in the sheet asking which secteur the part chosen goes to.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter {part}'**
  String coverageAddPartSheet(String part);

  /// Under the street's name in the sheet of an overlap (CoverageOverlap mockup), after an amber « ! ».
  ///
  /// In fr, this message translates to:
  /// **'{numbers} dans {count, plural, =2{deux secteurs} other{{count} secteurs}}'**
  String coverageOverlapSubtitle(String numbers, int count);

  /// What a secteur holds of a street: a block's header in the sheet of an overlap, the subtitle of the sheet of a street of « Rues dans un secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} · {part}'**
  String coverageHolding(int number, String part);

  /// Row of the sheet of an overlap or of a street: shows the other secteurs of the CS under it.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer vers le secteur…'**
  String get coverageMoveTo;

  /// Screen-reader name of a secteur under « Déplacer vers le secteur… ».
  ///
  /// In fr, this message translates to:
  /// **'Déplacer vers le secteur {number}'**
  String coverageMoveToSemantics(int number);

  /// Row of the sheet of an overlap or of a street: opens « Partie de la rue ».
  ///
  /// In fr, this message translates to:
  /// **'Modifier la partie'**
  String get coverageChangePart;

  /// Row of the sheet of an overlap or of a street: the street goes to that secteur's Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'Retirer du secteur {number}'**
  String coverageRemoveFrom(int number);

  /// Title of the confirmation of « Retirer du secteur 49 ».
  ///
  /// In fr, this message translates to:
  /// **'Retirer {street} du secteur {number} ?'**
  String coverageRemoveTitle(String street, int number);

  /// Text of the confirmation of « Retirer du secteur 49 » (decided with the user 2026-11-30).
  ///
  /// In fr, this message translates to:
  /// **'Elle part dans la Corbeille du secteur {number} (30 jours) et redevient « sans secteur » dans Couverture.'**
  String coverageRemoveBody(int number);

  /// Button of the confirmation of « Retirer du secteur 49 ».
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get coverageRemoveOk;

  /// Row of the Couverture opening « Rues dans un secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Rues dans un secteur ({count})'**
  String coverageHeldRow(int count);

  /// Under « Rues dans un secteur (393) ».
  ///
  /// In fr, this message translates to:
  /// **'Déplacer, modifier la partie, retirer'**
  String get coverageHeldRowDetail;

  /// Title of the streets the CS's secteurs hold (CoverageStreets mockup).
  ///
  /// In fr, this message translates to:
  /// **'Rues dans un secteur'**
  String get coverageHeldTitle;

  /// Hint of the search field of « Rues dans un secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Chercher une rue'**
  String get coverageHeldSearch;

  /// Header of a secteur's streets in « Rues dans un secteur » (shown in capitals).
  ///
  /// In fr, this message translates to:
  /// **'Secteur {number} ({count})'**
  String coverageHeldGroup(int number, int count);

  /// « Rues dans un secteur » when no street matches the search, or none is held.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rue ne correspond.'**
  String get coverageHeldNone;

  /// Screen-reader name of the ⋮ of a street of « Rues dans un secteur ».
  ///
  /// In fr, this message translates to:
  /// **'Que faire de {street}'**
  String coverageStreetActions(String street);

  /// Snackbar once a gap was added to a secteur.
  ///
  /// In fr, this message translates to:
  /// **'{street} ajoutée au secteur {number}.'**
  String coverageAdded(String street, int number);

  /// Snackbar once a street was moved to another secteur.
  ///
  /// In fr, this message translates to:
  /// **'{street} déplacée vers le secteur {number}.'**
  String coverageMoved(String street, int number);

  /// Snackbar once a street was sent to its secteur's Corbeille.
  ///
  /// In fr, this message translates to:
  /// **'{street} retirée du secteur {number}.'**
  String coverageRemoved(String street, int number);

  /// Snackbar when the secteur holds another part of the street that the one added or moved does not join into one part (decided with the user 2026-11-30).
  ///
  /// In fr, this message translates to:
  /// **'Le secteur {number} a déjà cette rue : modifiez sa partie.'**
  String coverageAlreadyHeld(int number);

  /// Snackbar when the street is no longer where the Couverture showed it.
  ///
  /// In fr, this message translates to:
  /// **'La rue a changé entre-temps : la couverture est à jour.'**
  String get coverageGone;

  /// Row of edit mode under « Partie de la rue », for an admin holding « Rues » in the CS (EditMove mockup).
  ///
  /// In fr, this message translates to:
  /// **'Déplacer vers un autre secteur…'**
  String get editMoveRow;

  /// Title of the sheet moving a street to another secteur (EditMove mockup).
  ///
  /// In fr, this message translates to:
  /// **'Déplacer {street}'**
  String editMoveTitle(String street);

  /// Under « Déplacer Rue des Lilas ».
  ///
  /// In fr, this message translates to:
  /// **'Ses numéros, ses immeubles et les marques de {year} partent avec elle.'**
  String editMoveBody(int year);

  /// A row of the sheet moving a street.
  ///
  /// In fr, this message translates to:
  /// **'Vers le secteur {number}'**
  String editMoveTo(int number);

  /// At the bottom of the sheet moving a street.
  ///
  /// In fr, this message translates to:
  /// **'Connexion internet nécessaire.'**
  String get editMoveNetwork;

  /// The sheet moving a street when the CS has no other secteur.
  ///
  /// In fr, this message translates to:
  /// **'Le centre de secours n\'a pas d\'autre secteur.'**
  String get editMoveNone;

  /// The sheet moving a street, or a snackbar, when the street or its secteur is no longer where it was.
  ///
  /// In fr, this message translates to:
  /// **'La rue ou son secteur a changé entre-temps.'**
  String get editMoveGone;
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
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
