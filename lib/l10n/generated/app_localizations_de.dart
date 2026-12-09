// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Plant Tracker';

  @override
  String get myPlants => 'Pflanzen';

  @override
  String get searchHint => 'Nach Name oder Art suchen...';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterThirsty => 'Durstig 💧';

  @override
  String get filterOk => 'Gesund 🌿';

  @override
  String get noPlantsFound => 'Keine Pflanzen gefunden.';

  @override
  String get newPlant => 'Neue Pflanze';

  @override
  String get editPlant => 'Pflanze bearbeiten';

  @override
  String get addPlant => 'Pflanze hinzufügen';

  @override
  String get savePlant => 'Pflanze speichern';

  @override
  String get updatePlant => 'Pflanze aktualisieren';

  @override
  String get deletePlant => 'Pflanze löschen';

  @override
  String confirmDelete(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get water => 'Gießen';

  @override
  String get undo => 'RÜCKGÄNGIG';

  @override
  String plantWatered(String name) {
    return 'Pflanze „$name“ wurde gegossen! 💧';
  }

  @override
  String get needsWater => 'Braucht Wasser!';

  @override
  String nextWateringIn(int days) {
    return 'Nächstes Gießen in $days Tagen';
  }

  @override
  String get navPlants => 'Pflanzen';

  @override
  String get navStats => 'Statistiken';

  @override
  String get sortNeedsWater => 'Durstigste zuerst';

  @override
  String get sortName => 'Alphabetisch (A-Z)';

  @override
  String get sortRecent => 'Zuletzt gegossen';

  @override
  String get statsTitle => 'Pflegestatistiken';

  @override
  String get statsTotal => 'Gesamt';

  @override
  String get statsThirsty => 'Durstig';

  @override
  String get statsAvgInterval => 'Ø Intervall';

  @override
  String get hydrationState => 'Bewässerungsstatus';

  @override
  String get plantsByLocation => 'Pflanzen nach Standort';

  @override
  String get locBalconySouth => 'Südbalkon';

  @override
  String get locBalconyNorth => 'Nordbalkon';

  @override
  String get locLivingRoom => 'Wohnzimmer';

  @override
  String get locOffice => 'Büro';

  @override
  String get locBedroom => 'Schlafzimmer';

  @override
  String get locGarden => 'Garten';

  @override
  String get plantHelichrysum => 'Italienische Strohblume';

  @override
  String get plantBlackPine => 'Schwarzkiefer';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get calendarTitle => 'Gießkalender';

  @override
  String get calendarWatered => 'Gegossen';

  @override
  String get calendarDue => 'Braucht Wasser';

  @override
  String get calendarUpcoming => 'Geplant';

  @override
  String get calendarNoEvents => 'Keine Gießtermine an diesem Tag.';

  @override
  String get calendarToday => 'Heute';

  @override
  String get accountTitle => 'Kontoverwaltung';

  @override
  String get accountPhotoUpdated => 'Profilbild aktualisiert!';

  @override
  String accountPhotoError(String error) {
    return 'Fehler beim Aktualisieren des Fotos: $error';
  }

  @override
  String get accountChooseGallery => 'Aus Galerie wählen';

  @override
  String get accountTakePhoto => 'Foto aufnehmen';

  @override
  String get accountRemovePhoto => 'Foto entfernen';

  @override
  String get accountDetailsSaved => 'Daten gespeichert!';

  @override
  String accountSaveError(String error) {
    return 'Fehler beim Speichern: $error';
  }

  @override
  String get accountChangePasswordTitle => 'Passwort ändern';

  @override
  String get accountCurrentPassword => 'Aktuelles Passwort';

  @override
  String get accountRequiredField => 'Pflichtfeld';

  @override
  String get accountNewPasswordHint => 'Neues Passwort (mind. 6 Zeichen)';

  @override
  String get accountMinChars => 'Mindestens 6 Zeichen';

  @override
  String get accountSave => 'Speichern';

  @override
  String get accountPasswordChanged => 'Passwort erfolgreich geändert!';

  @override
  String get accountWrongCurrentPassword => 'Aktuelles Passwort ist falsch.';

  @override
  String get accountPasswordChangeError => 'Fehler beim Ändern des Passworts.';

  @override
  String get accountDeleteTitle => 'Konto dauerhaft löschen';

  @override
  String get accountDeleteWarning =>
      'Diese Aktion kann nicht rückgängig gemacht werden. Ihr Konto und alle in der Cloud gespeicherten Pflanzen werden dauerhaft gelöscht.';

  @override
  String get accountConfirmPassword => 'Passwort bestätigen';

  @override
  String get accountEnterPassword => 'Passwort eingeben';

  @override
  String get accountDeletedSuccess => 'Ihr Konto wurde dauerhaft gelöscht.';

  @override
  String get accountWrongPassword => 'Falsches Passwort.';

  @override
  String get accountDeleteFailed => 'Konto konnte nicht gelöscht werden.';

  @override
  String get accountDeleteConfirmBtn => 'Dauerhaft löschen';

  @override
  String get accountDefaultUser => 'Plant Tracker Nutzer';

  @override
  String get accountPersonalInfo => 'Persönliche Daten';

  @override
  String get accountDisplayName => 'Anzeigename';

  @override
  String get accountEmailLabel => 'Konto-E-Mail';

  @override
  String get accountSaveChanges => 'Änderungen speichern';

  @override
  String get accountLogout => 'Abmelden';

  @override
  String get accountLogoutSubtitle => 'Zum lokalen Gastmodus zurückkehren';

  @override
  String get accountDeleteBtn => 'Konto löschen';

  @override
  String get authTitle => 'Konto & Synchronisierung';

  @override
  String get authConnectedAccount => 'Verbundenes Konto';

  @override
  String get authCreateAccountTitle => 'Konto erstellen';

  @override
  String get authSignInTitle => 'Beim Konto anmelden';

  @override
  String get authCreateAccountSubtitle =>
      'Speichern Sie Ihre Pflanzen und Ihren Gießverlauf in der Cloud, um von jedem Gerät darauf zuzugreifen.';

  @override
  String get authSignInSubtitle =>
      'Melden Sie sich an, um Ihre gespeicherten Pflanzen wiederherzustellen.';

  @override
  String get authDisplayNameOptional => 'Anzeigename (optional)';

  @override
  String get authEmailLabel => 'E-Mail';

  @override
  String get authInvalidEmail =>
      'Bitte geben Sie eine gültige E-Mail-Adresse ein.';

  @override
  String get authPasswordLabel => 'Passwort';

  @override
  String get authPasswordMinChars => 'Mindestens 6 Zeichen.';

  @override
  String get authForgotPassword => 'Passwort vergessen?';

  @override
  String authResetEmailSent(String email) {
    return 'E-Mail zum Zurücksetzen des Passworts an $email gesendet.';
  }

  @override
  String get authEnterEmailFirst =>
      'Bitte geben Sie zuerst Ihre E-Mail-Adresse ein.';

  @override
  String get authRegisterAndSyncBtn => 'Registrieren & Synchronisieren';

  @override
  String get authSignInBtn => 'Anmelden';

  @override
  String get authHaveAccountSignIn => 'Bereits ein Konto vorhanden? Anmelden';

  @override
  String get authNewUserCreateAccount => 'Neuer Benutzer? Konto erstellen';

  @override
  String get authRegisterSuccess =>
      'Konto erstellt und Pflanzen synchronisiert!';

  @override
  String get authSignInSuccess => 'Erfolgreich angemeldet!';

  @override
  String get authErrorEmailInUse =>
      'Diese E-Mail-Adresse wird bereits verwendet. Versuchen Sie sich anzumelden.';

  @override
  String get authErrorInvalidEmail => 'Ungültige E-Mail-Adresse.';

  @override
  String get authErrorWeakPassword =>
      'Das Passwort muss mindestens 6 Zeichen lang sein.';

  @override
  String get authErrorInvalidCredential =>
      'Falsche E-Mail-Adresse oder falsches Passwort.';

  @override
  String get authErrorGeneric =>
      'Ein Authentifizierungsfehler ist aufgetreten.';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get notificationFertilizerTag => '(+ Dünger / NPK)';

  @override
  String get aboutTitle => 'Über die App';

  @override
  String get aboutSubtitle =>
      'Intelligente Bewässerungs-, Dünge- und Mikroklimaverwaltung für Zimmer-, Balkon- und Gartenpflanzen.';

  @override
  String get aboutKeyFeatures => 'Hauptfunktionen';

  @override
  String get aboutFeatureSmartTitle => 'Smart Watering Engine';

  @override
  String get aboutFeatureSmartDesc =>
      'Berechnet Gießintervalle anhand von Evapotranspiration (ET₀), Tageslichtdauer, Topfmaterial/-volumen, Substrat und saisonaler Ruhephase.';

  @override
  String get aboutFeatureWeatherTitle => 'Live-Wetter & Regen-Anpassung';

  @override
  String get aboutFeatureWeatherDesc =>
      'Passt Intervalle für ungeschützte Außenpflanzen bei angekündigtem Regen automatisch an und warnt vor Frost oder Hitzewellen.';

  @override
  String get aboutFeatureFertilizerTitle =>
      'Intelligenter Dünge-Assistent (NPK)';

  @override
  String get aboutFeatureFertilizerDesc =>
      'Verfolgt Düngezyklen je Pflanzenkategorie und pausiert die Düngung während der Ruhephase oder extremer Hitze.';

  @override
  String get aboutFeatureCalibrationTitle =>
      'Adaptive Kalibrierung & Botanik-Suche';

  @override
  String get aboutFeatureCalibrationDesc =>
      'Verfeinert Basisintervalle anhand Ihres Gießverlaufs und füllt Voreinstellungen nach botanischer Art automatisch aus.';

  @override
  String get aboutFeatureSyncTitle =>
      'Hybride Synchronisierung (Offline + Cloud)';

  @override
  String get aboutFeatureSyncDesc =>
      'Sofortiger lokaler Offline-Speicher mit optionaler geräteübergreifender Cloud-Synchronisierung.';

  @override
  String get aboutHowSmartWorks => 'So funktioniert die Smart Engine';

  @override
  String get aboutOpenSourceLicenses => 'Open-Source-Lizenzen';

  @override
  String detailFertilizerRecorded(String name) {
    return 'Düngung für $name protokolliert';
  }

  @override
  String get detailSmartCareTitle => 'Smart Care Engine';

  @override
  String get detailHowItWorks => 'Wie funktioniert das?';

  @override
  String detailSmartSuggestion(int suggested, int base) {
    return 'Basierend auf Jahreszeit und Standort wird ein Gießen alle $suggested Tage empfohlen (statt $base).';
  }

  @override
  String get detailEnableSmartMode => 'Smart-Modus aktivieren';

  @override
  String get detailFertilizerAdvisorTitle => 'Düngeberater';

  @override
  String get detailMarkFertilized => 'Als gedüngt markieren';

  @override
  String get detailStatusNeedsWater => 'Braucht jetzt Wasser';

  @override
  String get detailStatusGood => 'Bewässerung ist optimal';

  @override
  String get detailStatusOverdue =>
      'Der geplante Gießtermin ist überschritten.';

  @override
  String detailStatusNextIn(int days) {
    return 'Nächstes Gießen in $days Tagen.';
  }

  @override
  String get detailCareInfoTitle => 'Pflegeinformationen';

  @override
  String get detailFrequency => 'Häufigkeit';

  @override
  String detailFrequencySmart(int effective, int base) {
    return '✨ Alle $effective Tage (Basis: $base)';
  }

  @override
  String detailFrequencyManual(int days) {
    return 'Alle $days Tage';
  }

  @override
  String get detailLastWatered => 'Zuletzt gegossen';

  @override
  String get detailLocation => 'Standort';

  @override
  String get detailHistoryTitle => 'Gießverlauf';

  @override
  String get detailNoHistory => 'Keine früheren Gießeinträge vorhanden.';

  @override
  String detailRecordNumber(int number) {
    return 'Eintrag #$number';
  }

  @override
  String get detailMarkWateredToday => 'Heute als gegossen markieren';

  @override
  String get statsDaysShort => 'T.';

  @override
  String get notifChannelImmediateName => 'Gießerinnerungen';

  @override
  String get notifChannelImmediateDesc =>
      'Benachrichtigungen, wenn eine Pflanze Wasser braucht';

  @override
  String get notifChannelScheduledName => 'Geplante Bewässerungen';

  @override
  String get notifChannelScheduledDesc =>
      'Automatische Erinnerungen nach Bewässerungsplan';

  @override
  String get notifTitleWatering => 'Zeit zum Gießen! 💧';

  @override
  String notifBodyScheduled(String name) {
    return 'Deine Pflanze „$name“ braucht heute Wasser.';
  }

  @override
  String get smartInfoTitle => 'Smart Care Engine';

  @override
  String get smartInfoSeasonTitle => 'Passt sich Jahreszeit & Tageslicht an';

  @override
  String get smartInfoSeasonBody =>
      'Berechnet Tageslichtstunden und monatliche Verdunstung, vergrößert die Abstände im Winter automatisch und verkürzt sie im Sommer.';

  @override
  String get smartInfoPotTitle => 'Berücksichtigt Topf & Substrat';

  @override
  String get smartInfoPotBody =>
      'Weiß, dass Tontöpfe in der Sonne oder Orchideenrinde viel schneller austrocknen als Kunststofftöpfe mit torfhaltiger Erde.';

  @override
  String get smartInfoFertTitle => 'Intelligente Düngeempfehlungen';

  @override
  String get smartInfoFertBody =>
      'Verfolgt Gießzyklen, schlägt passende NPK-Verhältnisse und Verdünnungen vor und pausiert bei Hitzewellen (>33°C) oder Ruhephase.';

  @override
  String get smartInfoFooter =>
      'Ihr eigenes Basisintervall bleibt stets der Ankerpunkt, und Sie können jederzeit zum manuellen Zeitplan zurückkehren.';

  @override
  String get smartInfoGotIt => 'Verstanden';

  @override
  String get formCommonNameLabel => 'Gebräuchlicher Name (z. B. Efeutute)';

  @override
  String get formCommonNameRequired => 'Bitte geben Sie einen Namen ein.';

  @override
  String get formSpeciesLabel => 'Art / Botanischer Name';

  @override
  String get formBaseIntervalLabel => 'Basis-Referenzintervall (Tage)';

  @override
  String get formManualIntervalLabel => 'Gießhäufigkeit (Tage)';

  @override
  String get formIntervalRequired => 'Tage eingeben.';

  @override
  String get formIntervalInvalid => 'Gültige Zahl eingeben (> 0).';

  @override
  String get formLocationTitle => 'Standort der Pflanze';

  @override
  String get formSmartEngineTitle => 'Smart Care Engine';

  @override
  String get formSmartEngineSubtitle =>
      'Passt Gießtage dynamisch an Jahreszeit, Topf & Substrat an und verfolgt den Düngebedarf.';

  @override
  String formSmartPreviewDays(int days) {
    return 'Aktuell berechnetes Intervall: $days Tage';
  }

  @override
  String get formPlantCategoryLabel => 'Pflanzenkategorie';

  @override
  String get plantTypeStandard => 'Standard / Mediterran';

  @override
  String get plantTypeTropical => 'Tropisch / Blattpflanze';

  @override
  String get plantTypeSucculent => 'Sukkulente / Kaktus';

  @override
  String get plantTypeBulb => 'Blütenzwiebel';

  @override
  String get plantTypeWoody => 'Gehölz / Konifere / Bonsai';

  @override
  String get envPot => 'Im Topf';

  @override
  String get envGround => 'Im Freiland';

  @override
  String get formPotMaterialLabel => 'Topfmaterial';

  @override
  String get potPlastic => 'Kunststoff';

  @override
  String get potTerracotta => 'Terrakotta (Ton)';

  @override
  String get potGlazedCeramic => 'Glasierte Keramik';

  @override
  String get potFabric => 'Stofftopf';

  @override
  String get formSoilLabel => 'Erde / Substrat';

  @override
  String get soilBalanced => 'Ausgewogene Blumenerde';

  @override
  String get soilInorganic => 'Mineralisch / Durchlässig (Sukkulenten)';

  @override
  String get soilBarkOrchid => 'Kiefernrinde (Orchideen)';

  @override
  String get soilPeatHeavy => 'Torfhaltig (Feuchtigkeitsspeichernd)';

  @override
  String get soilSandyCoastal => 'Sandig / Küstennah';

  @override
  String get soilClayHeavy => 'Lehmig / Schwer';

  @override
  String get soilRockyChalky => 'Steinig / Kalkhaltig';

  @override
  String formPotVolume(String volume) {
    return 'Topfvolumen: $volume L';
  }

  @override
  String formRootDepth(int cm) {
    return 'Wurzeltiefe: $cm cm';
  }

  @override
  String get formMulchLabel => 'Mulchschicht aufgetragen';

  @override
  String get formShelteredLabel => 'Überdacht / Markise (regengeschützt)';

  @override
  String get formDormantLabel => 'Pflanze befindet sich in Ruhephase';

  @override
  String get tourTitle => 'Kurzanleitung';

  @override
  String get tourStep1Title => '1. Pflanzen hinzufügen';

  @override
  String get tourStep1Desc =>
      'Tippen Sie unten rechts auf „Neue Pflanze“. Geben Sie einen Namen oder eine Art ein und die App schlägt automatisch Substrat und Gießintervalle vor.';

  @override
  String get tourStep2Title => '2. Schnelles Gießen & Gesten';

  @override
  String get tourStep2Desc =>
      'Tippen Sie auf das Wassertropfen-Symbol einer Karte (oder wischen Sie in der Listenansicht nach rechts), um das Gießen zu erfassen. Nach links wischen zum Löschen.';

  @override
  String get tourStep3Title => '3. Smart Engine & Düngung (NPK)';

  @override
  String get tourStep3Desc =>
      'Die Smart Engine berücksichtigt lokales Wetter (ET₀, Regen, Frost), Topfmaterial und zeigt ein „NPK“-Abzeichen, wenn Dünger fällig ist.';

  @override
  String get tourStep4Title => '4. Offline-First & optionale Cloud';

  @override
  String get tourStep4Desc =>
      'Kein Konto nötig zum Starten! Tippen Sie jederzeit oben rechts auf das Profilsymbol, um Ihre Geräte zu synchronisieren.';

  @override
  String get tourBack => 'Zurück';

  @override
  String get tourSkip => 'Überspringen';

  @override
  String get tourNext => 'Weiter';

  @override
  String get tourStart => 'Los geht\'s!';

  @override
  String weatherMetricsLine(int humidity, int wind, String et0) {
    return 'Luftfeuchtigkeit $humidity% • Wind $wind km/h • ET₀ $et0 mm';
  }

  @override
  String get weatherRefresh => 'Aktualisieren';

  @override
  String weatherFrostAlertSensitive(int temp, int count) {
    return 'Frostgefahr ($temp°C)! Sie haben $count empfindliche Außenpflanzen — bitte schützen.';
  }

  @override
  String weatherFrostAlertGeneral(int temp) {
    return 'Niedrige Temperaturen ($temp°C) — empfindliche Außenpflanzen prüfen.';
  }

  @override
  String weatherHeatwaveAlert(int temp) {
    return 'Hitzewelle ($temp°C) — früh morgens gießen, schattieren & Düngung pausieren.';
  }

  @override
  String weatherRainAlert(String rain) {
    return 'Regen erwartet (~$rain mm) — Außenpflanzen vor dem Gießen prüfen.';
  }

  @override
  String get weatherSelectLocation => 'Standort wählen';

  @override
  String get weatherSearchCityHint =>
      'Stadt suchen (z. B. Berlin, München, Athen)...';

  @override
  String get samplePothosName => 'Efeutute (Demo)';

  @override
  String get sampleMonsteraName => 'Monstera (Demo)';

  @override
  String get sampleSeaDaffodilName => 'Strandlilie (Demo)';

  @override
  String wateredMultipleSuccess(int count) {
    return '$count Pflanzen gegossen!';
  }

  @override
  String get listViewTooltip => 'Listenansicht';

  @override
  String get gridViewTooltip => 'Rasteransicht';

  @override
  String get lightModeTooltip => 'Heller Modus';

  @override
  String get darkModeTooltip => 'Dunkler Modus';

  @override
  String get sortTooltip => 'Sortieren';

  @override
  String get moreTooltip => 'Mehr';

  @override
  String get lightModeMenu => 'Heller Modus';

  @override
  String get darkModeMenu => 'Dunkler Modus';

  @override
  String get languageMenu => 'Sprache';

  @override
  String thirstyCountText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pflanzen brauchen Wasser',
      one: '1 Pflanze braucht Wasser',
    );
    return '$_temp0';
  }

  @override
  String waterAllBtn(int count) {
    return 'Alle gießen ($count)';
  }

  @override
  String get welcomeTitle => 'Willkommen bei Plant Tracker!';

  @override
  String get welcomeSubtitle => 'Ihr intelligenter Gieß- und Düngeassistent.';

  @override
  String get welcomeStep1 =>
      'Pflanze hinzufügen (oder eine Art aus den botanischen Voreinstellungen wählen).';

  @override
  String get welcomeStep2 =>
      'Standort, Topf & Substrat für wetterangepasste Pflege festlegen.';

  @override
  String get welcomeStep3 =>
      'Morgendliche Erinnerungen erhalten, wenn Gießen oder NPK-Düngung fällig ist.';

  @override
  String get welcomeAddFirstBtn => 'Erste Pflanze hinzufügen';

  @override
  String get welcomeTryDemoBtn => 'Mit 3 Beispielpflanzen testen (Demo)';

  @override
  String get fertilizerDueTooltip => 'Düngung fällig!';
}
