// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Plant Tracker';

  @override
  String get myPlants => 'Piante';

  @override
  String get searchHint => 'Cerca per nome o specie...';

  @override
  String get filterAll => 'Tutte';

  @override
  String get filterThirsty => 'Assetate 💧';

  @override
  String get filterOk => 'In salute 🌿';

  @override
  String get noPlantsFound => 'Nessuna pianta trovata.';

  @override
  String get newPlant => 'Nuova pianta';

  @override
  String get editPlant => 'Modifica pianta';

  @override
  String get addPlant => 'Aggiungi pianta';

  @override
  String get savePlant => 'Salva pianta';

  @override
  String get updatePlant => 'Aggiorna pianta';

  @override
  String get deletePlant => 'Elimina pianta';

  @override
  String confirmDelete(String name) {
    return 'Sei sicuro di voler eliminare \"$name\"?';
  }

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get water => 'Annaffia';

  @override
  String get undo => 'ANNULLA';

  @override
  String plantWatered(String name) {
    return 'La pianta \"$name\" è stata annaffiata! 💧';
  }

  @override
  String get needsWater => 'Ha bisogno d\'acqua!';

  @override
  String nextWateringIn(int days) {
    return 'Prossima annaffiatura tra $days giorni';
  }

  @override
  String get navPlants => 'Piante';

  @override
  String get navStats => 'Statistiche';

  @override
  String get sortNeedsWater => 'Più assetate prima';

  @override
  String get sortName => 'Alfabetico (A-Z)';

  @override
  String get sortRecent => 'Annaffiate di recente';

  @override
  String get statsTitle => 'Statistiche di cura';

  @override
  String get statsTotal => 'Totale';

  @override
  String get statsThirsty => 'Assetate';

  @override
  String get statsAvgInterval => 'Intervallo medio';

  @override
  String get hydrationState => 'Stato di idratazione';

  @override
  String get plantsByLocation => 'Piante per posizione';

  @override
  String get locBalconySouth => 'Balcone Sud';

  @override
  String get locBalconyNorth => 'Balcone Nord';

  @override
  String get locLivingRoom => 'Soggiorno';

  @override
  String get locOffice => 'Ufficio';

  @override
  String get locBedroom => 'Camera da letto';

  @override
  String get locGarden => 'Giardino';

  @override
  String get plantHelichrysum => 'Elicriso';

  @override
  String get plantBlackPine => 'Pino nero';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get calendarTitle => 'Calendario irrigazione';

  @override
  String get calendarWatered => 'Annaffiata';

  @override
  String get calendarDue => 'Da annaffiare';

  @override
  String get calendarUpcoming => 'Programmata';

  @override
  String get calendarNoEvents =>
      'Nessuna irrigazione prevista per questo giorno.';

  @override
  String get calendarToday => 'Oggi';

  @override
  String get accountTitle => 'Gestione account';

  @override
  String get accountPhotoUpdated => 'Foto profilo aggiornata!';

  @override
  String accountPhotoError(String error) {
    return 'Errore durante l\'aggiornamento della foto: $error';
  }

  @override
  String get accountChooseGallery => 'Scegli dalla galleria';

  @override
  String get accountTakePhoto => 'Scatta foto';

  @override
  String get accountRemovePhoto => 'Rimuovi foto';

  @override
  String get accountDetailsSaved => 'Dettagli salvati!';

  @override
  String accountSaveError(String error) {
    return 'Errore durante il salvataggio: $error';
  }

  @override
  String get accountChangePasswordTitle => 'Cambia password';

  @override
  String get accountCurrentPassword => 'Password attuale';

  @override
  String get accountRequiredField => 'Campo obbligatorio';

  @override
  String get accountNewPasswordHint => 'Nuova password (min. 6 caratteri)';

  @override
  String get accountMinChars => 'Almeno 6 caratteri';

  @override
  String get accountSave => 'Salva';

  @override
  String get accountPasswordChanged => 'Password modificata con successo!';

  @override
  String get accountWrongCurrentPassword => 'Password attuale non corretta.';

  @override
  String get accountPasswordChangeError =>
      'Errore durante la modifica della password.';

  @override
  String get accountDeleteTitle => 'Eliminazione definitiva dell\'account';

  @override
  String get accountDeleteWarning =>
      'Questa azione è irreversibile. Il tuo account e tutte le piante salvate nel cloud verranno eliminati definitivamente.';

  @override
  String get accountConfirmPassword => 'Conferma la tua password';

  @override
  String get accountEnterPassword => 'Inserisci la tua password';

  @override
  String get accountDeletedSuccess =>
      'Il tuo account è stato eliminato definitivamente.';

  @override
  String get accountWrongPassword => 'Password non corretta.';

  @override
  String get accountDeleteFailed => 'Impossibile eliminare l\'account.';

  @override
  String get accountDeleteConfirmBtn => 'Elimina definitivamente';

  @override
  String get accountDefaultUser => 'Utente Plant Tracker';

  @override
  String get accountPersonalInfo => 'Informazioni personali';

  @override
  String get accountDisplayName => 'Nome visualizzato';

  @override
  String get accountEmailLabel => 'E-mail dell\'account';

  @override
  String get accountSaveChanges => 'Salva modifiche';

  @override
  String get accountLogout => 'Disconnetti';

  @override
  String get accountLogoutSubtitle => 'Torna alla modalità ospite locale';

  @override
  String get accountDeleteBtn => 'Elimina account';

  @override
  String get authTitle => 'Account e sincronizzazione';

  @override
  String get authConnectedAccount => 'Account connesso';

  @override
  String get authCreateAccountTitle => 'Crea account';

  @override
  String get authSignInTitle => 'Accedi al tuo account';

  @override
  String get authCreateAccountSubtitle =>
      'Salva le tue piante e la cronologia delle annaffiature nel cloud per accedervi da qualsiasi dispositivo.';

  @override
  String get authSignInSubtitle =>
      'Accedi per ripristinare le tue piante salvate.';

  @override
  String get authDisplayNameOptional => 'Nome visualizzato (facoltativo)';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authInvalidEmail => 'Inserisci un indirizzo e-mail valido.';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordMinChars => 'Almeno 6 caratteri.';

  @override
  String get authForgotPassword => 'Password dimenticata?';

  @override
  String authResetEmailSent(String email) {
    return 'E-mail di reimpostazione password inviata a $email.';
  }

  @override
  String get authEnterEmailFirst => 'Inserisci prima la tua e-mail.';

  @override
  String get authRegisterAndSyncBtn => 'Registrati e sincronizza';

  @override
  String get authSignInBtn => 'Accedi';

  @override
  String get authHaveAccountSignIn => 'Hai già un account? Accedi';

  @override
  String get authNewUserCreateAccount => 'Nuovo utente? Crea un account';

  @override
  String get authRegisterSuccess => 'Account creato e piante sincronizzate!';

  @override
  String get authSignInSuccess => 'Accesso effettuato con successo!';

  @override
  String get authErrorEmailInUse =>
      'Questa e-mail è già in uso. Prova ad accedere.';

  @override
  String get authErrorInvalidEmail => 'Indirizzo e-mail non valido.';

  @override
  String get authErrorWeakPassword =>
      'La password deve contenere almeno 6 caratteri.';

  @override
  String get authErrorInvalidCredential => 'E-mail o password non corretti.';

  @override
  String get authErrorGeneric => 'Si è verificato un errore di autenticazione.';

  @override
  String get languageTitle => 'Lingua';

  @override
  String get notificationFertilizerTag => '(+ Concime / NPK)';

  @override
  String get aboutTitle => 'Informazioni sull\'app';

  @override
  String get aboutSubtitle =>
      'Gestione intelligente di irrigazione, concimazione e microclima per piante da interno, balcone e giardino.';

  @override
  String get aboutKeyFeatures => 'Funzionalità principali';

  @override
  String get aboutFeatureSmartTitle => 'Smart Watering Engine';

  @override
  String get aboutFeatureSmartDesc =>
      'Calcola gli intervalli di irrigazione usando evapotraspirazione (ET₀), ore di luce, materiale/volume del vaso, substrato e dormienza stagionale.';

  @override
  String get aboutFeatureWeatherTitle =>
      'Meteo in tempo reale e compensazione pioggia';

  @override
  String get aboutFeatureWeatherDesc =>
      'Adatta automaticamente gli intervalli per le piante esterne non riparate in caso di pioggia prevista e avvisa in caso di gelo o ondate di calore.';

  @override
  String get aboutFeatureFertilizerTitle =>
      'Guida intelligente alla concimazione (NPK)';

  @override
  String get aboutFeatureFertilizerDesc =>
      'Monitora i cicli di nutrizione per categoria di pianta e sospende la concimazione durante la dormienza o il caldo estremo.';

  @override
  String get aboutFeatureCalibrationTitle =>
      'Calibrazione adattiva e ricerca botanica';

  @override
  String get aboutFeatureCalibrationDesc =>
      'Affina gli intervalli di base dalla cronologia delle annaffiature e precompila i parametri in base alla specie botanica.';

  @override
  String get aboutFeatureSyncTitle =>
      'Sincronizzazione ibrida (Offline + Cloud)';

  @override
  String get aboutFeatureSyncDesc =>
      'Cache locale istantanea offline con sincronizzazione cloud multi-dispositivo facoltativa.';

  @override
  String get aboutHowSmartWorks => 'Come funziona lo Smart Engine';

  @override
  String get aboutOpenSourceLicenses => 'Licenze open source';

  @override
  String detailFertilizerRecorded(String name) {
    return 'Concimazione registrata per $name';
  }

  @override
  String get detailSmartCareTitle => 'Smart Care Engine';

  @override
  String get detailHowItWorks => 'Come funziona?';

  @override
  String detailSmartSuggestion(int suggested, int base) {
    return 'In base alla stagione e all\'esposizione, si consiglia di annaffiare ogni $suggested giorni (invece di $base).';
  }

  @override
  String get detailEnableSmartMode => 'Attiva modalità Smart';

  @override
  String get detailFertilizerAdvisorTitle => 'Consulente concimazione';

  @override
  String get detailMarkFertilized => 'Segna come concimata';

  @override
  String get detailStatusNeedsWater => 'Ha bisogno d\'acqua ora';

  @override
  String get detailStatusGood => 'Idratazione ottimale';

  @override
  String get detailStatusOverdue =>
      'La data prevista per l\'annaffiatura è passata.';

  @override
  String detailStatusNextIn(int days) {
    return 'Prossima annaffiatura tra $days giorni.';
  }

  @override
  String get detailCareInfoTitle => 'Informazioni di cura';

  @override
  String get detailFrequency => 'Frequenza';

  @override
  String detailFrequencySmart(int effective, int base) {
    return '✨ Ogni $effective giorni (base: $base)';
  }

  @override
  String detailFrequencyManual(int days) {
    return 'Ogni $days giorni';
  }

  @override
  String get detailLastWatered => 'Ultima annaffiatura';

  @override
  String get detailLocation => 'Posizione';

  @override
  String get detailHistoryTitle => 'Cronologia annaffiature';

  @override
  String get detailNoHistory => 'Nessuna registrazione precedente.';

  @override
  String detailRecordNumber(int number) {
    return 'Registrazione #$number';
  }

  @override
  String get detailMarkWateredToday => 'Segna come annaffiata oggi';

  @override
  String get statsDaysShort => 'g';

  @override
  String get notifChannelImmediateName => 'Promemoria irrigazione';

  @override
  String get notifChannelImmediateDesc =>
      'Notifiche quando una pianta ha bisogno di acqua';

  @override
  String get notifChannelScheduledName => 'Irrigazioni programmate';

  @override
  String get notifChannelScheduledDesc =>
      'Promemoria automatici in base al programma di irrigazione';

  @override
  String get notifTitleWatering => 'Ora di annaffiare! 💧';

  @override
  String notifBodyScheduled(String name) {
    return 'La tua pianta \"$name\" ha bisogno di acqua oggi.';
  }

  @override
  String get smartInfoTitle => 'Smart Care Engine';

  @override
  String get smartInfoSeasonTitle => 'Si adatta a stagione e luce solare';

  @override
  String get smartInfoSeasonBody =>
      'Calcola le ore di luce e l\'evaporazione mensile, diradando automaticamente le annaffiature in inverno e aumentandole in estate.';

  @override
  String get smartInfoPotTitle => 'Considera vaso e substrato';

  @override
  String get smartInfoPotBody =>
      'Sa che i vasi in terracotta al sole o la corteccia per orchidee si asciugano molto più velocemente rispetto ai vasi in plastica con terriccio ricco di torba.';

  @override
  String get smartInfoFertTitle => 'Consigli intelligenti per la concimazione';

  @override
  String get smartInfoFertBody =>
      'Monitora i cicli di irrigazione, suggerisce rapporti NPK e diluizioni adeguati e sospende la concimazione durante le ondate di calore (>33°C) o la dormienza.';

  @override
  String get smartInfoFooter =>
      'Il tuo intervallo di base personalizzato rimane sempre il punto di riferimento e puoi tornare alla programmazione manuale in qualsiasi momento.';

  @override
  String get smartInfoGotIt => 'Ho capito';

  @override
  String get formCommonNameLabel => 'Nome comune (es. Pothos)';

  @override
  String get formCommonNameRequired => 'Inserisci un nome.';

  @override
  String get formSpeciesLabel => 'Specie / Nome botanico';

  @override
  String get formBaseIntervalLabel =>
      'Intervallo di base di riferimento (giorni)';

  @override
  String get formManualIntervalLabel => 'Frequenza di irrigazione (giorni)';

  @override
  String get formIntervalRequired => 'Inserisci i giorni.';

  @override
  String get formIntervalInvalid => 'Inserisci un numero valido (> 0).';

  @override
  String get formLocationTitle => 'Posizione della pianta';

  @override
  String get formSmartEngineTitle => 'Smart Care Engine';

  @override
  String get formSmartEngineSubtitle =>
      'Regola dinamicamente i giorni di irrigazione in base a stagione, vaso e terreno e monitora il fabbisogno di concime.';

  @override
  String formSmartPreviewDays(int days) {
    return 'Intervallo calcolato ora: $days giorni';
  }

  @override
  String get formPlantCategoryLabel => 'Categoria pianta';

  @override
  String get plantTypeStandard => 'Standard / Mediterranea';

  @override
  String get plantTypeTropical => 'Tropicale / Fogliame';

  @override
  String get plantTypeSucculent => 'Succulenta / Cactus';

  @override
  String get plantTypeBulb => 'Bulbosa da fiore';

  @override
  String get plantTypeWoody => 'Legnosa / Conifera / Bonsai';

  @override
  String get envPot => 'In vaso';

  @override
  String get envGround => 'In piena terra';

  @override
  String get formPotMaterialLabel => 'Materiale del vaso';

  @override
  String get potPlastic => 'Plastica';

  @override
  String get potTerracotta => 'Terracotta';

  @override
  String get potGlazedCeramic => 'Ceramica smaltata';

  @override
  String get potFabric => 'Vaso in tessuto';

  @override
  String get formSoilLabel => 'Terriccio / Substrato';

  @override
  String get soilBalanced => 'Terriccio universale bilanciato';

  @override
  String get soilInorganic => 'Minerale / Drenante (Succulente)';

  @override
  String get soilBarkOrchid => 'Corteccia di pino (Orchidee)';

  @override
  String get soilPeatHeavy => 'Ricco di torba (Trattiene umidità)';

  @override
  String get soilSandyCoastal => 'Sabbioso / Costiero';

  @override
  String get soilClayHeavy => 'Argilloso / Pesante';

  @override
  String get soilRockyChalky => 'Roccioso / Calcareo';

  @override
  String formPotVolume(String volume) {
    return 'Volume vaso: $volume L';
  }

  @override
  String formRootDepth(int cm) {
    return 'Profondità radici: $cm cm';
  }

  @override
  String get formMulchLabel => 'Pacciamatura superficiale applicata';

  @override
  String get formShelteredLabel =>
      'Sotto tettoia / tenda (riparata dalla pioggia)';

  @override
  String get formDormantLabel => 'La pianta è attualmente in dormienza';

  @override
  String get tourTitle => 'Guida rapida';

  @override
  String get tourStep1Title => '1. Aggiungi le tue piante';

  @override
  String get tourStep1Desc =>
      'Tocca \"Nuova pianta\" in basso a destra. Inserisci un nome o una specie e l\'app suggerirà automaticamente substrato e intervalli di irrigazione.';

  @override
  String get tourStep2Title => '2. Irrigazione rapida e gesti';

  @override
  String get tourStep2Desc =>
      'Tocca l\'icona della goccia su una scheda (o scorri verso destra nella vista elenco) per registrare l\'annaffiatura. Scorri verso sinistra per eliminare.';

  @override
  String get tourStep3Title => '3. Smart Engine e concimazione (NPK)';

  @override
  String get tourStep3Desc =>
      'Il motore intelligente considera il meteo locale (ET₀, pioggia, gelo), il materiale del vaso e mostra un badge \"NPK\" quando è il momento di concimare.';

  @override
  String get tourStep4Title => '4. Offline-First e Cloud opzionale';

  @override
  String get tourStep4Desc =>
      'Nessun account richiesto per iniziare! Quando vuoi, tocca l\'icona del profilo in alto a destra per sincronizzare i tuoi dispositivi.';

  @override
  String get tourBack => 'Indietro';

  @override
  String get tourSkip => 'Salta';

  @override
  String get tourNext => 'Avanti';

  @override
  String get tourStart => 'Iniziamo!';

  @override
  String weatherMetricsLine(int humidity, int wind, String et0) {
    return 'Umidità $humidity% • Vento $wind km/h • ET₀ $et0 mm';
  }

  @override
  String get weatherRefresh => 'Aggiorna';

  @override
  String weatherFrostAlertSensitive(int temp, int count) {
    return 'Rischio gelo ($temp°C)! Hai $count piante esterne sensibili — proteggile.';
  }

  @override
  String weatherFrostAlertGeneral(int temp) {
    return 'Temperature basse ($temp°C) — controlla le piante esterne sensibili.';
  }

  @override
  String weatherHeatwaveAlert(int temp) {
    return 'Ondata di calore ($temp°C) — annaffia al mattino presto, ombreggia e sospendi il concime.';
  }

  @override
  String weatherRainAlert(String rain) {
    return 'Pioggia prevista (~$rain mm) — controlla le piante esterne prima di annaffiare.';
  }

  @override
  String get weatherSelectLocation => 'Seleziona località';

  @override
  String get weatherSearchCityHint =>
      'Cerca città (es. Roma, Milano, Atene)...';

  @override
  String get samplePothosName => 'Pothos (Demo)';

  @override
  String get sampleMonsteraName => 'Monstera (Demo)';

  @override
  String get sampleSeaDaffodilName => 'Giglio di mare (Demo)';

  @override
  String wateredMultipleSuccess(int count) {
    return '$count piante annaffiate!';
  }

  @override
  String get listViewTooltip => 'Vista elenco';

  @override
  String get gridViewTooltip => 'Vista griglia';

  @override
  String get lightModeTooltip => 'Modalità chiara';

  @override
  String get darkModeTooltip => 'Modalità scura';

  @override
  String get sortTooltip => 'Ordina';

  @override
  String get moreTooltip => 'Altro';

  @override
  String get lightModeMenu => 'Modalità chiara';

  @override
  String get darkModeMenu => 'Modalità scura';

  @override
  String get languageMenu => 'Lingua';

  @override
  String thirstyCountText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piante hanno bisogno d\'acqua',
      one: '1 pianta ha bisogno d\'acqua',
    );
    return '$_temp0';
  }

  @override
  String waterAllBtn(int count) {
    return 'Annaffia tutte ($count)';
  }

  @override
  String get welcomeTitle => 'Benvenuto su Plant Tracker!';

  @override
  String get welcomeSubtitle =>
      'Il tuo assistente intelligente per irrigazione e concimazione.';

  @override
  String get welcomeStep1 =>
      'Aggiungi una pianta (o scegli una specie dai modelli botanici).';

  @override
  String get welcomeStep2 =>
      'Imposta posizione, vaso e substrato per una programmazione basata sul meteo.';

  @override
  String get welcomeStep3 =>
      'Ricevi promemoria mattutini quando è il momento di annaffiare o concimare (NPK).';

  @override
  String get welcomeAddFirstBtn => 'Aggiungi la tua prima pianta';

  @override
  String get welcomeTryDemoBtn => 'Prova con 3 piante di esempio (Demo)';

  @override
  String get fertilizerDueTooltip => 'Concimazione consigliata!';
}
