// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Plant Tracker';

  @override
  String get myPlants => 'Plantes';

  @override
  String get searchHint => 'Rechercher par nom ou espèce...';

  @override
  String get filterAll => 'Toutes';

  @override
  String get filterThirsty => 'Assoiffées 💧';

  @override
  String get filterOk => 'En forme 🌿';

  @override
  String get noPlantsFound => 'Aucune plante trouvée.';

  @override
  String get newPlant => 'Nouvelle plante';

  @override
  String get editPlant => 'Modifier la plante';

  @override
  String get addPlant => 'Ajouter une plante';

  @override
  String get savePlant => 'Enregistrer';

  @override
  String get updatePlant => 'Mettre à jour';

  @override
  String get deletePlant => 'Supprimer la plante';

  @override
  String confirmDelete(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get water => 'Arroser';

  @override
  String get undo => 'ANNULER';

  @override
  String plantWatered(String name) {
    return 'La plante « $name » a été arrosée ! 💧';
  }

  @override
  String get needsWater => 'Besoin d\'eau !';

  @override
  String nextWateringIn(int days) {
    return 'Prochain arrosage dans $days jours';
  }

  @override
  String get navPlants => 'Plantes';

  @override
  String get navStats => 'Statistiques';

  @override
  String get sortNeedsWater => 'Plus assoiffées d\'abord';

  @override
  String get sortName => 'Alphabétique (A-Z)';

  @override
  String get sortRecent => 'Arrosées récemment';

  @override
  String get statsTitle => 'Statistiques d\'entretien';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsThirsty => 'Assoiffées';

  @override
  String get statsAvgInterval => 'Intervalle moy.';

  @override
  String get hydrationState => 'État d\'hydratation';

  @override
  String get plantsByLocation => 'Plantes par emplacement';

  @override
  String get locBalconySouth => 'Balcon Sud';

  @override
  String get locBalconyNorth => 'Balcon Nord';

  @override
  String get locLivingRoom => 'Salon';

  @override
  String get locOffice => 'Bureau';

  @override
  String get locBedroom => 'Chambre';

  @override
  String get locGarden => 'Jardin';

  @override
  String get plantHelichrysum => 'Immortelle d\'Italie';

  @override
  String get plantBlackPine => 'Pin noir';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get calendarTitle => 'Calendrier d\'arrosage';

  @override
  String get calendarWatered => 'Arrosée';

  @override
  String get calendarDue => 'Besoin d\'eau';

  @override
  String get calendarUpcoming => 'Planifié';

  @override
  String get calendarNoEvents => 'Aucun arrosage prévu ce jour-là.';

  @override
  String get calendarToday => 'Aujourd\'hui';

  @override
  String get accountTitle => 'Gestion du compte';

  @override
  String get accountPhotoUpdated => 'Photo de profil mise à jour !';

  @override
  String accountPhotoError(String error) {
    return 'Erreur lors de la mise à jour de la photo : $error';
  }

  @override
  String get accountChooseGallery => 'Choisir dans la galerie';

  @override
  String get accountTakePhoto => 'Prendre une photo';

  @override
  String get accountRemovePhoto => 'Supprimer la photo';

  @override
  String get accountDetailsSaved => 'Informations enregistrées !';

  @override
  String accountSaveError(String error) {
    return 'Erreur lors de l\'enregistrement : $error';
  }

  @override
  String get accountChangePasswordTitle => 'Changer le mot de passe';

  @override
  String get accountCurrentPassword => 'Mot de passe actuel';

  @override
  String get accountRequiredField => 'Champ obligatoire';

  @override
  String get accountNewPasswordHint =>
      'Nouveau mot de passe (min. 6 caractères)';

  @override
  String get accountMinChars => 'Au moins 6 caractères';

  @override
  String get accountSave => 'Enregistrer';

  @override
  String get accountPasswordChanged => 'Mot de passe modifié avec succès !';

  @override
  String get accountWrongCurrentPassword => 'Mot de passe actuel incorrect.';

  @override
  String get accountPasswordChangeError =>
      'Erreur lors du changement de mot de passe.';

  @override
  String get accountDeleteTitle => 'Suppression définitive du compte';

  @override
  String get accountDeleteWarning =>
      'Cette action est irréversible. Votre compte et toutes vos plantes enregistrées dans le cloud seront définitivement supprimés.';

  @override
  String get accountConfirmPassword => 'Confirmez votre mot de passe';

  @override
  String get accountEnterPassword => 'Entrez votre mot de passe';

  @override
  String get accountDeletedSuccess =>
      'Votre compte a été définitivement supprimé.';

  @override
  String get accountWrongPassword => 'Mot de passe incorrect.';

  @override
  String get accountDeleteFailed => 'Échec de la suppression du compte.';

  @override
  String get accountDeleteConfirmBtn => 'Supprimer définitivement';

  @override
  String get accountDefaultUser => 'Utilisateur Plant Tracker';

  @override
  String get accountPersonalInfo => 'Informations personnelles';

  @override
  String get accountDisplayName => 'Nom d\'affichage';

  @override
  String get accountEmailLabel => 'E-mail du compte';

  @override
  String get accountSaveChanges => 'Enregistrer les modifications';

  @override
  String get accountLogout => 'Se déconnecter';

  @override
  String get accountLogoutSubtitle => 'Revenir au mode invité local';

  @override
  String get accountDeleteBtn => 'Supprimer le compte';

  @override
  String get authTitle => 'Compte et synchronisation';

  @override
  String get authConnectedAccount => 'Compte connecté';

  @override
  String get authCreateAccountTitle => 'Créer un compte';

  @override
  String get authSignInTitle => 'Connectez-vous à votre compte';

  @override
  String get authCreateAccountSubtitle =>
      'Sauvegardez vos plantes et votre historique d\'arrosage dans le cloud pour y accéder depuis n\'importe quel appareil.';

  @override
  String get authSignInSubtitle =>
      'Connectez-vous pour restaurer vos plantes enregistrées.';

  @override
  String get authDisplayNameOptional => 'Nom d\'affichage (facultatif)';

  @override
  String get authEmailLabel => 'E-mail';

  @override
  String get authInvalidEmail => 'Veuillez saisir un e-mail valide.';

  @override
  String get authPasswordLabel => 'Mot de passe';

  @override
  String get authPasswordMinChars => 'Au moins 6 caractères.';

  @override
  String get authForgotPassword => 'Mot de passe oublié ?';

  @override
  String authResetEmailSent(String email) {
    return 'E-mail de réinitialisation envoyé à $email.';
  }

  @override
  String get authEnterEmailFirst => 'Veuillez d\'abord saisir votre e-mail.';

  @override
  String get authRegisterAndSyncBtn => 'S\'inscrire et synchroniser';

  @override
  String get authSignInBtn => 'Se connecter';

  @override
  String get authHaveAccountSignIn => 'Vous avez déjà un compte ? Se connecter';

  @override
  String get authNewUserCreateAccount => 'Nouvel utilisateur ? Créer un compte';

  @override
  String get authRegisterSuccess => 'Compte créé et plantes synchronisées !';

  @override
  String get authSignInSuccess => 'Connexion réussie !';

  @override
  String get authErrorEmailInUse =>
      'Cet e-mail est déjà utilisé. Essayez de vous connecter.';

  @override
  String get authErrorInvalidEmail => 'Adresse e-mail invalide.';

  @override
  String get authErrorWeakPassword =>
      'Le mot de passe doit contenir au moins 6 caractères.';

  @override
  String get authErrorInvalidCredential => 'E-mail ou mot de passe incorrect.';

  @override
  String get authErrorGeneric =>
      'Une erreur d\'authentification s\'est produite.';

  @override
  String get languageTitle => 'Langue';

  @override
  String get notificationFertilizerTag => '(+ Engrais / NPK)';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutSubtitle =>
      'Gestion intelligente de l\'arrosage, de la fertilisation et du microclimat pour plantes d\'intérieur, de balcon et de jardin.';

  @override
  String get aboutKeyFeatures => 'Fonctionnalités principales';

  @override
  String get aboutFeatureSmartTitle => 'Smart Watering Engine';

  @override
  String get aboutFeatureSmartDesc =>
      'Calcule les intervalles d\'arrosage selon l\'évapotranspiration (ET₀), la durée du jour, le matériau/volume du pot, le substrat et la dormance saisonnière.';

  @override
  String get aboutFeatureWeatherTitle => 'Météo en direct et décalage pluie';

  @override
  String get aboutFeatureWeatherDesc =>
      'Ajuste automatiquement les intervalles pour les plantes extérieures non abritées en cas de pluie prévue et alerte en cas de gel ou de canicule.';

  @override
  String get aboutFeatureFertilizerTitle =>
      'Guide intelligent d\'engrais (NPK)';

  @override
  String get aboutFeatureFertilizerDesc =>
      'Suit les cycles de nutrition par catégorie de plante et suspend la fertilisation en période de dormance ou de forte chaleur.';

  @override
  String get aboutFeatureCalibrationTitle =>
      'Calibrage adaptatif et base botanique';

  @override
  String get aboutFeatureCalibrationDesc =>
      'Affine les intervalles de base à partir de votre historique d\'arrosage et pré-remplit les paramètres selon l\'espèce botanique.';

  @override
  String get aboutFeatureSyncTitle =>
      'Synchronisation hybride (Hors ligne + Cloud)';

  @override
  String get aboutFeatureSyncDesc =>
      'Cache local instantané hors ligne avec synchronisation cloud multi-appareils facultative.';

  @override
  String get aboutHowSmartWorks => 'Comment fonctionne le Smart Engine';

  @override
  String get aboutOpenSourceLicenses => 'Licences open source';

  @override
  String detailFertilizerRecorded(String name) {
    return 'Fertilisation enregistrée pour $name';
  }

  @override
  String get detailSmartCareTitle => 'Moteur d\'entretien intelligent';

  @override
  String get detailHowItWorks => 'Comment ça marche ?';

  @override
  String detailSmartSuggestion(int suggested, int base) {
    return 'Selon la saison et l\'exposition, un arrosage tous les $suggested jours est conseillé (au lieu de $base).';
  }

  @override
  String get detailEnableSmartMode => 'Activer le mode intelligent';

  @override
  String get detailFertilizerAdvisorTitle => 'Conseiller en fertilisation';

  @override
  String get detailMarkFertilized => 'Marquer comme fertilisée';

  @override
  String get detailStatusNeedsWater => 'Besoin d\'eau maintenant';

  @override
  String get detailStatusGood => 'Hydratation optimale';

  @override
  String get detailStatusOverdue => 'La date d\'arrosage prévue est dépassée.';

  @override
  String detailStatusNextIn(int days) {
    return 'Prochain arrosage dans $days jours.';
  }

  @override
  String get detailCareInfoTitle => 'Informations d\'entretien';

  @override
  String get detailFrequency => 'Fréquence';

  @override
  String detailFrequencySmart(int effective, int base) {
    return '✨ Tous les $effective jours (base : $base)';
  }

  @override
  String detailFrequencyManual(int days) {
    return 'Tous les $days jours';
  }

  @override
  String get detailLastWatered => 'Dernier arrosage';

  @override
  String get detailLocation => 'Emplacement';

  @override
  String get detailHistoryTitle => 'Historique d\'arrosage';

  @override
  String get detailNoHistory => 'Aucun enregistrement d\'arrosage précédent.';

  @override
  String detailRecordNumber(int number) {
    return 'Enregistrement #$number';
  }

  @override
  String get detailMarkWateredToday => 'Marquer comme arrosée aujourd\'hui';

  @override
  String get statsDaysShort => 'j';

  @override
  String get notifChannelImmediateName => 'Rappels d\'arrosage';

  @override
  String get notifChannelImmediateDesc =>
      'Notifications lorsqu\'une plante a besoin d\'eau';

  @override
  String get notifChannelScheduledName => 'Arrosages programmés';

  @override
  String get notifChannelScheduledDesc =>
      'Rappels automatiques selon le calendrier d\'arrosage';

  @override
  String get notifTitleWatering => 'Heure d\'arroser ! 💧';

  @override
  String notifBodyScheduled(String name) {
    return 'Votre plante « $name » a besoin d\'eau aujourd\'hui.';
  }

  @override
  String get smartInfoTitle => 'Moteur d\'entretien intelligent';

  @override
  String get smartInfoSeasonTitle => 'S\'adapte à la saison et à la lumière';

  @override
  String get smartInfoSeasonBody =>
      'Calcule la durée du jour et l\'évaporation mensuelle, espaçant automatiquement les arrosages en hiver et les rapprochant en été.';

  @override
  String get smartInfoPotTitle => 'Prend en compte le pot et le substrat';

  @override
  String get smartInfoPotBody =>
      'Sait que les pots en terre cuite au soleil ou l\'écorce d\'orchidée sèchent beaucoup plus vite que les pots en plastique avec du terreau riche en tourbe.';

  @override
  String get smartInfoFertTitle => 'Recommandations intelligentes d\'engrais';

  @override
  String get smartInfoFertBody =>
      'Suit les cycles d\'arrosage, suggère le dosage et le type NPK adaptés, et suspend l\'engrais en cas de canicule (>33°C) ou de dormance.';

  @override
  String get smartInfoFooter =>
      'Votre intervalle de base personnalisé reste toujours la référence, et vous pouvez revenir au mode manuel à tout moment.';

  @override
  String get smartInfoGotIt => 'Compris';

  @override
  String get formCommonNameLabel => 'Nom commun (ex. Pothos)';

  @override
  String get formCommonNameRequired => 'Veuillez saisir un nom.';

  @override
  String get formSpeciesLabel => 'Espèce / Nom botanique';

  @override
  String get formBaseIntervalLabel => 'Intervalle de base de référence (jours)';

  @override
  String get formManualIntervalLabel => 'Fréquence d\'arrosage (jours)';

  @override
  String get formIntervalRequired => 'Entrez le nombre de jours.';

  @override
  String get formIntervalInvalid => 'Entrez un nombre valide (> 0).';

  @override
  String get formLocationTitle => 'Emplacement de la plante';

  @override
  String get formSmartEngineTitle => 'Moteur d\'entretien intelligent';

  @override
  String get formSmartEngineSubtitle =>
      'Ajuste dynamiquement les jours d\'arrosage selon la saison, le pot et le sol, et suit les besoins en engrais.';

  @override
  String formSmartPreviewDays(int days) {
    return 'Intervalle calculé actuellement : $days jours';
  }

  @override
  String get formPlantCategoryLabel => 'Catégorie de plante';

  @override
  String get plantTypeStandard => 'Standard / Méditerranéenne';

  @override
  String get plantTypeTropical => 'Tropicale / Feuillage';

  @override
  String get plantTypeSucculent => 'Succulente / Cactus';

  @override
  String get plantTypeBulb => 'Bulbe à fleurs';

  @override
  String get plantTypeWoody => 'Ligneuse / Conifère / Bonsaï';

  @override
  String get envPot => 'En pot';

  @override
  String get envGround => 'En pleine terre';

  @override
  String get formPotMaterialLabel => 'Matériau du pot';

  @override
  String get potPlastic => 'Plastique';

  @override
  String get potTerracotta => 'Terre cuite';

  @override
  String get potGlazedCeramic => 'Céramique émaillée';

  @override
  String get potFabric => 'Pot en géotextile';

  @override
  String get formSoilLabel => 'Substrat / Terre';

  @override
  String get soilBalanced => 'Terreau universel équilibré';

  @override
  String get soilInorganic => 'Minéral / Drainage rapide (Cactus)';

  @override
  String get soilBarkOrchid => 'Écorce de pin (Orchidées)';

  @override
  String get soilPeatHeavy => 'Riche en tourbe (Rétention d\'eau)';

  @override
  String get soilSandyCoastal => 'Sableux / Côtier';

  @override
  String get soilClayHeavy => 'Argileux / Lourd';

  @override
  String get soilRockyChalky => 'Rocailleux / Calcaire';

  @override
  String formPotVolume(String volume) {
    return 'Volume du pot : $volume L';
  }

  @override
  String formRootDepth(int cm) {
    return 'Profondeur des racines : $cm cm';
  }

  @override
  String get formMulchLabel => 'Paillage de surface appliqué';

  @override
  String get formShelteredLabel => 'Sous abri / auvent (protégée de la pluie)';

  @override
  String get formDormantLabel => 'La plante est actuellement en dormance';

  @override
  String get tourTitle => 'Guide rapide';

  @override
  String get tourStep1Title => '1. Ajoutez vos plantes';

  @override
  String get tourStep1Desc =>
      'Appuyez sur « Nouvelle plante » en bas à droite. Saisissez un nom ou une espèce et l\'application suggérera automatiquement le substrat et la fréquence d\'arrosage.';

  @override
  String get tourStep2Title => '2. Arrosage rapide et gestes';

  @override
  String get tourStep2Desc =>
      'Appuyez sur l\'icône de goutte sur une carte (ou glissez vers la droite en vue liste) pour enregistrer un arrosage. Glissez vers la gauche pour supprimer.';

  @override
  String get tourStep3Title => '3. Smart Engine et engrais (NPK)';

  @override
  String get tourStep3Desc =>
      'Le moteur intelligent intègre la météo locale (ET₀, pluie, gel), le matériau du pot et affiche un badge « NPK » lorsqu\'un apport d\'engrais est nécessaire.';

  @override
  String get tourStep4Title => '4. Hors ligne d\'abord et Cloud facultatif';

  @override
  String get tourStep4Desc =>
      'Aucun compte requis pour commencer ! Quand vous le souhaitez, appuyez sur l\'icône de profil en haut à droite pour synchroniser vos appareils.';

  @override
  String get tourBack => 'Précédent';

  @override
  String get tourSkip => 'Passer';

  @override
  String get tourNext => 'Suivant';

  @override
  String get tourStart => 'C\'est parti !';

  @override
  String weatherMetricsLine(int humidity, int wind, String et0) {
    return 'Humidité $humidity% • Vent $wind km/h • ET₀ $et0 mm';
  }

  @override
  String get weatherRefresh => 'Actualiser';

  @override
  String weatherFrostAlertSensitive(int temp, int count) {
    return 'Risque de gel ($temp°C) ! Vous avez $count plantes extérieures sensibles — protégez-les.';
  }

  @override
  String weatherFrostAlertGeneral(int temp) {
    return 'Températures basses ($temp°C) — vérifiez vos plantes extérieures sensibles.';
  }

  @override
  String weatherHeatwaveAlert(int temp) {
    return 'Canicule ($temp°C) — arrosez tôt le matin, ombragez et suspendez l\'engrais.';
  }

  @override
  String weatherRainAlert(String rain) {
    return 'Pluie prévue (~$rain mm) — vérifiez vos plantes extérieures avant d\'arroser.';
  }

  @override
  String get weatherSelectLocation => 'Choisir l\'emplacement';

  @override
  String get weatherSearchCityHint =>
      'Rechercher une ville (ex. Paris, Lyon, Athènes)...';

  @override
  String get samplePothosName => 'Pothos (Démo)';

  @override
  String get sampleMonsteraName => 'Monstera (Démo)';

  @override
  String get sampleSeaDaffodilName => 'Lis de mer (Démo)';

  @override
  String wateredMultipleSuccess(int count) {
    return '$count plantes arrosées !';
  }

  @override
  String get listViewTooltip => 'Vue liste';

  @override
  String get gridViewTooltip => 'Vue grille';

  @override
  String get lightModeTooltip => 'Mode clair';

  @override
  String get darkModeTooltip => 'Mode sombre';

  @override
  String get sortTooltip => 'Trier';

  @override
  String get moreTooltip => 'Plus';

  @override
  String get lightModeMenu => 'Mode clair';

  @override
  String get darkModeMenu => 'Mode sombre';

  @override
  String get languageMenu => 'Langue';

  @override
  String thirstyCountText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantes ont besoin d\'eau',
      one: '1 plante a besoin d\'eau',
    );
    return '$_temp0';
  }

  @override
  String waterAllBtn(int count) {
    return 'Tout arroser ($count)';
  }

  @override
  String get welcomeTitle => 'Bienvenue sur Plant Tracker !';

  @override
  String get welcomeSubtitle =>
      'Votre assistant intelligent d\'arrosage et de fertilisation.';

  @override
  String get welcomeStep1 =>
      'Ajoutez une plante (ou choisissez une espèce dans les préréglages botaniques).';

  @override
  String get welcomeStep2 =>
      'Définissez l\'emplacement, le pot et le substrat pour un suivi adapté à la météo.';

  @override
  String get welcomeStep3 =>
      'Recevez des rappels le matin lorsqu\'un arrosage ou un apport NPK est nécessaire.';

  @override
  String get welcomeAddFirstBtn => 'Ajouter votre première plante';

  @override
  String get welcomeTryDemoBtn => 'Essayer avec 3 plantes exemples (Démo)';

  @override
  String get fertilizerDueTooltip => 'Engrais recommandé !';
}
