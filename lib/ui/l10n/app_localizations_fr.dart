// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Tournée des calendriers';

  @override
  String get screenCreate => 'Nouveau secteur';

  @override
  String get screenJoin => 'Rejoindre un secteur';

  @override
  String get screenJoinPending => 'Demande envoyée';

  @override
  String get screenStreet => 'Rue';

  @override
  String get screenEditStreet => 'Modifier la rue';

  @override
  String get screenSector => 'Secteur';

  @override
  String get screenSettings => 'Paramètres';

  @override
  String get screenTrash => 'Corbeille';

  @override
  String get tileStatusToDo => 'à faire';

  @override
  String get tileStatusDone => 'fait';

  @override
  String get tileStatusRefused => 'refusé';

  @override
  String get tileStatusNobodyHome => 'personne';

  @override
  String get tileStatusComeBack => 'repasser';

  @override
  String houseTileSemantics(String number, String status) {
    return 'Numéro $number, $status';
  }

  @override
  String buildingTileSemantics(String number, int done, int total) {
    return 'Numéro $number, immeuble, $done sur $total faits, ouvrir';
  }

  @override
  String buildingStatusTileSemantics(String number, String status) {
    return 'Numéro $number, immeuble, $status, ouvrir';
  }

  @override
  String get statusToDo => 'À faire';

  @override
  String get statusDone => 'Fait';

  @override
  String get statusRefused => 'Refusé';

  @override
  String get statusNobodyHome => 'Personne';

  @override
  String get statusComeBack => 'Repasser';

  @override
  String tileTries(int count) {
    return '×$count';
  }

  @override
  String tileTriesNobodyHome(int count) {
    return '${count}e passage';
  }

  @override
  String nobodyHomeTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages sans personne',
      one: '$count passage sans personne',
    );
    return '$_temp0';
  }

  @override
  String get nobodyHomeAgain => 'De nouveau personne';

  @override
  String houseStatusStored(String number, String status) {
    return 'N° $number : $status';
  }

  @override
  String houseStatusStoredTries(String number, String status, int count) {
    return 'N° $number : $status (${count}e passage)';
  }

  @override
  String doorStatusStored(String label, String status) {
    return 'Porte $label : $status';
  }

  @override
  String doorStatusStoredTries(String label, String status, int count) {
    return 'Porte $label : $status (${count}e passage)';
  }

  @override
  String get streetHint => 'Appuyez sur une maison pour changer son statut';

  @override
  String get gridHint => 'Appuyez sur une porte pour changer son statut';

  @override
  String houseTilePickSemantics(String number, String status) {
    return 'Numéro $number, $status, changer le statut';
  }

  @override
  String statusPickerHouse(String number) {
    return 'N° $number';
  }

  @override
  String statusPickerDoor(String label, String status) {
    return 'Porte $label · $status';
  }

  @override
  String statusPickerComeBack(String subject) {
    return '$subject · quand repasser ?';
  }

  @override
  String get statusPickerValidate => 'Valider';

  @override
  String houseCalendars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calendriers',
      one: '$count calendrier',
    );
    return '$_temp0';
  }

  @override
  String get removeCalendar => 'Enlever un calendrier';

  @override
  String get statusPickerClose => 'Fermer';

  @override
  String get editStreetAction => 'Modifier la rue';

  @override
  String get hideDone => 'Masquer faits';

  @override
  String get oddSide => 'Côté impair';

  @override
  String get evenSide => 'Côté pair';

  @override
  String streetCountsSemantics(
    int done,
    int total,
    int refused,
    int nobodyHome,
    int comeBack,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      refused,
      locale: localeName,
      other: '$refused refusés',
      one: '$refused refusé',
    );
    return '$done sur $total faits, $_temp0, $nobodyHome personne, $comeBack à repasser';
  }

  @override
  String get streetGone => 'Cette rue n\'est plus sur ce téléphone.';

  @override
  String get houseStatusGroup => 'Statut';

  @override
  String get comeBack => 'Repasser';

  @override
  String get comeBackWhenLabel => 'Quand repasser ?';

  @override
  String get comeBackDayGroup => 'Jour';

  @override
  String get comeBackToday => 'Aujourd\'hui';

  @override
  String get comeBackTomorrow => 'Demain';

  @override
  String get comeBackOtherDay => 'Autre jour';

  @override
  String comeBackOtherDaySemantics(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dayString = dayDateFormat.format(day);

    return 'Autre jour, $dayString';
  }

  @override
  String get comeBackHourLabel => 'Heure';

  @override
  String get comeBackNoHour => 'Pas d\'heure';

  @override
  String comeBackHour(int hour) {
    return '$hour h';
  }

  @override
  String get comeBackNoDay => 'Aucun jour sélectionné';

  @override
  String get comeBackOnToday => 'Aujourd\'hui';

  @override
  String comeBackOnTodayAt(int hour) {
    return 'Aujourd\'hui vers $hour h';
  }

  @override
  String get comeBackOnTomorrow => 'Demain';

  @override
  String comeBackOnTomorrowAt(int hour) {
    return 'Demain vers $hour h';
  }

  @override
  String get comeBackOnYesterday => 'C\'était hier';

  @override
  String comeBackOnYesterdayAt(int hour) {
    return 'C\'était hier vers $hour h';
  }

  @override
  String comeBackOnDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'EEEE d MMM',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return 'Le $dayString';
  }

  @override
  String comeBackOnDayAt(DateTime day, int hour) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'EEEE d MMM',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return 'Le $dayString vers $hour h';
  }

  @override
  String comeBackPastDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'EEEE d MMM',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return 'C\'était le $dayString';
  }

  @override
  String comeBackPastDayAt(DateTime day, int hour) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'EEEE d MMM',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return 'C\'était le $dayString vers $hour h';
  }

  @override
  String houseChangedToday(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Modifié à $timeString';
  }

  @override
  String houseChangedOn(DateTime day, DateTime time) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Modifié le $dayString à $timeString';
  }

  @override
  String houseChangedByToday(String name, DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Modifié par $name · $timeString';
  }

  @override
  String houseChangedByOn(String name, DateTime day, DateTime time) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Modifié par $name · $dayString à $timeString';
  }

  @override
  String get houseChangedByMe => 'vous';

  @override
  String get houseGone => 'Ce numéro n\'est plus dans cette rue.';

  @override
  String get transformToBuilding => 'Transformer en immeuble…';

  @override
  String get cancel => 'Annuler';

  @override
  String get buildingSetupTitle => 'Décrire l\'immeuble';

  @override
  String get setupStaircases => 'Escaliers';

  @override
  String get setupFloors => 'Étages';

  @override
  String get setupDoorsPerFloor => 'Portes par étage';

  @override
  String get setupFewerStaircases => 'Un escalier de moins';

  @override
  String get setupMoreStaircases => 'Un escalier de plus';

  @override
  String get setupFewerFloors => 'Un étage de moins';

  @override
  String get setupMoreFloors => 'Un étage de plus';

  @override
  String get setupFewerDoors => 'Une porte de moins';

  @override
  String get setupMoreDoors => 'Une porte de plus';

  @override
  String setupStepperSemantics(String label, String value) {
    return '$label : $value';
  }

  @override
  String get setupSameForEach => 'Même chose pour chaque escalier';

  @override
  String setupStaircaseHeader(String letter) {
    return 'Esc. $letter';
  }

  @override
  String setupForStaircase(String text, String letter) {
    return '$text, escalier $letter';
  }

  @override
  String get setupFloorsUnknown => 'Inconnus';

  @override
  String setupFloorsRange(String top) {
    return 'RdC–$top';
  }

  @override
  String get setupLabelStyle => 'Numéros des portes';

  @override
  String get labelStyleNumber => '51, 52…';

  @override
  String get labelStyleLetter => '5A, 5B…';

  @override
  String get labelStyleFree => 'Libres';

  @override
  String setupPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logements',
      one: '1 logement',
    );
    return 'Aperçu · $_temp0';
  }

  @override
  String setupPreviewStaircaseOne(String letter) {
    return 'Esc. $letter : ';
  }

  @override
  String setupPreviewStaircasesTwo(String first, String last) {
    return 'Esc. $first et $last : ';
  }

  @override
  String setupPreviewStaircasesMany(String first, String last) {
    return 'Esc. $first à $last : ';
  }

  @override
  String setupPreviewRange(String first, String last) {
    return '$first–$last';
  }

  @override
  String get setupPreviewHint =>
      'Chaque étage pourra être modifié par la suite (porte en plus ou en moins).';

  @override
  String get setupValidate => 'Valider';

  @override
  String get setupNoStaircase => 'Au moins 1 escalier.';

  @override
  String setupTooManyStaircases(int max) {
    return '$max escaliers au plus (A à Z).';
  }

  @override
  String get setupBelowGroundFloor => 'Les sous-sols ne sont pas comptés.';

  @override
  String setupTooManyFloors(int max) {
    return '$max étages au plus.';
  }

  @override
  String get setupNoDoor => 'Au moins 1 porte par étage.';

  @override
  String setupTooManyDoorsForLetters(int max) {
    return '$max portes par étage au plus avec 5A, 5B…';
  }

  @override
  String setupTooManyDwellings(int max) {
    return '$max logements au plus par immeuble.';
  }

  @override
  String get setupConfirmTitle => 'Modifier les étages ?';

  @override
  String setupConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count portes marquées n\'existent plus dans ce plan : leurs statuts et « repasser » seront perdus.',
      one: '1 porte marquée n\'existe plus dans ce plan : son statut et son « repasser » seront perdus.',
    );
    return '$_temp0';
  }

  @override
  String get setupConfirmAction => 'Modifier';

  @override
  String get editStreetClose => 'Quitter la modification';

  @override
  String get editStreetOk => 'OK';

  @override
  String get streetNameLabel => 'Nom de la rue';

  @override
  String get streetNameBlank => 'Le nom de la rue ne peut pas être vide.';

  @override
  String streetNameTooLong(int max) {
    return 'Nom limité à $max caractères.';
  }

  @override
  String editTileSemantics(String number) {
    return 'Modifier le numéro $number';
  }

  @override
  String editBuildingTileSemantics(String number) {
    return 'Modifier le numéro $number, immeuble';
  }

  @override
  String removeNumberSemantics(String number) {
    return 'Supprimer le numéro $number';
  }

  @override
  String get addNumbersButton => '+ numéros';

  @override
  String get editHint =>
      'Touchez ✏ pour renommer un numéro ou le transformer en immeuble.';

  @override
  String get deleteStreetAction => 'Supprimer la rue';

  @override
  String numberRemoved(String number) {
    return 'N° $number supprimé';
  }

  @override
  String numberRenamed(String from, String to) {
    return 'N° $from → $to';
  }

  @override
  String backToHouseDone(String number) {
    return 'N° $number changé en maison';
  }

  @override
  String houseToBuildingDone(String number) {
    return 'N° $number changé en immeuble';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String confirmRemoveTitle(String number) {
    return 'Supprimer le n° $number ?';
  }

  @override
  String get confirmRemoveBody =>
      'Ce numéro a déjà été marqué comme fait (statut, « repasser » ou portes marquées). Ces statuts seront supprimés également.';

  @override
  String get confirmDeleteStreetTitle => 'Supprimer la rue ?';

  @override
  String confirmDeleteStreetBody(String name) {
    return '« $name » part à la Corbeille avec ses numéros et leurs statuts pour toute l\'équipe.';
  }

  @override
  String get addNumbersTitle => 'Ajouter des numéros';

  @override
  String get numbersLabel => 'Numéros';

  @override
  String get numbersPlaceholder => '12bis, 21-25';

  @override
  String get numbersHelper => 'Un numéro, une liste ou une plage (21-25).';

  @override
  String numbersPreviewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numéros',
      one: '1 numéro',
    );
    return 'Aperçu · $_temp0';
  }

  @override
  String numbersAlreadyThere(String numbers) {
    return 'Déjà dans la rue : $numbers';
  }

  @override
  String numbersFromCorbeille(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reviennent de la Corbeille avec leurs marques : $numbers',
      one: 'Revient de la Corbeille avec ses marques : $numbers',
    );
    return '$_temp0';
  }

  @override
  String get addNumbersConfirm => 'Ajouter';

  @override
  String numbersInvalidRange(String token) {
    return '« $token » : une plage relie deux numéros simples, comme 21-25.';
  }

  @override
  String numbersTooMany(int max) {
    return '$max numéros au plus à la fois.';
  }

  @override
  String get numberEmpty => 'Tapez un numéro.';

  @override
  String numberMalformed(String text) {
    return '« $text » n\'est pas un numéro.';
  }

  @override
  String numberTooLarge(String text, int max) {
    return '« $text » : $max au plus.';
  }

  @override
  String numberInvalidSuffix(String text) {
    return '« $text » : après le numéro, un complément en lettres sans accent (12bis, 3A).';
  }

  @override
  String numberSuffixTooLong(String text, int max) {
    return '« $text » : complément de $max caractères au plus.';
  }

  @override
  String get numberLabel => 'Numéro';

  @override
  String get renumberAction => 'Changer le numéro';

  @override
  String renumberTaken(String number) {
    return 'Le $number est déjà dans la rue.';
  }

  @override
  String renumberInCorbeille(String number) {
    return 'Le $number est dans la Corbeille : ajoutez-le avec « + numéros » pour le récupérer, ou choisissez un autre numéro.';
  }

  @override
  String get backToHouseAction => 'Changer en maison';

  @override
  String get confirmBackToHouseTitle => 'Changer en maison ?';

  @override
  String get confirmBackToHouseBody =>
      'Les portes de l\'immeuble et leurs marques (statuts, « repasser ») seront perdues.';

  @override
  String get floorGround => 'RdC';

  @override
  String get floorFirst => '1er';

  @override
  String floorNth(int level) {
    return '${level}e';
  }

  @override
  String get floorUnknown => 'Logements';

  @override
  String get staircaseGroup => 'Escalier';

  @override
  String staircaseTab(String letter, int done, int total) {
    return 'Esc. $letter · $done/$total';
  }

  @override
  String staircaseTabSemantics(String letter, int done, int total) {
    return 'Escalier $letter, $done sur $total faits';
  }

  @override
  String staircaseSpoken(String letter) {
    return 'Escalier $letter';
  }

  @override
  String staircaseShort(String letter) {
    return 'Esc. $letter';
  }

  @override
  String doorSpoken(String label) {
    return 'porte $label';
  }

  @override
  String buildingCountSemantics(int done, int total) {
    return '$done sur $total logements faits';
  }

  @override
  String get gridClose => 'Fermer';

  @override
  String get editFloors => 'Modifier les étages';

  @override
  String get manageBuilding => 'Gérer l\'immeuble';

  @override
  String get openBuilding => 'Ouvrir l\'immeuble';

  @override
  String get buildingDetails => 'Repasser';

  @override
  String get buildingGone => 'Ce numéro n\'est plus un immeuble de cette rue.';

  @override
  String get doorGone => 'Cette porte n\'est plus dans l\'immeuble.';

  @override
  String get adjustDoorsAction => 'Modifier les portes';

  @override
  String get adjustDoorsClose => 'Quitter';

  @override
  String get adjustDoorsHint =>
      'Touchez une porte pour la renommer (« Gauche », « 5A »…).';

  @override
  String renameDoorSemantics(String label) {
    return 'Renommer la porte $label';
  }

  @override
  String removeDoorSemantics(String label) {
    return 'Supprimer la porte $label';
  }

  @override
  String addDoorSemantics(String floor) {
    return 'Une porte de plus au $floor';
  }

  @override
  String get addDoorGroundSemantics => 'Une porte de plus au rez-de-chaussée';

  @override
  String get addDoorUnknownFloorSemantics => 'Une porte de plus';

  @override
  String doorRemoved(String label) {
    return 'Porte $label supprimée';
  }

  @override
  String doorAdded(String label) {
    return 'Porte $label ajoutée';
  }

  @override
  String doorRenamed(String from, String to) {
    return 'Porte $from → $to';
  }

  @override
  String confirmRemoveDoorTitle(String label) {
    return 'Supprimer la porte $label ?';
  }

  @override
  String get confirmRemoveDoorBody =>
      'Elle a déjà une marque (fait, personne ou repasser), qui partira avec elle. « Annuler » la ramène juste après.';

  @override
  String get keep => 'Garder';

  @override
  String get lastDoorRefused =>
      'C\'est la dernière porte de l\'immeuble. Pour le transformer en maison, revenez à l\'immeuble : « Gérer l\'immeuble », puis « Changer en maison ».';

  @override
  String doorTitle(String label) {
    return 'Porte $label';
  }

  @override
  String get doorNameLabel => 'Nom de la porte';

  @override
  String get renameDoorAction => 'Renommer';

  @override
  String get doorLabelTaken => 'Ce nom est déjà pris à cet étage.';

  @override
  String get doorLabelBlank => 'Le nom de la porte ne peut pas être vide.';

  @override
  String doorLabelTooLong(int max) {
    return 'Nom limité à $max caractères.';
  }

  @override
  String get filterStreetsHint => 'Filtrer les rues…';

  @override
  String get noSectorTitle => 'Aucun secteur ouvert';

  @override
  String get noSectorBody =>
      'Rejoignez le secteur de votre équipe avec le code qu\'on vous a donné.';

  @override
  String pendingSyncLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modifications de $count rues en attente d\'envoi',
      one: 'Modifications d\'une rue en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String filterNoMatch(String filter) {
    return 'Aucune rue ne correspond à « $filter ».';
  }

  @override
  String streetProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String streetRowSemantics(String name, int done, int total) {
    return '$name, $done sur $total faits';
  }

  @override
  String streetRowCompleteSemantics(String name, int total) {
    return '$name, terminée, $total sur $total faits';
  }

  @override
  String get communeLabel => 'Commune';

  @override
  String get communeHint => 'Nom de la commune';

  @override
  String communeWithPostcode(String name, String postcode) {
    return '$name ($postcode)';
  }

  @override
  String communeWithPostcodes(String name, String postcode) {
    return '$name ($postcode…)';
  }

  @override
  String get communeNoneFound => 'Aucune commune ne porte ce nom.';

  @override
  String get communeSearchNoNetwork =>
      'Pas de réseau. Réessayez la recherche de commune quand le téléphone capte à nouveau.';

  @override
  String get communeSearchServiceError =>
      'Impossible de chercher les communes pour l\'instant. Réessayez plus tard.';

  @override
  String get streetsLoading => 'Chargement des rues…';

  @override
  String get addressNoNetwork =>
      'Pas de réseau. Réessayez quand le téléphone capte.';

  @override
  String get addressServiceError =>
      'Impossible d\'ajouter des rues pour l\'instant. Réessayez plus tard.';

  @override
  String get addressNotFound =>
      'La base d\'adresses ne connaît pas cette commune ou certaines de ses rues.';

  @override
  String get retry => 'Réessayer';

  @override
  String importStreetCount(int total, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total rues',
      one: '1 rue',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked cochées',
      one: '1 cochée',
      zero: '0 cochée',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get checkAll => 'Tout cocher';

  @override
  String get uncheckAll => 'Tout décocher';

  @override
  String streetNumberCount(int count) {
    return '$count n°';
  }

  @override
  String streetNumberCountOf(int kept, int total) {
    return '$kept n° sur $total';
  }

  @override
  String get inCorbeille => 'dans la Corbeille';

  @override
  String importRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues restaurées',
      one: '1 rue restaurée',
    );
    return '$_temp0';
  }

  @override
  String get galleryTitle => 'Composants';

  @override
  String get galleryButtons => 'Boutons';

  @override
  String get galleryPrimaryButton => 'Bouton principal';

  @override
  String get galleryDisabledButton => 'Bouton désactivé';

  @override
  String get gallerySecondaryButton => 'Bouton secondaire';

  @override
  String get galleryCompactButton => 'Bouton compact';

  @override
  String get galleryStatusTiles => 'Tuiles de statut';

  @override
  String get gallerySheetAndSnackBar => 'Feuille et message';

  @override
  String get galleryShowSheet => 'Afficher la feuille';

  @override
  String get gallerySheetTitle => 'Rue des Lilas';

  @override
  String get gallerySheetBody => 'Le contenu de la feuille se place ici.';

  @override
  String get galleryShowSnackBar => 'Afficher le message';

  @override
  String get gallerySnackBarMessage => '7 → Personne';

  @override
  String get undo => 'Annuler';

  @override
  String get saveFailedTitle => 'Enregistrement impossible';

  @override
  String get saveFailedBody =>
      'Le téléphone n\'a pas pu enregistrer le dernier changement : sa mémoire est peut-être pleine. Libérez de la place avant de fermer l\'application.';

  @override
  String get saveFailedOk => 'OK';

  @override
  String sectorTitle(String number, String year) {
    return 'Secteur $number · $year';
  }

  @override
  String sectorTitleSemantics(int count, String title, String centre) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$title, $centre, $count demandes en attente',
      one: '$title, $centre, 1 demande en attente',
      zero: '$title, $centre',
    );
    return '$_temp0';
  }

  @override
  String get mySectorsTitle => 'Mes secteurs';

  @override
  String get mySectorsEmpty => 'Aucun secteur pour l\'instant.';

  @override
  String mySectorsPending(String centre) {
    return '$centre · votre demande est en attente';
  }

  @override
  String mySectorsOpenSemantics(String title, String centre) {
    return '$title, $centre, secteur ouvert';
  }

  @override
  String mySectorsClosedSemantics(String title, String centre) {
    return '$title, $centre, ouvrir';
  }

  @override
  String mySectorsWaiting(String centre, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes en attente',
      one: '1 demande en attente',
    );
    return '$centre · $_temp0';
  }

  @override
  String mySectorsWaitingSemantics(String title, String centre, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes en attente',
      one: '1 demande en attente',
    );
    return '$title, $centre, $_temp0, ouvrir';
  }

  @override
  String mySectorsPendingSemantics(String title, String centre) {
    return '$title, $centre, votre demande est en attente';
  }

  @override
  String get settingsYou => 'Vous';

  @override
  String get settingsOfflineLine =>
      'L\'application fonctionne sans réseau ; les modifications sont envoyées dès qu\'il revient.';

  @override
  String get settingsApplication => 'Application';

  @override
  String get settingsName => 'Prénom';

  @override
  String settingsMySectorsValue(String number, String year) {
    return '$number · $year';
  }

  @override
  String get settingsTheme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsContact => 'Écrire au développeur';

  @override
  String get settingsContactSemantics =>
      'Écrire au développeur, ouvre votre messagerie';

  @override
  String contactSubject(String version) {
    return 'Tournée Calendriers $version : idée';
  }

  @override
  String contactFailed(String email) {
    return 'Impossible d\'ouvrir la messagerie. Écrivez à $email';
  }

  @override
  String get contactCopy => 'Copier';

  @override
  String get settingsVersion => 'Version';

  @override
  String settingsVersionSemantics(String version) {
    return 'Version $version, voir les nouveautés';
  }

  @override
  String get settingsLicences => 'Licences';

  @override
  String get changelogTitle => 'Nouveautés';

  @override
  String changelogDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String changelogHeading(String version, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$version · $dateString';
  }

  @override
  String get release010First => 'Première version de test.';

  @override
  String get release0240Map =>
      'Mise à jour de la carte, sans changement visible.';

  @override
  String get release0250Contact =>
      '« Écrire au développeur » dans Paramètres : envoyez une idée ou un souci par mail.';

  @override
  String get release0250Building =>
      'Une maison faite changée en immeuble retire ses dons de la tournée ; « Annuler » les remet.';

  @override
  String get release0300Line =>
      'Couverture : une rue ajoutée à un secteur a tout de suite son tracé sur la carte.';

  @override
  String get release0300Hatching =>
      '« Partie de la rue », depuis la page du centre : les parties tenues par les autres secteurs sont hachurées.';

  @override
  String get release0290Centre =>
      'Page du centre de secours : « Terminer » l\'année pour tous ses secteurs, puis « Démarrer » la suivante.';

  @override
  String get release0290Ended =>
      'Une fois l\'année terminée, plus de tournée ni de maison à marquer ; seuls les administrateurs modifient les rues.';

  @override
  String get release0290Coverage =>
      '« Couverture » : les rues sans secteur, celles dans deux secteurs, et les rues « Hors CS ».';

  @override
  String get release0290Organise =>
      'Ajouter, déplacer ou retirer une rue d\'un secteur depuis la page du centre ou la modification de la rue.';

  @override
  String get release0280Centre =>
      '« Nouveau secteur » : le centre de secours se choisit dans une liste, et l\'année est celle du centre.';

  @override
  String get release0280Icon => 'Icône de l\'application retouchée.';

  @override
  String get release0270Icon =>
      'Nouvelle icône de l\'application, nouvel écran de démarrage et nouvelle icône des rappels.';

  @override
  String get release0270Admins =>
      'Les administrateurs sont nommés depuis l\'application, chacun avec ses droits par centre de secours.';

  @override
  String get release0260Permissions =>
      'Les administrateurs agissent seulement dans les centres de secours et avec les droits qui leur sont donnés.';

  @override
  String get release0260Delete =>
      '« Supprimer le secteur » demande de taper le numéro du secteur pour confirmer.';

  @override
  String get release0251NavBar =>
      'Avec les boutons Retour, Accueil et Applis en bas de l\'écran, les fiches et leurs boutons ne passent plus dessous.';

  @override
  String get release0230FreeCalendars =>
      'En corrigeant une tournée, la confirmation montre aussi les calendriers offerts quand leur nombre change.';

  @override
  String get release0220TakenOut =>
      'Pendant une tournée, une maison qui n\'est plus ✓ Fait retire aussi son don de la tournée ; « Annuler » le remet.';

  @override
  String get release0210Correct =>
      'Collecte : une tournée validée garde la liste de ses dons, et chaque membre peut la corriger, don par don ou par ses totaux.';

  @override
  String get release0210Forgotten =>
      'Une maison oubliée se marque ✓ depuis Collecte après la correction, même sans tournée en cours.';

  @override
  String get release0200Card =>
      'Ajouter des rues : toucher une rue déjà dans le secteur affiche sa fiche, pour la modifier ou la supprimer.';

  @override
  String get release0190Lines =>
      'Le tracé des rues vient maintenant de l\'IGN : chaque rue est dessinée sur sa vraie route, même quand la carte se trompe de nom.';

  @override
  String get release0190Tap =>
      'Ajouter des rues : toucher une route choisit la rue du côté du doigt, même quand deux rues portent presque le même nom.';

  @override
  String get release0180Pen =>
      'Modifier la rue : un ✏ sur chaque numéro montre qu\'on peut le toucher pour le renommer ou le transformer en immeuble.';

  @override
  String get release0170Day =>
      '« Quand repasser ? » : « Aujourd\'hui », « Demain » ou un calendrier pour choisir un autre jour, jusqu\'à deux mois.';

  @override
  String get release0161Stuck =>
      'Une tournée restée en cours dans un secteur quitté ou supprimé ne bloque plus : « Commencer une tournée » l\'efface et en démarre une nouvelle.';

  @override
  String get release0160ComeBacks =>
      '« À repasser » dans l\'accueil : toutes les maisons à repasser du secteur, jour par jour ; un appui ouvre la rue sur la maison.';

  @override
  String get release0160Reminders =>
      'Rappels : une notification 15 min avant l\'heure de vos « repasser », ou à 9 h le jour dit quand il n\'y a pas d\'heure. Réglable dans Paramètres.';

  @override
  String get release0160Words => 'Quelques textes reformulés.';

  @override
  String get release0150Unsent =>
      'Une tournée validée reste sur le téléphone jusqu\'à son envoi ; la Collecte montre celles pas encore envoyées.';

  @override
  String get release0150Names =>
      'Un prénom par secteur, unique dans le secteur, modifiable dans Paramètres.';

  @override
  String get release0150Code =>
      'Retirer un membre peut aussi changer le code du secteur.';

  @override
  String get release0150Unreadable =>
      'Une rue illisible apparaît dans l\'accueil au lieu de disparaître.';

  @override
  String get release0150Phone =>
      'Les données d\'un secteur quitté sont effacées du téléphone, et l\'app n\'est plus sauvegardée par Android.';

  @override
  String get release0140Part =>
      '« Partie de la rue » : un secteur peut ne couvrir qu\'une partie d\'une rue, un côté ou entre deux numéros.';

  @override
  String get release0140Choose =>
      'La partie se choisit en ajoutant des rues, ou plus tard en modifiant la rue.';

  @override
  String get release0140Others =>
      'Les numéros déjà couverts par un autre secteur sont signalés, sans bloquer.';

  @override
  String get release0140Map =>
      'La carte ne trace que la portion de rue couverte par le secteur.';

  @override
  String get release0130Names =>
      'Une rue mal orthographiée sur la carte se coche quand même.';

  @override
  String get release0130Communes =>
      'La recherche de communes passe par un second service si le premier ne répond pas.';

  @override
  String get release0130Messages =>
      'Quand un service ne répond pas, l\'app le dit au lieu d\'annoncer « Pas de réseau ».';

  @override
  String get release0130InView =>
      'La carte garde la zone tracée et la dernière rue cochée au-dessus du panneau ; la coche se pose sur la rue.';

  @override
  String get release0120Title =>
      'Le titre de l\'accueil ouvre le Secteur ; « Changer de secteur » s\'y trouve.';

  @override
  String get release0120StayOpen =>
      '« Ajouter des rues » reste ouvert après l\'ajout pour continuer.';

  @override
  String get release0120Zone =>
      'Une zone se trace à tout zoom ; deux doigts déplacent la carte.';

  @override
  String get release0120Tap =>
      'Toucher une rue coche bien la rue sous le doigt.';

  @override
  String get release0120Abandon =>
      'Une tournée commencée par erreur peut être abandonnée depuis le bilan.';

  @override
  String get release0110Sector =>
      'Plus de rues attribuées : toute l\'équipe couvre tout le secteur.';

  @override
  String get release0110SectorButton =>
      'Le bouton 🗺 ouvre le Secteur, d\'où l\'on ajoute des rues.';

  @override
  String get release0110MarkInRound =>
      'Les maisons se marquent seulement pendant une tournée.';

  @override
  String get release0110Band =>
      'Pendant une tournée, un bandeau en haut montre la durée, les dons et « Terminer ».';

  @override
  String get release0110SeveralStreets =>
      'Sur la carte, cochez plusieurs rues et ajoutez-les d\'un coup.';

  @override
  String get release0110Zone =>
      'Tracez une zone sur la carte pour ajouter toutes ses rues.';

  @override
  String get release0101NoSector =>
      'Sans secteur ouvert, l\'accueil propose de rejoindre un secteur (ou d\'en créer un, pour un administrateur) : les rues n\'existent plus que dans un secteur.';

  @override
  String get release0100Sector =>
      'La zone de l\'équipe s\'appelle maintenant un « secteur » ; une « tournée » est une sortie dans ce secteur.';

  @override
  String get release0100Picker =>
      'Rue : touchez une maison ou une porte, puis choisissez son statut. Plus de cycle ni d\'appui long.';

  @override
  String get release0100Refused =>
      'Nouveau statut « Refusé » pour une maison ou une porte qui ne veut pas de calendrier : elle compte comme faite.';

  @override
  String get release0100Privacy =>
      'Confidentialité : le texte dit aussi ce qui est gardé des tournées, des dons et des calendriers.';

  @override
  String get release0100Calendars =>
      'Une maison faite garde son nombre de calendriers : « + Ajouter un don » en ajoute un, « − » en retire un, et la tuile affiche le nombre à partir de 2.';

  @override
  String get release0100Rounds =>
      'Tournées : « Commencer une tournée » sur l\'accueil, le montant de chaque don après « Fait », la liste des dons et le bilan à valider en fin de tournée.';

  @override
  String get release0100Collecte =>
      'Équipe : « Collecte 2026 » montre l\'argent récolté par le secteur, tournée par tournée, jamais par membre.';

  @override
  String get release090Streets =>
      'Équipe : chaque membre montre le nombre de rues qu\'il couvre ; touchez ce nombre pour voir leurs noms.';

  @override
  String get release090Buttons =>
      'Équipe : « Quitter le secteur » et « Supprimer le secteur » restent en bas de l\'écran.';

  @override
  String get release090CaughtUp =>
      'Une longue rue ajoutée juste avant de fermer l\'application est complétée au démarrage suivant, même sans réseau.';

  @override
  String get release080Icon =>
      'Nouvelle icône, et un écran de démarrage aux couleurs de l\'application.';

  @override
  String get release080Dark =>
      'Le thème sombre est revu, et les écrans restent lisibles avec une grande taille de texte.';

  @override
  String get release080Privacy =>
      'Confidentialité : un nouveau texte, et un lien vers la politique complète en ligne.';

  @override
  String get release070Offline =>
      'Le secteur ouvert reste disponible sans réseau : la carte et les rues sont gardées sur le téléphone, toutes seules.';

  @override
  String get release070Greyed =>
      'Sans réseau, un secteur jamais ouvert sur ce téléphone apparaît en gris dans « Mes secteurs ».';

  @override
  String get release070Settings =>
      'Paramètres rappelle que l\'application fonctionne sans réseau.';

  @override
  String get release060FreeLines =>
      'Les rues libres se voient mieux sur la carte : tirets gris foncé sur un liseré blanc.';

  @override
  String get release060CloseCard =>
      'La fiche d\'une rue sur la carte se ferme avec ✕.';

  @override
  String get release060LeftTeam =>
      'Les rues d\'un membre qui a quitté l\'équipe redeviennent libres.';

  @override
  String get release051Lines =>
      'Les rues du secteur apparaissent enfin sur la carte : leur tracé vient du fond de carte, et les rues déjà ajoutées reçoivent le leur.';

  @override
  String get release051AddAtOnce =>
      'Ajouter une rue depuis la carte est immédiat, et la route touchée s\'allume tout de suite.';

  @override
  String get release051TakeFromList =>
      'Une rue des « Autres rues du secteur » s\'ouvre sur la carte pour se l\'attribuer.';

  @override
  String get release050Map =>
      'Accueil montre la carte du secteur : ses rues, ses maisons, une légende et le panneau « Mes rues ».';

  @override
  String get release050AddStreets =>
      'Un secteur a ses communes ; « Ajouter des rues » s\'ouvre dessus, en carte ou en liste : touchez une route, cherchez-la ou saisissez-la.';

  @override
  String get release050Assignees =>
      'Chaque rue dit qui la couvre ; on la prend ou la libère.';

  @override
  String get release050Tries =>
      '« Repassé, toujours personne » compte les passages sans réponse, et on choisit le jour et l\'heure où repasser.';

  @override
  String get release040LastChangeBy =>
      'Les fiches des maisons et des portes disent qui les a modifiées en dernier : « Modifié par Léa · 14:02 ».';

  @override
  String get release040AdminRevoked =>
      'Un administrateur dont les droits ont été retirés en est averti : « Vous n\'êtes plus administrateur. »';

  @override
  String get release030DeviceId =>
      'L\'identifiant de l\'appareil s\'affiche en entier dans Paramètres et sur l\'écran de bienvenue.';

  @override
  String get release020Admins =>
      'Seuls les administrateurs créent un secteur ; les autres le rejoignent avec un code.';

  @override
  String get release020AllSectors =>
      'Les administrateurs voient tous les secteurs, les gèrent et peuvent les rejoindre directement.';

  @override
  String get release020Team =>
      'Équipe : « Nouveau code », « Retirer » et « Supprimer » sont réservés aux administrateurs ; chacun peut quitter le secteur.';

  @override
  String get release020DeviceId =>
      'Paramètres affiche l\'identifiant de l\'appareil, à donner pour devenir administrateur.';

  @override
  String get settingsCredits =>
      'Carte © contributeurs OpenStreetMap, OpenFreeMap. Tracé des rues : IGN (BD TOPO). Adresses : Base Adresse Nationale.';

  @override
  String settingsRowSemantics(String label, String value) {
    return '$label, $value';
  }

  @override
  String get nameFieldLabel => 'Votre prénom';

  @override
  String get nameSave => 'Enregistrer';

  @override
  String get nameBlank => 'Écrivez votre prénom.';

  @override
  String nameTooLong(int max) {
    return 'Prénom limité à $max caractères.';
  }

  @override
  String get privacyAccountTitle => 'Compte';

  @override
  String get privacyAccountBody =>
      'L\'appli ne demande ni adresse e-mail ni numéro de téléphone. Au premier lancement, elle crée un compte anonyme. Vos coéquipiers voient seulement le prénom que vous avez tapé. Un administrateur est enregistré avec le nom que lui donne le super administrateur et les centres de secours où il agit, lisibles par tout compte de l\'appli : ses coéquipiers voient « admin » à côté de son prénom. Quand un administrateur termine l\'année d\'une campagne, l\'identifiant de son compte et la date sont enregistrés avec cette année, lisibles par les membres du secteur et les administrateurs de son centre de secours ; rouvrir l\'année les efface. Quand un administrateur met une rue « hors CS », l\'identifiant de son compte et la date sont enregistrés avec la rue, lisibles par les administrateurs de son centre de secours qui gèrent ses rues ; rétablir la rue les efface. Si vous écrivez au développeur depuis Paramètres, votre messagerie lui envoie votre adresse e-mail ; elle sert seulement à vous répondre.';

  @override
  String get privacyDataTitle => 'Données enregistrées';

  @override
  String get privacyDataBody =>
      'Pour chaque rue du secteur : les numéros, leur place sur la carte, ce qui s\'est passé à chaque porte (fait, refusé, personne, à repasser), le jour et l\'heure où repasser, combien de calendriers la maison a pris, et le prénom de qui l\'a noté. Quand un administrateur déplace une rue vers un autre secteur de son centre de secours, ce qui a été noté à chaque porte la suit, avec qui l\'a noté : les membres du nouveau secteur le voient comme « un membre ». Pour chaque tournée validée : son début et sa fin, le nombre de maisons visitées, le nombre et le total des dons par moyen de paiement, et les calendriers offerts, sans le prénom de qui l\'a faite. Un don n\'est jamais lié à une maison en dehors du téléphone : avec chaque tournée validée est gardée la liste de ses dons, le moyen de paiement et le montant de chacun, sans maison, sans heure et sans membre, visible du secteur qui peut la corriger. Pendant une tournée, seul votre téléphone sait de quelle maison vient chaque don, pour le retirer de la tournée si la maison n\'est finalement pas faite ; il l\'oublie dès que la tournée est validée et ne l\'envoie jamais. Quels numéros de chaque rue un secteur couvre, avec le numéro du secteur et son centre de secours, est visible des membres de tous les secteurs : cela évite que deux secteurs passent aux mêmes portes. Rien d\'autre : pas de nom d\'habitant, pas de note.';

  @override
  String get privacyLocationTitle => 'Position';

  @override
  String get privacyLocationBody =>
      'La position du téléphone sert seulement à vous placer sur la carte, quand vous touchez le bouton. Rien n\'est sauvegardé en dehors de votre téléphone.';

  @override
  String get privacyHostingTitle => 'Hébergement';

  @override
  String get privacyHostingBody =>
      'Les secteurs sont stockés chez Google Firebase, dans l\'Union européenne. Les cartes viennent d\'OpenFreeMap et de l\'IGN, les adresses de la Base Adresse Nationale : comme tout site web, ces services voient l\'adresse IP du téléphone quand ils lui envoient des données.';

  @override
  String get privacyDeletionTitle => 'Suppression';

  @override
  String get privacyDeletionBody =>
      'Supprimer le secteur efface tout ce qu\'il contient. Quand une nouvelle campagne commence, chaque secteur ne garde de ses années passées, en lecture seule, que la dernière où une tournée a été validée (ses rues et ses tournées), et toutes les autres sont effacées ; celle-ci l\'est à son tour au début d\'une campagne suivante, dès qu\'une année plus récente a eu une tournée validée. Quitter un secteur, en être retiré ou le supprimer efface ses rues du téléphone à un prochain démarrage de l\'appli avec du réseau. Désinstaller l\'appli efface ce qui est sur le téléphone, y compris les dons d\'une tournée pas encore validée, et rien n\'en est copié dans la sauvegarde Android ; ce qui est partagé avec l\'équipe reste jusqu\'à la suppression du secteur.';

  @override
  String get privacyOnline => 'Politique complète en ligne';

  @override
  String get privacyOnlineSemantics =>
      'Politique complète en ligne, s\'ouvre dans le navigateur';

  @override
  String privacyOnlineFailed(String url) {
    return 'Impossible d\'ouvrir le navigateur. La politique est à l\'adresse $url';
  }

  @override
  String teamTitle(String number) {
    return 'Secteur $number';
  }

  @override
  String teamSubtitle(String centre, String campaign) {
    return '$centre · campagne $campaign';
  }

  @override
  String get teamCodeLabel => 'Code';

  @override
  String teamQrSemantics(String code) {
    return 'QR code du secteur, code $code';
  }

  @override
  String get teamShare => 'Partager';

  @override
  String teamShareText(String number, String centre, String code) {
    return 'Secteur $number · $centre\nRejoignez-le dans l\'app Tournée Calendriers avec le code $code.';
  }

  @override
  String get teamCopyCode => 'Copier le code';

  @override
  String get teamCodeCopied => 'Code copié';

  @override
  String get teamNewCode => 'Nouveau code';

  @override
  String teamWaitingHeader(int count) {
    return 'En attente ($count)';
  }

  @override
  String teamRequestAsked(String when) {
    return 'a demandé à rejoindre · $when';
  }

  @override
  String get teamAccept => 'Accepter';

  @override
  String teamAcceptSemantics(String name) {
    return 'Accepter $name';
  }

  @override
  String get teamRefuse => 'Refuser';

  @override
  String teamRefuseSemantics(String name) {
    return 'Refuser $name';
  }

  @override
  String teamMembersHeader(int count) {
    return 'Membres ($count)';
  }

  @override
  String teamMemberYou(String name) {
    return '$name (vous)';
  }

  @override
  String teamMemberAdmin(String name) {
    return '$name · admin';
  }

  @override
  String teamMemberOptions(String name) {
    return 'Options pour $name';
  }

  @override
  String get teamRemove => 'Retirer';

  @override
  String teamRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String teamRemoveBody(String name) {
    return '$name n\'aura plus accès au secteur. Ses marques restent dans les rues.';
  }

  @override
  String get teamChangeSector => 'Changer de secteur';

  @override
  String teamCorbeille(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Corbeille · $count éléments',
      one: 'Corbeille · 1 élément',
      zero: 'Corbeille · vide',
    );
    return '$_temp0';
  }

  @override
  String teamStreetsHeader(int count) {
    return 'Rues ($count)';
  }

  @override
  String get teamStreetsHeaderCounting => 'Rues';

  @override
  String get teamAddStreetsHint =>
      'Sur la carte ou depuis la liste des communes';

  @override
  String get teamLeave => 'Quitter le secteur';

  @override
  String teamLeaveTitle(String number) {
    return 'Quitter le secteur $number ?';
  }

  @override
  String get teamLeaveBody =>
      'Pour revenir, il faudra le code et l\'accord d\'un membre.';

  @override
  String get teamLeaveConfirm => 'Quitter';

  @override
  String get teamDelete => 'Supprimer le secteur';

  @override
  String teamDeleteTitle(String number) {
    return 'Supprimer le secteur $number ?';
  }

  @override
  String get teamDeleteBody =>
      'Ses rues, ses tournées et son équipe seront effacées pour tout le monde. Impossible de revenir en arrière.';

  @override
  String teamDeleteTypeNumber(String number) {
    return 'Tapez $number pour confirmer';
  }

  @override
  String get teamDeleteConfirm => 'Supprimer';

  @override
  String get teamNoSector => 'Aucun secteur ouvert.';

  @override
  String get teamUnavailable =>
      'L\'équipe ne peut pas être affichée : le secteur n\'est pas sur ce téléphone, ou vous n\'en faites plus partie.';

  @override
  String get teamChanged => 'L\'équipe a changé entre-temps.';

  @override
  String get teamOffline => 'Pas de réseau. Réessayez une fois connecté.';

  @override
  String get recentJustNow => 'à l\'instant';

  @override
  String recentMinutes(int count) {
    return 'il y a $count min';
  }

  @override
  String recentHours(int count) {
    return 'il y a $count h';
  }

  @override
  String get recentYesterday => 'hier';

  @override
  String recentDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String get corbeilleIntro =>
      'Les rues et numéros supprimés sont gardés 30 jours avec leurs statuts, puis supprimés définitivement.';

  @override
  String get corbeilleEmpty => 'La corbeille est vide.';

  @override
  String corbeilleNumberTitle(String number, String street) {
    return '$number $street';
  }

  @override
  String corbeilleStreetNumbers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numéros',
      one: '1 numéro',
      zero: 'aucun numéro',
    );
    return '$_temp0';
  }

  @override
  String corbeilleStreetDeletedBy(String name) {
    return 'supprimée par $name';
  }

  @override
  String corbeilleNumberDeletedBy(String name) {
    return 'supprimé par $name';
  }

  @override
  String get corbeilleSomeone => 'un membre';

  @override
  String get corbeilleRestore => 'Restaurer';

  @override
  String corbeilleRestoreSemantics(String item) {
    return 'Restaurer $item';
  }

  @override
  String get welcomeIntro =>
      'Notez chaque porte de votre secteur et suivez l\'avancement de l\'équipe en direct.';

  @override
  String get welcomeNameHelp => 'Visible par votre équipe.';

  @override
  String get createSectorAction => 'Créer un secteur';

  @override
  String get joinSectorAction => 'Rejoindre un secteur';

  @override
  String appTitleSemantics(String title) {
    return '$title. Mes secteurs';
  }

  @override
  String get accountSigningIn => 'Connexion au serveur…';

  @override
  String get accountOffline =>
      'Hors ligne : créer ou rejoindre un secteur demande le réseau.';

  @override
  String get createCentreLabel => 'Centre de secours';

  @override
  String get createCentreChoose => 'Choisir un centre de secours';

  @override
  String get createCentreNew => 'Nouveau centre de secours';

  @override
  String get createCentreNewName => 'Nom du centre';

  @override
  String createCentreKnown(String name) {
    return '$name existe déjà.';
  }

  @override
  String get createCentreNewAdd => 'Ajouter';

  @override
  String createCentreTooLong(int max) {
    return 'Nom limité à $max caractères.';
  }

  @override
  String createYearOfCentre(String year) {
    return '$year (celle du CS)';
  }

  @override
  String get createNumberLabel => 'N° de secteur';

  @override
  String createNumberInvalid(int max) {
    return 'Un numéro de 1 à $max.';
  }

  @override
  String get createYearLabel => 'Année';

  @override
  String createYearInvalid(int first, int last) {
    return 'Une année de $first à $last.';
  }

  @override
  String get createAction => 'Créer';

  @override
  String createTakenTitle(String number, String centre) {
    return 'Le secteur $number du $centre existe déjà.';
  }

  @override
  String get createTakenBody =>
      'Demandez le code ou le QR code à la personne qui l\'a créée.';

  @override
  String get createJoinWithCode => 'Rejoindre avec un code';

  @override
  String get onboardingOffline => 'Pas de réseau. Réessayez une fois connecté.';

  @override
  String createReady(String number, String centre) {
    return 'Secteur $number · $centre est prêt. Montrez ce code à l\'équipe.';
  }

  @override
  String get createContinue => 'Continuer';

  @override
  String get joinScan => 'Scanner le QR code';

  @override
  String get joinOrType => 'ou saisir le code';

  @override
  String get joinCodeSecondSemantics => 'Code, suite';

  @override
  String get joinInvalidCharacter =>
      'Un code n\'a que des lettres et des chiffres, sans 0, O, 1, I ni L.';

  @override
  String get joinScanRefused => 'Ce QR code n\'est pas celui d\'un secteur.';

  @override
  String get joinUnknownCode =>
      'Aucun secteur n\'a ce code. Vérifiez-le auprès de la personne qui vous l\'a donné.';

  @override
  String get joinLookupOffline =>
      'Pas de réseau : le secteur ne peut pas être affiché.';

  @override
  String joinPreviewTitle(String number, String centre) {
    return 'Secteur $number · $centre';
  }

  @override
  String joinPreviewCampaign(String year) {
    return 'Campagne $year';
  }

  @override
  String get joinRequest => 'Demander à rejoindre';

  @override
  String get joinAlreadyJoined => 'Ce secteur est déjà dans « Mes secteurs ».';

  @override
  String get scannerHint => 'Visez le QR code du secteur.';

  @override
  String get scannerUnavailable =>
      'L\'appareil photo n\'est pas disponible. Saisissez le code à la main.';

  @override
  String get joinPendingBody =>
      'Un membre du secteur doit vous accepter. Demandez-le à la personne qui vous a donné le code.';

  @override
  String get joinPendingOpensItself =>
      'Cet écran s\'ouvrira tout seul sur le secteur dès que vous serez accepté.';

  @override
  String get joinPendingSemantics => 'Demande en attente';

  @override
  String get joinPendingCancel => 'Annuler la demande';

  @override
  String get joinRefused => 'Demande refusée';

  @override
  String sectorRemoved(String number) {
    return 'Vous avez été retiré du secteur $number.';
  }

  @override
  String sectorDeleted(String number) {
    return 'Le secteur $number a été supprimé.';
  }

  @override
  String sectorAdminRevoked(String number) {
    return 'Vous n\'êtes plus administrateur : le secteur $number est retiré de Mes secteurs.';
  }

  @override
  String get deviceIdLabel => 'Identifiant de l\'appareil';

  @override
  String get deviceIdIsAdmin => 'Administrateur';

  @override
  String get deviceIdIsSuperAdmin => 'Super administrateur';

  @override
  String get deviceIdCopy => 'Copier l\'identifiant de l\'appareil';

  @override
  String get deviceIdCopied => 'Identifiant copié';

  @override
  String get deviceIdNoAccount =>
      'Pas encore de compte : connectez-vous au réseau.';

  @override
  String get mySectorsAll => 'Tous les secteurs';

  @override
  String mySectorsVisited(String centre) {
    return '$centre · administrateur';
  }

  @override
  String mySectorsVisitedSemantics(String title, String centre) {
    return '$title, $centre, administrateur, ouvrir';
  }

  @override
  String mySectorsVisitedOpenSemantics(String title, String centre) {
    return '$title, $centre, administrateur, secteur ouvert';
  }

  @override
  String mySectorsUnavailable(String centre) {
    return '$centre · Disponible avec réseau';
  }

  @override
  String mySectorsUnavailableSemantics(String title, String centre) {
    return '$title, $centre, disponible avec réseau';
  }

  @override
  String allSectorsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secteurs',
      one: '1 secteur',
      zero: 'aucun secteur',
    );
    return 'Administrateur · $_temp0';
  }

  @override
  String allSectorsMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
      zero: 'Aucun membre',
    );
    return '$_temp0';
  }

  @override
  String allSectorsMine(String members) {
    return '$members · vous en êtes membre';
  }

  @override
  String allSectorsWaiting(String details, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes en attente',
      one: '1 demande en attente',
    );
    return '$details · $_temp0';
  }

  @override
  String allSectorsRowSemantics(String title, String details) {
    return '$title, $details, ouvrir';
  }

  @override
  String get allSectorsOffline =>
      'Pas de réseau : la liste ne peut pas être affichée.';

  @override
  String get notAdminAnyMore => 'Vous n\'êtes plus administrateur.';

  @override
  String get allSectorsHint =>
      '« Gérer le CS » : la campagne de tous ses secteurs. Ouvrez un secteur pour son code, son équipe, ses rues.';

  @override
  String get allSectorsEmpty => 'Aucun secteur pour l\'instant.';

  @override
  String get adminBannerTitle => 'Administrateur · pas membre';

  @override
  String get adminBannerBody =>
      'Vous n\'êtes pas dans l\'équipe de ce secteur.';

  @override
  String get adminBannerJoin => 'Rejoindre';

  @override
  String get teamForgetVisit => 'Retirer de Mes secteurs';

  @override
  String get corbeilleAdmin => 'un administrateur';

  @override
  String get mapLabel => 'Carte du secteur';

  @override
  String get mapLocateMe => 'Me localiser';

  @override
  String get mapLocationServiceOff =>
      'La localisation du téléphone est désactivée.';

  @override
  String get mapLocationRefused =>
      'Autorisez la localisation pour vous situer sur la carte.';

  @override
  String get mapLocationRefusedForever =>
      'La localisation est refusée pour l\'application. Autorisez-la dans les réglages.';

  @override
  String get mapLocationSettings => 'Réglages';

  @override
  String get mapPositionUnavailable =>
      'Position introuvable pour l\'instant. Réessayez dans un moment.';

  @override
  String get galleryMap => 'Carte';

  @override
  String get galleryOpenMap => 'Ouvrir la carte';

  @override
  String get galleryMapSelectRoad => 'Sélectionner une route';

  @override
  String galleryMapStreetTapped(String street) {
    return 'Rue touchée : $street';
  }

  @override
  String galleryMapTapped(String latitude, String longitude) {
    return 'Touché en $latitude, $longitude';
  }

  @override
  String get communesLabel => 'Communes';

  @override
  String get communeAddHint => 'Ajouter une commune…';

  @override
  String communeRemove(String name) {
    return 'Retirer $name';
  }

  @override
  String teamCommunesHeader(int count) {
    return 'Communes ($count)';
  }

  @override
  String get teamAddCommune => 'Ajouter une commune';

  @override
  String get teamCommuneAlreadyIn => 'Cette commune est déjà dans le secteur.';

  @override
  String teamTooManyCommunes(int max) {
    return 'Un secteur a au plus $max communes.';
  }

  @override
  String get addStreetsTitle => 'Ajouter des rues';

  @override
  String get addStreetsModes => 'Ajouter depuis';

  @override
  String get addStreetsMapTab => 'Carte';

  @override
  String get addStreetsListTab => 'Liste';

  @override
  String get alreadyInSector => 'déjà dans le secteur';

  @override
  String addButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count rues',
      one: 'Ajouter 1 rue',
      zero: 'Ajouter',
    );
    return '$_temp0';
  }

  @override
  String addProgress(int done, int total) {
    return 'Ajout en cours… $done/$total';
  }

  @override
  String addDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues ajoutées au secteur',
      one: '1 rue ajoutée au secteur',
      zero: 'Aucune nouvelle rue',
    );
    return '$_temp0';
  }

  @override
  String addDoneAndRestored(int added, int restored) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added rues ajoutées',
      one: '1 rue ajoutée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored restaurées',
      one: '1 restaurée',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String addPartial(int added, int failed, String reason) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added rues ajoutées',
      one: '1 rue ajoutée',
      zero: 'Aucune rue ajoutée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed en échec',
      one: '1 en échec',
    );
    return '$_temp0, $_temp1. $reason Les rues encore cochées restent à ajouter.';
  }

  @override
  String homeStreets(int done, int total) {
    return 'Rues · $done/$total';
  }

  @override
  String homeStreetsSemantics(int done, int total) {
    return 'Rues, $done sur $total faits';
  }

  @override
  String get homeNoStreet => 'Aucune rue dans le secteur pour l\'instant.';

  @override
  String get homePanelExpand => 'Afficher toute la liste';

  @override
  String get homePanelReduce => 'Réduire la liste';

  @override
  String get mapLegend => 'Légende';

  @override
  String get mapLegendShow => 'Afficher la légende';

  @override
  String get mapLegendHide => 'Masquer la légende';

  @override
  String get mapLegendStreetDone => 'faite';

  @override
  String get mapLegendStreetPartial => 'en partie';

  @override
  String get mapLegendStreetToDo => 'à faire';

  @override
  String get addStreetsSearchHint => 'Rechercher une rue';

  @override
  String get addStreetsSearchClear => 'Effacer la recherche';

  @override
  String get addStreetsSearchNone => 'Aucune rue trouvée.';

  @override
  String get addStreetsSearchNoNetwork =>
      'Connexion nécessaire pour chercher une rue.';

  @override
  String get addStreetsSearchError =>
      'Impossible de chercher une rue pour l\'instant. Réessayez plus tard.';

  @override
  String get streetCardClose => 'Fermer';

  @override
  String streetCardProgress(int done, int total) {
    return '$done/$total faits';
  }

  @override
  String streetCardProgressSemantics(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String get streetCardOpen => 'Ouvrir';

  @override
  String get streetCardInSector => 'Dans le secteur';

  @override
  String get manualTitle => 'Rue à la main';

  @override
  String get manualName => 'Nom de la rue';

  @override
  String get manualCommune => 'Commune';

  @override
  String get manualNoCommune =>
      'Le secteur n\'a pas encore de commune : cherchez celle de la rue.';

  @override
  String get manualFrom => 'Du n°';

  @override
  String get manualTo => 'Au n°';

  @override
  String get manualSides => 'Côtés';

  @override
  String get manualBothSides => 'Les deux';

  @override
  String get manualOddSide => 'Impairs';

  @override
  String get manualEvenSide => 'Pairs';

  @override
  String get manualExtras => 'Numéros en plus';

  @override
  String get manualExtrasHelper => 'Séparés par des virgules.';

  @override
  String get manualOffline =>
      'Fonctionne sans réseau. La rue n\'aura pas de tracé sur la carte.';

  @override
  String get manualAdd => 'Ajouter la rue';

  @override
  String manualAdded(String name) {
    return '« $name » ajoutée au secteur.';
  }

  @override
  String get roundStart => 'Commencer une tournée';

  @override
  String get roundAlreadyOnElsewhere =>
      'Une tournée est déjà en cours dans un autre secteur.';

  @override
  String get markingNeedsRound =>
      'Commencez une tournée pour marquer les maisons.';

  @override
  String get markingStartRound => 'Commencer';

  @override
  String get markingMembersOnly =>
      'Seuls les membres en tournée marquent les maisons.';

  @override
  String get roundElapsedJustStarted => 'moins d\'une minute';

  @override
  String roundElapsedMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String roundElapsedHours(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String roundElapsedWholeHours(int hours) {
    return '$hours h';
  }

  @override
  String roundBandSince(String elapsed) {
    return 'En tournée · $elapsed';
  }

  @override
  String roundBandTotals(String totals) {
    return '$totals ›';
  }

  @override
  String roundBandSpoken(String elapsed, int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En tournée depuis $elapsed, $count dons, $amount. Voir les dons',
      one: 'En tournée depuis $elapsed, $count don, $amount. Voir les dons',
    );
    return '$_temp0';
  }

  @override
  String roundTotals(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dons · $amount',
      one: '$count don · $amount',
    );
    return '$_temp0';
  }

  @override
  String get roundFinish => 'Terminer';

  @override
  String get roundFinishSpoken => 'Terminer la tournée';

  @override
  String amountEuros(int euros) {
    final intl.NumberFormat eurosNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String eurosString = eurosNumberFormat.format(euros);

    return '$eurosString €';
  }

  @override
  String amountEurosCents(int euros, String cents) {
    final intl.NumberFormat eurosNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String eurosString = eurosNumberFormat.format(euros);

    return '$eurosString,$cents €';
  }

  @override
  String amountInputCents(int euros, String cents) {
    return '$euros,$cents';
  }

  @override
  String get donationStepTitle => 'Montant du don';

  @override
  String get donationCancelHouse => 'Annuler : la maison reprend son statut';

  @override
  String get donationCancelDoor => 'Annuler : la porte reprend son statut';

  @override
  String get paymentMethodGroup => 'Moyen de paiement';

  @override
  String get paymentCash => 'Espèces';

  @override
  String get paymentCheque => 'Chèque';

  @override
  String get paymentCard => 'Carte';

  @override
  String get paymentCardLong => 'Carte bancaire';

  @override
  String get paymentCheques => 'Chèques';

  @override
  String get donationOtherAmount => 'Autre montant';

  @override
  String get donationFreeCalendar => 'Calendrier offert';

  @override
  String get amountLabel => 'Montant';

  @override
  String get amountSuffix => '€';

  @override
  String get amountHint => 'Par exemple 7,50';

  @override
  String get amountEmpty => 'Écrivez un montant.';

  @override
  String get amountNotValid => 'Entrez un montant valide.';

  @override
  String get amountTooManyDecimals => 'Deux chiffres après la virgule au plus.';

  @override
  String get amountTooLarge => '1 000 € au plus par don.';

  @override
  String get donationValidate => 'Valider';

  @override
  String donationPaid(String amount, String method) {
    return '$amount en $method';
  }

  @override
  String get paymentCashWord => 'espèces';

  @override
  String get paymentChequeWord => 'chèque';

  @override
  String get paymentCardWord => 'carte';

  @override
  String get donationFreeWord => 'calendrier offert';

  @override
  String houseDoneWithDonation(String number, String donation) {
    return 'N° $number fait · $donation';
  }

  @override
  String doorDoneWithDonation(String label, String donation) {
    return 'Porte $label : fait · $donation';
  }

  @override
  String houseDonationAdded(String number, String donation) {
    return 'N° $number · $donation ajouté';
  }

  @override
  String doorDonationAdded(String label, String donation) {
    return 'Porte $label · $donation ajouté';
  }

  @override
  String houseDonationAddedNoCalendar(String number, String donation) {
    return 'N° $number · $donation ajouté, calendrier non compté';
  }

  @override
  String doorDonationAddedNoCalendar(String label, String donation) {
    return 'Porte $label · $donation ajouté, calendrier non compté';
  }

  @override
  String markedWithDonationsTakenOut(String marked, String takenOut) {
    return '$marked · $takenOut';
  }

  @override
  String donationTakenOutPaid(String donation) {
    return 'son don de $donation est retiré de la tournée';
  }

  @override
  String get donationTakenOutFree =>
      'son calendrier offert est retiré de la tournée';

  @override
  String donationsTakenOut(int count, String amount) {
    return 'ses $count dons ($amount) sont retirés de la tournée';
  }

  @override
  String get addDonation => 'Ajouter un don';

  @override
  String get donsTitle => 'Dons de la tournée';

  @override
  String get donsEmpty => 'Aucun don pour l\'instant.';

  @override
  String get donationNewTitle => 'Nouveau don';

  @override
  String get donationEditTitle => 'Modifier le don';

  @override
  String get donationRemove => 'Supprimer ce don';

  @override
  String get recapTitle => 'Bilan de la tournée';

  @override
  String recapWhen(DateTime day, String start, String end) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMMEEEEd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString, de $start à $end';
  }

  @override
  String clockTime(int hour, String minute) {
    return '$hour h $minute';
  }

  @override
  String clockTimeWhole(int hour) {
    return '$hour h';
  }

  @override
  String recapHouses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'maisons visitées',
      one: 'maison visitée',
    );
    return '$_temp0';
  }

  @override
  String recapDons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dons',
      one: 'don',
    );
    return '$_temp0';
  }

  @override
  String recapFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'calendriers offerts',
      one: 'calendrier offert',
    );
    return '$_temp0';
  }

  @override
  String get recapMoney => 'Argent récolté';

  @override
  String donCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dons',
      one: '$count don',
    );
    return '$_temp0';
  }

  @override
  String get recapTotal => 'Total';

  @override
  String get recapSeeDons => 'Voir les dons';

  @override
  String get recapValidate => 'Valider la tournée';

  @override
  String get recapContinue => 'Continuer la tournée';

  @override
  String get recapConfirmTitle => 'Valider la tournée ?';

  @override
  String get recapConfirmBody => 'Vous ne pourrez plus la modifier.';

  @override
  String get recapConfirmOk => 'Valider';

  @override
  String get recapAbandon => 'Abandonner la tournée';

  @override
  String get recapAbandonTitle => 'Abandonner la tournée ?';

  @override
  String get recapAbandonBody =>
      'Ses dons seront perdus. Les maisons marquées restent marquées.';

  @override
  String get recapAbandonOk => 'Abandonner';

  @override
  String collecteTitle(String campaign) {
    return 'Collecte $campaign';
  }

  @override
  String teamCollecteRaised(String amount) {
    return '$amount récoltés';
  }

  @override
  String teamCollecteDons(String dons, int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds tournées',
      one: '$rounds tournée',
    );
    return '$dons en $_temp0';
  }

  @override
  String teamCollecteSpoken(String title, String raised, String dons) {
    return '$title : $raised, $dons';
  }

  @override
  String collecteSubtitle(String number) {
    return 'Secteur $number · tournées validées';
  }

  @override
  String collecteTotalHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total des $count tournées',
      one: 'Total de la tournée',
      zero: 'Total des tournées',
    );
    return '$_temp0';
  }

  @override
  String get collecteFree => 'Calendriers offerts';

  @override
  String get collecteRoundsHeader => 'Tournées';

  @override
  String collecteRoundWhen(DateTime day, DateTime start, DateTime end) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dayString = dayDateFormat.format(day);
    final intl.DateFormat startDateFormat = intl.DateFormat.Hm(localeName);
    final String startString = startDateFormat.format(start);
    final intl.DateFormat endDateFormat = intl.DateFormat.Hm(localeName);
    final String endString = endDateFormat.format(end);

    return '$dayString · $startString → $endString';
  }

  @override
  String collecteRoundLine(int houses, String dons) {
    String _temp0 = intl.Intl.pluralLogic(
      houses,
      locale: localeName,
      other: '$houses maisons',
      one: '$houses maison',
    );
    return '$_temp0, $dons';
  }

  @override
  String collecteRoundShow(String when, String amount) {
    return '$when, $amount, afficher le détail';
  }

  @override
  String collecteRoundHide(String when, String amount) {
    return '$when, $amount, masquer le détail';
  }

  @override
  String get collecteFooter =>
      'Les dons ne sont jamais associés à une adresse.';

  @override
  String collecteCorrectedOn(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '✎ Corrigée le $dayString';
  }

  @override
  String collecteToMark(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '⚠ $count maisons à marquer',
      one: '⚠ $count maison à marquer',
    );
    return '$_temp0';
  }

  @override
  String get collecteMarkHouse => 'Marquer une maison';

  @override
  String collecteMarkHouseSpoken(String when) {
    return 'Marquer une maison oubliée de la tournée du $when';
  }

  @override
  String get collecteIgnore => 'Ignorer';

  @override
  String collecteIgnoreSpoken(String when) {
    return 'Ignorer une maison à marquer de la tournée du $when';
  }

  @override
  String collecteSeeDons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count dons',
      one: 'Voir le don',
      zero: 'Voir les dons',
    );
    return '$_temp0';
  }

  @override
  String get collecteListDiffers =>
      'La liste des dons ne correspond plus aux totaux.';

  @override
  String get collecteCorrect => '✎ Corriger';

  @override
  String collecteCorrectSpoken(String when) {
    return 'Corriger la tournée du $when';
  }

  @override
  String get correctionSaved => 'Correction enregistrée.';

  @override
  String get correctTitle => 'Corriger la tournée';

  @override
  String correctSubtitle(String when, int houses) {
    String _temp0 = intl.Intl.pluralLogic(
      houses,
      locale: localeName,
      other: '$houses maisons',
      one: '$houses maison',
    );
    return '$when · $_temp0';
  }

  @override
  String get correctTabsLabel => 'Corriger';

  @override
  String get correctTabDons => 'Don par don';

  @override
  String get correctTabTotals => 'Totaux';

  @override
  String correctDonsLine(String totals) {
    return '$totals · touchez un don pour le changer.';
  }

  @override
  String get correctSave => 'Enregistrer';

  @override
  String get correctCount => 'Dons';

  @override
  String get correctAmount => 'Montant';

  @override
  String correctCountSpoken(String method) {
    return 'Dons en $method';
  }

  @override
  String correctAmountSpoken(String method) {
    return 'Montant en $method';
  }

  @override
  String get correctTotalsHelp =>
      'Les maisons visitées et les heures ne changent pas. La liste des dons reste telle quelle et sera signalée si elle ne correspond plus.';

  @override
  String correctAmountMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Un montant pour $count dons.',
      one: 'Un montant pour $count don.',
    );
    return '$_temp0';
  }

  @override
  String correctCountMissing(String amount) {
    return 'Au moins 1 don pour $amount.';
  }

  @override
  String get correctTooMany => '9 999 au plus.';

  @override
  String get correctConfirmTitle => 'Corriger la tournée ?';

  @override
  String correctConfirmBody(String before, String after) {
    return 'Total : $before\n→ $after';
  }

  @override
  String correctConfirmTotal(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dons, $amount',
      one: '$count don, $amount',
    );
    return '$_temp0';
  }

  @override
  String correctConfirmFree(int before, int after) {
    return 'Calendriers offerts : $before → $after';
  }

  @override
  String get correctConfirmAside =>
      'Tout le secteur verra les nouveaux chiffres.';

  @override
  String get correctConfirmOk => 'Corriger';

  @override
  String get whichHouseTitle => 'Quelle maison ?';

  @override
  String whichHouseSubtitle(DateTime day, int count) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dayString = dayDateFormat.format(day);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maisons à marquer',
      one: '$count maison à marquer',
    );
    return 'Tournée du $dayString · $_temp0';
  }

  @override
  String get whichHouseInfo =>
      'Choisissez la rue de la maison oubliée, puis touchez la maison.';

  @override
  String forgottenStreetSubtitle(String commune, int done, int total) {
    return '$commune · $done/$total';
  }

  @override
  String get forgottenStreetInfo =>
      'Touchez la maison oubliée : elle sera marquée ✓ Fait.';

  @override
  String forgottenHouseDone(String number) {
    return 'N° $number : déjà marquée ✓.';
  }

  @override
  String forgottenHouseRefused(String number) {
    return 'N° $number : déjà marquée ⊘.';
  }

  @override
  String forgottenDoorDone(String door) {
    return 'Porte $door : déjà marquée ✓.';
  }

  @override
  String forgottenDoorRefused(String door) {
    return 'Porte $door : déjà marquée ⊘.';
  }

  @override
  String forgottenHouseMarked(String number, String street) {
    return 'N° $number $street marquée ✓.';
  }

  @override
  String forgottenDoorMarked(String door, String number, String street) {
    return 'Porte $door du $number $street marquée ✓.';
  }

  @override
  String get collecteUnavailable => 'La collecte ne peut pas être affichée.';

  @override
  String get collecteUnsentLeftOut => 'Sans les tournées pas encore envoyées.';

  @override
  String collecteUnsentHeader(int count) {
    return 'Pas encore envoyées ($count)';
  }

  @override
  String get collecteUnsentWaiting => '⏳ En attente d\'envoi';

  @override
  String get collecteUnsentRefused => '⚠ Refusée par le serveur';

  @override
  String collecteUnsentShow(String when, String amount, String state) {
    return '$when, $amount, $state, afficher le détail';
  }

  @override
  String collecteUnsentHide(String when, String amount, String state) {
    return '$when, $amount, $state, masquer le détail';
  }

  @override
  String get collecteUnsentWaitingSpoken => 'en attente d\'envoi';

  @override
  String get collecteUnsentRefusedSpoken => 'refusée par le serveur';

  @override
  String collecteRetrySpoken(String when) {
    return 'Réessayer d\'envoyer la tournée du $when';
  }

  @override
  String get collecteErase => 'Effacer';

  @override
  String collecteEraseSpoken(String when) {
    return 'Effacer la tournée du $when';
  }

  @override
  String get collecteEraseTitle => 'Effacer la tournée ?';

  @override
  String get collecteEraseBody =>
      'Ses chiffres seront perdus : la collecte ne la comptera jamais.';

  @override
  String get collecteEraseOk => 'Effacer';

  @override
  String get roundsUnreadable =>
      'Les tournées gardées sur ce téléphone n\'ont pas pu être relues : leurs dons sont perdus.';

  @override
  String get addStreetsPickHint =>
      'Touchez les rues à ajouter ou tracez une zone.';

  @override
  String addStreetsPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues sélectionnées',
      one: '1 rue sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String addStreetsPickedFacts(String commune, String numbers) {
    return '$commune · $numbers';
  }

  @override
  String addStreetsNumbers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numéros',
      one: '1 numéro',
      zero: 'aucun numéro',
    );
    return '$_temp0';
  }

  @override
  String addStreetsNumbersOf(int kept, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: '$kept numéros',
      one: '1 numéro',
      zero: 'aucun numéro',
    );
    return '$_temp0 sur $total';
  }

  @override
  String addStreetsUntick(String name) {
    return 'Retirer $name';
  }

  @override
  String get addStreetsFold => 'Réduire la sélection';

  @override
  String get addStreetsUnfold => 'Afficher la sélection';

  @override
  String get addStreetsLookingUp => 'Recherche de la rue…';

  @override
  String addStreetsAlreadyIn(String name) {
    return '$name est déjà dans le secteur.';
  }

  @override
  String addStreetsStreetDeleted(String name) {
    return '$name supprimée';
  }

  @override
  String get addStreetsNoNetwork =>
      'Connexion nécessaire pour ajouter une rue.';

  @override
  String get addStreetsNoStreetHere => 'Aucune rue connue ici.';

  @override
  String get addStreetsServiceError =>
      'Impossible d\'ajouter des rues pour l\'instant. Réessayez plus tard.';

  @override
  String get addStreetsManualAction => 'Saisir à la main';

  @override
  String get addStreetsManualLink =>
      'Rue absente de la carte ? Saisir à la main';

  @override
  String addStreetsAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rues n\'ont pas pu être ajoutées : la Base Adresse Nationale donne des numéros incohérents. Saisissez-les à la main.',
      one: '1 rue n\'a pas pu être ajoutée : la Base Adresse Nationale donne des numéros incohérents. Saisissez-la à la main.',
    );
    return '$_temp0';
  }

  @override
  String addStreetsAddFailedNoNetwork(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues n\'ont pas pu être ajoutées : connexion nécessaire.',
      one: '1 rue n\'a pas pu être ajoutée : connexion nécessaire.',
    );
    return '$_temp0';
  }

  @override
  String addStreetsAddFailedService(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Impossible d\'ajouter $count rues pour l\'instant. Réessayez plus tard.',
      one: 'Impossible d\'ajouter 1 rue pour l\'instant. Réessayez plus tard.',
    );
    return '$_temp0';
  }

  @override
  String get addStreetsZone => 'Zone';

  @override
  String get addStreetsZoneStart => 'Sélectionner une zone';

  @override
  String get addStreetsZoneStop => 'Zone en cours, annuler';

  @override
  String get addStreetsZoneHint =>
      'Faites glisser le doigt sur la carte pour tracer une zone.';

  @override
  String get addStreetsZoneLooking => 'Recherche des rues de la zone…';

  @override
  String addStreetsZoneStreets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues dans la zone',
      one: '1 rue dans la zone',
      zero: 'Aucune rue dans la zone',
    );
    return '$_temp0';
  }

  @override
  String get addStreetsZoneInSector => 'Déjà dans le secteur';

  @override
  String get addStreetsZoneNoAddress => 'Aucune adresse connue';

  @override
  String addStreetsZoneTooLarge(int max) {
    return 'Zone trop grande : $max rues au plus.';
  }

  @override
  String get streetPartWhole => 'Toute la rue';

  @override
  String get streetPartNothing => 'Aucun numéro';

  @override
  String get streetPartOddAll => 'tous les impairs';

  @override
  String get streetPartEvenAll => 'tous les pairs';

  @override
  String streetPartOddRange(int from, int to) {
    return 'impairs $from–$to';
  }

  @override
  String streetPartEvenRange(int from, int to) {
    return 'pairs $from–$to';
  }

  @override
  String streetPartOddOne(int number) {
    return 'impair $number';
  }

  @override
  String streetPartEvenOne(int number) {
    return 'pair $number';
  }

  @override
  String streetPartBothSides(String odd, String even) {
    return '$odd · $even';
  }

  @override
  String get streetPartTitle => 'Partie de la rue';

  @override
  String get streetPartClose => 'Fermer';

  @override
  String streetPartSubtitle(String name, int lowest, int highest) {
    return '$name · n° $lowest à $highest';
  }

  @override
  String get streetPartSides => 'Côté';

  @override
  String get streetPartSideBoth => 'Les deux';

  @override
  String get streetPartSideOdd => 'Impairs';

  @override
  String get streetPartSideEven => 'Pairs';

  @override
  String streetPartKept(int kept, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: '$kept numéros gardés sur $total',
      one: '1 numéro gardé sur $total',
      zero: 'Aucun numéro gardé sur $total',
    );
    return '$_temp0';
  }

  @override
  String get streetPartWholeAction => 'Toute la rue';

  @override
  String get streetPartNothingAction => 'Rien';

  @override
  String get streetPartAllOdd => 'Tous les impairs';

  @override
  String get streetPartNoOdd => 'Aucun impair';

  @override
  String get streetPartAllEven => 'Tous les pairs';

  @override
  String get streetPartNoEven => 'Aucun pair';

  @override
  String get streetPartValidate => 'Valider';

  @override
  String streetPartBetween(int before, int after) {
    return 'entre $before et $after';
  }

  @override
  String streetPartBefore(int number) {
    return 'avant le $number';
  }

  @override
  String streetPartAfter(int number) {
    return 'après le $number';
  }

  @override
  String streetPartFirstMark(String place) {
    return 'Première marque, $place';
  }

  @override
  String streetPartLastMark(String place) {
    return 'Dernière marque, $place';
  }

  @override
  String get streetPartMap => 'Carte de la rue';

  @override
  String get streetPartFrom => 'Du n°';

  @override
  String get streetPartTo => 'Au n°';

  @override
  String streetPartRowSemantics(String part) {
    return 'Partie de la rue : $part';
  }

  @override
  String get streetPartConfirmTitle => 'Changer la partie de la rue ?';

  @override
  String streetPartConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count numéros ont des marques. Ils partent avec elles à la Corbeille.',
      one: '1 numéro a des marques. Il part avec elles à la Corbeille.',
    );
    return '$_temp0';
  }

  @override
  String get streetPartConfirmOk => 'Changer';

  @override
  String get streetPartNoNetwork =>
      'Connexion nécessaire pour lire les numéros de la rue.';

  @override
  String get streetPartUnavailable =>
      'Impossible de lire les numéros de la rue pour l\'instant. Réessayez plus tard.';

  @override
  String streetPartSharedOne(String number, int sector, String centre) {
    return 'Le $number est aussi dans le secteur $sector$centre.';
  }

  @override
  String streetPartSharedSome(
    String numbers,
    String last,
    int sector,
    String centre,
  ) {
    return '$numbers et le $last sont aussi dans le secteur $sector$centre.';
  }

  @override
  String streetPartSharedMany(int count, int sector, String centre) {
    return '$count numéros sont aussi dans le secteur $sector$centre.';
  }

  @override
  String streetPartSharedFirst(String number) {
    return 'Le $number';
  }

  @override
  String streetPartSharedNext(String number) {
    return ', le $number';
  }

  @override
  String streetPartSharedCentre(String centre) {
    return ' ($centre)';
  }

  @override
  String otherSectorLabel(int sector) {
    return 'Secteur $sector';
  }

  @override
  String otherSectorPart(int sector, String centre, String part) {
    return 'Secteur $sector$centre : $part';
  }

  @override
  String get unreadableStreetLabel => 'Illisible';

  @override
  String get unreadableStreetNoName => 'Rue illisible';

  @override
  String unreadableStreetSemantics(String name) {
    return '$name, illisible';
  }

  @override
  String get unreadableStreetBody =>
      'Cette rue ne peut pas être lue : ses données sont abîmées. Elle n\'apparaît ni sur la carte ni dans les totaux.';

  @override
  String get unreadableStreetAdminHint =>
      'Un administrateur peut la supprimer, puis l\'ajouter de nouveau.';

  @override
  String get unreadableStreetAdminsOnly => 'Administrateurs seulement';

  @override
  String get teamRemoveRenewCode => 'Changer aussi le code';

  @override
  String teamRemoveRenewCodeHint(String name) {
    return '$name connaît le code actuel.';
  }

  @override
  String get teamNameTaken =>
      'Ce prénom est déjà pris dans ce secteur. Changez-le dans Paramètres pour rejoindre.';

  @override
  String joinNameTaken(String name) {
    return '« $name » est déjà pris dans ce secteur. Choisissez le nom que l\'équipe verra ici.';
  }

  @override
  String get joinSectorNameLabel => 'Votre nom dans ce secteur';

  @override
  String joinOtherSectorsKeep(String name) {
    return 'Vos autres secteurs gardent « $name ».';
  }

  @override
  String joinPreviewCode(String code) {
    return 'Code $code';
  }

  @override
  String get settingsSectorNames => 'Vos noms par secteur';

  @override
  String nameKeptIn(String name, String number, String kept) {
    return '« $name » est déjà pris dans le secteur $number : vous y gardez « $kept ».';
  }

  @override
  String get nameKeptElsewhere => 'Il est enregistré partout ailleurs.';

  @override
  String nameSectorFieldLabel(String number) {
    return 'Votre nom dans le secteur $number';
  }

  @override
  String nameTakenThere(String name, String number) {
    return '« $name » est déjà pris dans le secteur $number.';
  }

  @override
  String get nameOffline => 'Pas de réseau. Réessayez une fois connecté.';

  @override
  String comeBacksTitle(int count) {
    return 'À repasser ($count)';
  }

  @override
  String comeBacksRowSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maisons',
      one: '1 maison',
    );
    return 'À repasser, $_temp0';
  }

  @override
  String comeBacksNext(String when) {
    return 'Prochain : $when';
  }

  @override
  String get comeBacksRingLegend => 'vous recevrez un rappel';

  @override
  String get comeBacksAnyTime => 'À tout moment';

  @override
  String comeBacksDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat(
      'EEEE d MMM',
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String get comeBacksFooter => 'Touchez une maison pour la voir dans sa rue.';

  @override
  String get comeBacksNone => 'Plus aucune maison à repasser.';

  @override
  String comeBackAddress(String number, String street) {
    return '$number $street';
  }

  @override
  String comeBackDoorAddress(String door, String number, String street) {
    return 'Porte $door · $number $street';
  }

  @override
  String get comeBackByMe => 'par vous';

  @override
  String comeBackByMember(String name) {
    return 'par $name';
  }

  @override
  String get comeBackNoHourDetail => 'pas d\'heure';

  @override
  String comeBackDetails(String first, String second) {
    return '$first · $second';
  }

  @override
  String comeBackRowSemantics(String first, String second) {
    return '$first, $second';
  }

  @override
  String comeBackRowRings(String row) {
    return '$row, rappel prévu';
  }

  @override
  String comeBackRingHint(String number, String when) {
    return 'N° $number · repasser $when';
  }

  @override
  String comeBackRingHintPast(String number, String when) {
    return 'N° $number · $when';
  }

  @override
  String comeBackRingHintAnyTime(String number) {
    return 'N° $number · à repasser';
  }

  @override
  String get settingsReminders => 'Rappels';

  @override
  String get settingsRemindersSwitch => 'Rappels pour repasser';

  @override
  String get settingsRemindersHelp =>
      '15 min avant l\'heure ; à 9 h quand il n\'y a pas d\'heure. Seulement les vôtres.';

  @override
  String get settingsRemindersBlocked => 'Bloqués par Android';

  @override
  String get settingsRemindersOpenSettings => 'Réglages';

  @override
  String get reminderChannelName => 'Rappels pour repasser';

  @override
  String get reminderChannelDescription =>
      'Les maisons où repasser : 15 min avant l\'heure, ou à 9 h le jour dit.';

  @override
  String reminderAtHour(int hour) {
    return 'Repasser vers $hour h';
  }

  @override
  String reminderOfDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maisons à repasser aujourd\'hui',
      one: '1 maison à repasser aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get settingsAdministration => 'Administration';

  @override
  String get settingsAdmins => 'Administrateurs';

  @override
  String get adminsSubtitle =>
      'Ils gèrent les centres de secours qui leur sont confiés.';

  @override
  String adminsYou(String name) {
    return '$name (vous)';
  }

  @override
  String get adminsNoName => 'Sans nom';

  @override
  String adminsJoin(String first, String next) {
    return '$first · $next';
  }

  @override
  String adminsComma(String first, String next) {
    return '$first, $next';
  }

  @override
  String adminsCentreAll(String centre) {
    return '$centre : tout';
  }

  @override
  String adminsCentrePermissions(String centre, String permissions) {
    return '$centre : $permissions';
  }

  @override
  String get adminsNoPermission => 'aucune permission';

  @override
  String get adminsAdd => 'Ajouter un administrateur';

  @override
  String adminsOptions(String name) {
    return 'Plus d\'actions pour $name';
  }

  @override
  String get adminsChange => 'Modifier';

  @override
  String get adminsRemove => 'Retirer';

  @override
  String adminsRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String adminsRemoveBody(String name, String centres) {
    return '$name ne pourra plus gérer $centres, mais restera membre de ses secteurs.';
  }

  @override
  String adminsRemoveBodyNoCentre(String name) {
    return '$name perdra son accès d\'administration, mais restera membre de ses secteurs.';
  }

  @override
  String get adminsRemoveAside =>
      'Effet immédiat, même sur son téléphone hors ligne dès qu\'il se reconnecte.';

  @override
  String adminsNi(String first, String last) {
    return '$first ni $last';
  }

  @override
  String get adminsRefused => 'Vous n\'êtes plus super administrateur.';

  @override
  String get adminsNoNetwork =>
      'Pas de réseau : rien n\'a changé. Réessayez une fois connecté.';

  @override
  String get adminsAlreadyAdmin => 'Cet appareil est déjà administrateur.';

  @override
  String get adminsGone => 'Cet administrateur a été retiré entre-temps.';

  @override
  String get adminsConsoleOnly =>
      'Ce compte ne se change que dans la console Firebase.';

  @override
  String get permissionCampaign => 'Campagne';

  @override
  String get permissionSectors => 'Secteurs';

  @override
  String get permissionTeams => 'Équipes';

  @override
  String get permissionStreets => 'Rues';

  @override
  String get permissionCampaignHint => 'terminer, démarrer l\'année';

  @override
  String get permissionSectorsHint => 'créer, supprimer, nouveau code';

  @override
  String get permissionTeamsHint => 'demandes, retirer, rejoindre sans code';

  @override
  String get permissionStreetsHint => 'couverture, hors CS, déplacer';

  @override
  String get adminFormNewTitle => 'Nouvel administrateur';

  @override
  String get adminFormSubtitle => 'Il ne gère que les centres cochés.';

  @override
  String get adminFormIdentifier => 'Identifiant de son appareil';

  @override
  String get adminFormIdentifierHelp =>
      'Sur son téléphone : Paramètres → Identifiant de l\'appareil.';

  @override
  String adminFormCheckLastFour(String lastFour) {
    return 'Vérifiez ensemble les 4 derniers caractères : $lastFour.';
  }

  @override
  String get adminFormMalformed =>
      'Ce n\'est pas un identifiant : copiez-le depuis Paramètres, sur son téléphone.';

  @override
  String get adminFormCopyIdentifier => 'Copier son identifiant';

  @override
  String get adminFormName => 'Nom';

  @override
  String adminFormNameTooLong(int max) {
    return 'Nom limité à $max caractères.';
  }

  @override
  String get adminFormAll => 'Tout';

  @override
  String adminFormAllSemantics(String centre) {
    return 'Tout pour $centre';
  }

  @override
  String get adminFormAddCentre => 'Ajouter un centre de secours';

  @override
  String adminFormAdd(String name) {
    return 'Ajouter $name';
  }

  @override
  String get adminFormAddNoName => 'Ajouter';

  @override
  String get adminFormSave => 'Enregistrer';

  @override
  String allSectorsCentre(String centre, int year) {
    return '$centre · $year';
  }

  @override
  String allSectorsCentreEnded(String centre, int year) {
    return '$centre · $year · terminée';
  }

  @override
  String get allSectorsCentreManage => 'Gérer le CS';

  @override
  String allSectorsCentreSemantics(String centre, int year) {
    return '$centre, campagne $year, gérer le centre';
  }

  @override
  String allSectorsCentreEndedSemantics(String centre, int year) {
    return '$centre, campagne $year terminée, gérer le centre';
  }

  @override
  String centreSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secteurs',
      one: '1 secteur',
      zero: 'aucun secteur',
    );
    return 'Centre de secours · $_temp0';
  }

  @override
  String get centreCampaignHeader => 'Campagne';

  @override
  String get centreRunning => 'En cours';

  @override
  String get centreEnded => 'Terminée';

  @override
  String centreRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tournées validées',
      one: '1 tournée validée',
      zero: 'Aucune tournée validée',
    );
    return '$_temp0';
  }

  @override
  String centreRoundsIn(String rounds, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $count secteurs',
      one: 'le secteur',
    );
    return '$rounds dans $_temp0.';
  }

  @override
  String centreEndedBy(String name, DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return 'Par $name, le $dayString';
  }

  @override
  String centreEndedOn(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return 'Le $dayString';
  }

  @override
  String get centreEndedFrozen => 'Plus aucune maison ne peut être marquée.';

  @override
  String centreEndedPrepare(int year) {
    return 'Préparez les secteurs pour $year (rues, parties, immeubles), puis démarrez : tout sera repris.';
  }

  @override
  String centreEnd(int year) {
    return 'Terminer $year';
  }

  @override
  String centreStart(int year) {
    return 'Démarrer $year';
  }

  @override
  String centreReopen(int year) {
    return 'Rouvrir $year';
  }

  @override
  String centreEndTitle(int year) {
    return 'Terminer $year ?';
  }

  @override
  String centreEndFrozen(int count, String centre) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $count secteurs',
      one: 'le secteur',
    );
    return 'Dans $_temp0 du $centre, plus personne ne pourra marquer de maison ni valider de tournée.';
  }

  @override
  String get centreEndRefused =>
      'Une tournée en cours ou pas encore envoyée sera refusée : prévenez les équipes avant.';

  @override
  String get centreEndSetupOpen =>
      'Vous pourrez encore modifier les rues, les parties et les secteurs.';

  @override
  String get centreEndConfirm => 'Terminer';

  @override
  String centreStartTitle(int year) {
    return 'Démarrer $year ?';
  }

  @override
  String centreStartKept(int year) {
    return 'Repris de $year';
  }

  @override
  String centreStartKeptSectors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secteurs, leurs membres et leurs codes',
      one: '1 secteur, ses membres et son code',
    );
    return '$_temp0';
  }

  @override
  String centreStartStreets(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString rues',
      one: '1 rue',
      zero: 'aucune rue',
    );
    return '$_temp0';
  }

  @override
  String centreStartNumbers(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString numéros',
      one: '1 numéro',
      zero: 'aucun numéro',
    );
    return '$_temp0';
  }

  @override
  String centreStartBuildings(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString immeubles',
      one: '1 immeuble',
      zero: 'aucun immeuble',
    );
    return '$_temp0';
  }

  @override
  String centreStartSetup(String streets, String numbers, String buildings) {
    return '$streets, $numbers, $buildings';
  }

  @override
  String get centreStartReset => 'Remis à zéro';

  @override
  String get centreStartResetWhat => 'les maisons, les portes, les calendriers';

  @override
  String centreStartHidden(int year) {
    return 'Les marques de $year ne seront plus visibles dans l\'application.';
  }

  @override
  String get centreStartNetwork => 'Connexion internet nécessaire.';

  @override
  String get centreStartConfirm => 'Démarrer';

  @override
  String centreSectors(int count) {
    return 'Secteurs ($count)';
  }

  @override
  String centreSectorTitle(int number) {
    return 'Secteur $number';
  }

  @override
  String centreSectorStreets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues',
      one: '1 rue',
      zero: 'aucune rue',
    );
    return '$_temp0';
  }

  @override
  String centreSectorDetails(String members, String streets) {
    return '$members · $streets';
  }

  @override
  String get centreNewSector => '+ Nouveau secteur';

  @override
  String get centreOffline =>
      'Pas de réseau : le centre de secours ne peut pas être affiché.';

  @override
  String get centreFailedNoNetwork =>
      'Pas de réseau. Réessayez une fois connecté.';

  @override
  String get centreFailedNotAllowed =>
      'Vous n\'avez plus la permission « Campagne » dans ce centre.';

  @override
  String get centreFailedChanged =>
      'La campagne a changé entre-temps : la page est à jour.';

  @override
  String homeCampaignEndedTitle(int year) {
    return 'Campagne $year terminée';
  }

  @override
  String get homeCampaignEndedBody =>
      'Merci ! Les maisons ne peuvent plus être marquées. La prochaine campagne démarrera plus tard.';

  @override
  String markingCampaignEnded(int year) {
    return 'Campagne $year terminée : les maisons ne peuvent plus être marquées.';
  }

  @override
  String campaignStarted(int year) {
    return 'La campagne $year a commencé.';
  }

  @override
  String get coverageTitle => 'Couverture';

  @override
  String coverageSubtitle(String centre, int year) {
    return '$centre · campagne $year';
  }

  @override
  String coverageStreets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues',
      one: '1 rue',
      zero: 'Aucune rue',
    );
    return '$_temp0';
  }

  @override
  String coverageInSector(int count) {
    return '$count dans un secteur';
  }

  @override
  String coverageOutsideCount(int count) {
    return '$count hors CS';
  }

  @override
  String coverageLine(String first, String second) {
    return '$first · $second';
  }

  @override
  String coverageGapsHeader(int count) {
    return 'Sans secteur ($count)';
  }

  @override
  String coverageOverlapsHeader(int count) {
    return 'Chevauchements ($count)';
  }

  @override
  String coverageNumbers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numéros',
      one: '1 numéro',
    );
    return '$_temp0';
  }

  @override
  String coverageWholeStreet(String numbers) {
    return 'Toute la rue · $numbers';
  }

  @override
  String coverageSpanOdd(String first, String last) {
    return 'Impairs $first–$last';
  }

  @override
  String coverageSpanEven(String first, String last) {
    return 'Pairs $first–$last';
  }

  @override
  String coverageSpanBoth(String first, String last) {
    return 'N° $first–$last';
  }

  @override
  String coverageSpanOne(String number) {
    return 'N° $number';
  }

  @override
  String coverageSeeMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count autres',
      one: 'Voir l\'autre',
    );
    return '$_temp0';
  }

  @override
  String coverageGapActions(String street) {
    return 'Que faire de $street';
  }

  @override
  String coverageSectorsAnd(String first, String last) {
    return '$first et $last';
  }

  @override
  String coverageOutsideRow(int count) {
    return 'Hors CS ($count)';
  }

  @override
  String get coverageOutsideRowDetail => 'Rues mises de côté, plus signalées';

  @override
  String coverageGapSheetSubtitle(String details) {
    return 'Sans secteur · $details';
  }

  @override
  String get coverageSetAside => 'Hors CS';

  @override
  String get coverageSetAsideDetail =>
      'Ne plus la signaler (un autre CS, personne n\'y habite)';

  @override
  String get coverageOffline =>
      'Pas de réseau : la couverture ne peut pas être calculée.';

  @override
  String get coverageUnavailable =>
      'La Base Adresse Nationale ne répond pas. Réessayez plus tard.';

  @override
  String get coverageNotAllowed =>
      'Vous n\'avez plus la permission « Rues » dans ce centre.';

  @override
  String get coverageOutsideTitle => 'Hors CS';

  @override
  String coverageOutsideSubtitle(String centre) {
    return '$centre · plus signalées dans Couverture';
  }

  @override
  String get coverageOutsideIntro =>
      'Ces rues ne comptent plus comme « sans secteur ». Rétablissez-en une pour la signaler à nouveau.';

  @override
  String get coverageOutsideNone => 'Aucune rue n\'est hors CS.';

  @override
  String coverageOutsideBy(String commune, String name, DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$commune · par $name, le $dayString';
  }

  @override
  String coverageOutsideByMe(String commune, DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$commune · par vous, le $dayString';
  }

  @override
  String coverageOutsideOn(String commune, DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$commune · le $dayString';
  }

  @override
  String get coverageRestore => 'Rétablir';

  @override
  String coverageRestoreSemantics(String street) {
    return 'Rétablir $street';
  }

  @override
  String centreCoverageHeader(String communes) {
    return 'Couverture · $communes';
  }

  @override
  String get centreCoverageHeaderAlone => 'Couverture';

  @override
  String centreCoverageGaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rues sans secteur',
      one: '1 rue sans secteur',
    );
    return '$_temp0';
  }

  @override
  String centreCoverageOverlaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chevauchements',
      one: '1 chevauchement',
    );
    return '$_temp0';
  }

  @override
  String get centreCoverageOverlapsDetail => 'des numéros dans deux secteurs';

  @override
  String get centreCoverageAllCovered => 'Tout est couvert';

  @override
  String get centreCoverageLoading => 'Calcul de la couverture…';

  @override
  String coverageAddTo(int number) {
    return '+ Ajouter au secteur $number';
  }

  @override
  String get coverageAddPart => 'Ajouter une partie…';

  @override
  String get coverageAddPartDetail => 'Choisir les numéros, puis le secteur';

  @override
  String coverageAddPartSheet(String part) {
    return 'Ajouter $part';
  }

  @override
  String coverageOverlapSubtitle(String numbers, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secteurs',
      two: 'deux secteurs',
    );
    return '$numbers dans $_temp0';
  }

  @override
  String coverageHolding(int number, String part) {
    return 'Secteur $number · $part';
  }

  @override
  String get coverageMoveTo => 'Déplacer vers le secteur…';

  @override
  String coverageMoveToSemantics(int number) {
    return 'Déplacer vers le secteur $number';
  }

  @override
  String get coverageChangePart => 'Modifier la partie';

  @override
  String coverageRemoveFrom(int number) {
    return 'Retirer du secteur $number';
  }

  @override
  String coverageRemoveTitle(String street, int number) {
    return 'Retirer $street du secteur $number ?';
  }

  @override
  String coverageRemoveBody(int number) {
    return 'Elle part dans la Corbeille du secteur $number (30 jours) et redevient « sans secteur » dans Couverture.';
  }

  @override
  String get coverageRemoveOk => 'Retirer';

  @override
  String coverageHeldRow(int count) {
    return 'Rues dans un secteur ($count)';
  }

  @override
  String get coverageHeldRowDetail => 'Déplacer, modifier la partie, retirer';

  @override
  String get coverageHeldTitle => 'Rues dans un secteur';

  @override
  String get coverageHeldSearch => 'Chercher une rue';

  @override
  String coverageHeldGroup(int number, int count) {
    return 'Secteur $number ($count)';
  }

  @override
  String get coverageHeldNone => 'Aucune rue ne correspond.';

  @override
  String coverageStreetActions(String street) {
    return 'Que faire de $street';
  }

  @override
  String coverageAdded(String street, int number) {
    return '$street ajoutée au secteur $number.';
  }

  @override
  String coverageMoved(String street, int number) {
    return '$street déplacée vers le secteur $number.';
  }

  @override
  String coverageRemoved(String street, int number) {
    return '$street retirée du secteur $number.';
  }

  @override
  String coverageAlreadyHeld(int number) {
    return 'Le secteur $number a déjà cette rue : modifiez sa partie.';
  }

  @override
  String get coverageGone =>
      'La rue a changé entre-temps : la couverture est à jour.';

  @override
  String get editMoveRow => 'Déplacer vers un autre secteur…';

  @override
  String editMoveTitle(String street) {
    return 'Déplacer $street';
  }

  @override
  String editMoveBody(int year) {
    return 'Ses numéros, ses immeubles et les marques de $year partent avec elle.';
  }

  @override
  String editMoveTo(int number) {
    return 'Vers le secteur $number';
  }

  @override
  String get editMoveNetwork => 'Connexion internet nécessaire.';

  @override
  String get editMoveNone => 'Le centre de secours n\'a pas d\'autre secteur.';

  @override
  String get editMoveGone => 'La rue ou son secteur a changé entre-temps.';
}
