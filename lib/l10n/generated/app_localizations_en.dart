// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Plant Tracker';

  @override
  String get myPlants => 'Plants';

  @override
  String get searchHint => 'Search by name or species...';

  @override
  String get filterAll => 'All';

  @override
  String get filterThirsty => 'Thirsty 💧';

  @override
  String get filterOk => 'Healthy 🌿';

  @override
  String get noPlantsFound => 'No plants found.';

  @override
  String get newPlant => 'New Plant';

  @override
  String get editPlant => 'Edit Plant';

  @override
  String get addPlant => 'Add Plant';

  @override
  String get savePlant => 'Save Plant';

  @override
  String get updatePlant => 'Update Plant';

  @override
  String get deletePlant => 'Delete Plant';

  @override
  String confirmDelete(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get water => 'Water';

  @override
  String get undo => 'UNDO';

  @override
  String plantWatered(String name) {
    return 'Plant \"$name\" was watered! 💧';
  }

  @override
  String get needsWater => 'Needs water!';

  @override
  String nextWateringIn(int days) {
    return 'Next watering in $days days';
  }

  @override
  String get navPlants => 'Plants';

  @override
  String get navStats => 'Statistics';

  @override
  String get sortNeedsWater => 'Most thirsty first';

  @override
  String get sortName => 'Alphabetical (A-Z)';

  @override
  String get sortRecent => 'Recently watered';

  @override
  String get statsTitle => 'Care Statistics';

  @override
  String get statsTotal => 'Total';

  @override
  String get statsThirsty => 'Thirsty';

  @override
  String get statsAvgInterval => 'Avg Interval';

  @override
  String get hydrationState => 'Hydration State';

  @override
  String get plantsByLocation => 'Plants by Location';

  @override
  String get locBalconySouth => 'South Balcony';

  @override
  String get locBalconyNorth => 'North Balcony';

  @override
  String get locLivingRoom => 'Living Room';

  @override
  String get locOffice => 'Office';

  @override
  String get locBedroom => 'Bedroom';

  @override
  String get locGarden => 'Garden';

  @override
  String get plantHelichrysum => 'Curry Plant';

  @override
  String get plantBlackPine => 'Black Pine';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get calendarTitle => 'Watering Calendar';

  @override
  String get calendarWatered => 'Watered';

  @override
  String get calendarDue => 'Needs water';

  @override
  String get calendarUpcoming => 'Scheduled';

  @override
  String get calendarNoEvents => 'No watering events for this day.';

  @override
  String get calendarToday => 'Today';

  @override
  String get accountTitle => 'Account Management';

  @override
  String get accountPhotoUpdated => 'Profile photo updated!';

  @override
  String accountPhotoError(String error) {
    return 'Error updating photo: $error';
  }

  @override
  String get accountChooseGallery => 'Choose from Gallery';

  @override
  String get accountTakePhoto => 'Take Photo';

  @override
  String get accountRemovePhoto => 'Remove Photo';

  @override
  String get accountDetailsSaved => 'Details saved!';

  @override
  String accountSaveError(String error) {
    return 'Error saving details: $error';
  }

  @override
  String get accountChangePasswordTitle => 'Change Password';

  @override
  String get accountCurrentPassword => 'Current password';

  @override
  String get accountRequiredField => 'Required field';

  @override
  String get accountNewPasswordHint => 'New password (min. 6 characters)';

  @override
  String get accountMinChars => 'At least 6 characters';

  @override
  String get accountSave => 'Save';

  @override
  String get accountPasswordChanged => 'Password changed successfully!';

  @override
  String get accountWrongCurrentPassword => 'Incorrect current password.';

  @override
  String get accountPasswordChangeError => 'Error changing password.';

  @override
  String get accountDeleteTitle => 'Permanent Account Deletion';

  @override
  String get accountDeleteWarning =>
      'This action is irreversible. Your account and all saved plants in the cloud will be permanently deleted.';

  @override
  String get accountConfirmPassword => 'Confirm your password';

  @override
  String get accountEnterPassword => 'Enter your password';

  @override
  String get accountDeletedSuccess =>
      'Your account has been permanently deleted.';

  @override
  String get accountWrongPassword => 'Incorrect password.';

  @override
  String get accountDeleteFailed => 'Failed to delete account.';

  @override
  String get accountDeleteConfirmBtn => 'Delete Permanently';

  @override
  String get accountDefaultUser => 'Plant Tracker User';

  @override
  String get accountPersonalInfo => 'Personal Information';

  @override
  String get accountDisplayName => 'Display Name';

  @override
  String get accountEmailLabel => 'Account Email';

  @override
  String get accountSaveChanges => 'Save Changes';

  @override
  String get accountLogout => 'Sign Out';

  @override
  String get accountLogoutSubtitle => 'Return to local guest mode';

  @override
  String get accountDeleteBtn => 'Delete Account';

  @override
  String get authTitle => 'Account & Sync';

  @override
  String get authConnectedAccount => 'Connected Account';

  @override
  String get authCreateAccountTitle => 'Create Account';

  @override
  String get authSignInTitle => 'Sign In to Your Account';

  @override
  String get authCreateAccountSubtitle =>
      'Save your plants and watering history to the cloud to access them from any device.';

  @override
  String get authSignInSubtitle => 'Sign in to restore your saved plants.';

  @override
  String get authDisplayNameOptional => 'Display Name (optional)';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authInvalidEmail => 'Please enter a valid email.';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordMinChars => 'At least 6 characters.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String authResetEmailSent(String email) {
    return 'Password reset email sent to $email.';
  }

  @override
  String get authEnterEmailFirst => 'Please enter your email first.';

  @override
  String get authRegisterAndSyncBtn => 'Sign Up & Sync';

  @override
  String get authSignInBtn => 'Sign In';

  @override
  String get authHaveAccountSignIn => 'Already have an account? Sign In';

  @override
  String get authNewUserCreateAccount => 'New user? Create an account';

  @override
  String get authRegisterSuccess =>
      'Account created and your plants are synced!';

  @override
  String get authSignInSuccess => 'Signed in successfully!';

  @override
  String get authErrorEmailInUse =>
      'This email is already in use. Try signing in.';

  @override
  String get authErrorInvalidEmail => 'Invalid email address.';

  @override
  String get authErrorWeakPassword => 'Password must be at least 6 characters.';

  @override
  String get authErrorInvalidCredential => 'Incorrect email or password.';

  @override
  String get authErrorGeneric => 'An authentication error occurred.';

  @override
  String get languageTitle => 'Language';

  @override
  String get notificationFertilizerTag => '(+ Fertilizer / NPK)';

  @override
  String get aboutTitle => 'About App';

  @override
  String get aboutSubtitle =>
      'Smart watering, fertilizing, and microclimate management for indoor, balcony, and garden plants.';

  @override
  String get aboutKeyFeatures => 'Key Features';

  @override
  String get aboutFeatureSmartTitle => 'Smart Watering Engine';

  @override
  String get aboutFeatureSmartDesc =>
      'Calculates watering intervals using evapotranspiration (ET₀), daylight hours, pot material/volume, substrate, and seasonal dormancy.';

  @override
  String get aboutFeatureWeatherTitle => 'Live Weather & Rainwater Offset';

  @override
  String get aboutFeatureWeatherDesc =>
      'Automatically offsets intervals for unsheltered outdoor plants on forecasted rain and alerts for frost or heatwaves.';

  @override
  String get aboutFeatureFertilizerTitle => 'Smart Fertilizer Engine (NPK)';

  @override
  String get aboutFeatureFertilizerDesc =>
      'Tracks feeding cycles per plant category and pauses fertilizing during dormancy or extreme heat.';

  @override
  String get aboutFeatureCalibrationTitle =>
      'Adaptive Calibration & Botanical Lookup';

  @override
  String get aboutFeatureCalibrationDesc =>
      'Refines base intervals from your watering history and auto-fills presets from botanical species.';

  @override
  String get aboutFeatureSyncTitle => 'Hybrid Sync (Offline + Cloud)';

  @override
  String get aboutFeatureSyncDesc =>
      'Instant offline-first local cache with optional multi-device cloud synchronization.';

  @override
  String get aboutHowSmartWorks => 'How Smart Engine Works';

  @override
  String get aboutOpenSourceLicenses => 'Open Source Licenses';

  @override
  String detailFertilizerRecorded(String name) {
    return 'Recorded fertilizing for $name';
  }

  @override
  String get detailSmartCareTitle => 'Smart Care Engine';

  @override
  String get detailHowItWorks => 'How does it work?';

  @override
  String detailSmartSuggestion(int suggested, int base) {
    return 'Based on season and exposure, watering every $suggested days is suggested (instead of $base).';
  }

  @override
  String get detailEnableSmartMode => 'Enable Smart Mode';

  @override
  String get detailFertilizerAdvisorTitle => 'Fertilizer Advisor';

  @override
  String get detailMarkFertilized => 'Mark as Fertilized';

  @override
  String get detailStatusNeedsWater => 'Needs water now';

  @override
  String get detailStatusGood => 'Hydration is good';

  @override
  String get detailStatusOverdue => 'Watering due date has passed.';

  @override
  String detailStatusNextIn(int days) {
    return 'Next watering in $days days.';
  }

  @override
  String get detailCareInfoTitle => 'Care Information';

  @override
  String get detailFrequency => 'Frequency';

  @override
  String detailFrequencySmart(int effective, int base) {
    return '✨ Every $effective days (base: $base)';
  }

  @override
  String detailFrequencyManual(int days) {
    return 'Every $days days';
  }

  @override
  String get detailLastWatered => 'Last Watered';

  @override
  String get detailLocation => 'Location';

  @override
  String get detailHistoryTitle => 'Watering History';

  @override
  String get detailNoHistory => 'No previous watering records.';

  @override
  String detailRecordNumber(int number) {
    return 'Record #$number';
  }

  @override
  String get detailMarkWateredToday => 'Mark as Watered Today';

  @override
  String get statsDaysShort => 'd';

  @override
  String get notifChannelImmediateName => 'Watering Reminders';

  @override
  String get notifChannelImmediateDesc =>
      'Notifications when a plant needs watering';

  @override
  String get notifChannelScheduledName => 'Scheduled Waterings';

  @override
  String get notifChannelScheduledDesc =>
      'Automatic reminders based on watering schedule';

  @override
  String get notifTitleWatering => 'Time to Water! 💧';

  @override
  String notifBodyScheduled(String name) {
    return 'Your plant \"$name\" needs water today.';
  }

  @override
  String get smartInfoTitle => 'Smart Care Engine';

  @override
  String get smartInfoSeasonTitle => 'Adapts to season & daylight';

  @override
  String get smartInfoSeasonBody =>
      'Calculates daylight hours and monthly evaporation, automatically spacing out waterings in winter and increasing them in summer.';

  @override
  String get smartInfoPotTitle => 'Accounts for pot & substrate';

  @override
  String get smartInfoPotBody =>
      'Understands that terracotta pots in sun or orchid bark dry out much faster than plastic pots with peat-rich soil.';

  @override
  String get smartInfoFertTitle => 'Smart fertilizer recommendations';

  @override
  String get smartInfoFertBody =>
      'Tracks watering cycles, suggests suitable NPK ratios and dilution, and pauses feeding during heatwaves (>33°C) or dormancy.';

  @override
  String get smartInfoFooter =>
      'Your custom base interval always remains the anchor, and you can switch back to manual scheduling anytime.';

  @override
  String get smartInfoGotIt => 'Got it';

  @override
  String get formCommonNameLabel => 'Common Name (e.g. Pothos)';

  @override
  String get formCommonNameRequired => 'Please enter a name.';

  @override
  String get formSpeciesLabel => 'Species / Botanical name';

  @override
  String get formBaseIntervalLabel => 'Base reference interval (days)';

  @override
  String get formManualIntervalLabel => 'Watering frequency (days)';

  @override
  String get formIntervalRequired => 'Enter days.';

  @override
  String get formIntervalInvalid => 'Enter a valid number (> 0).';

  @override
  String get formLocationTitle => 'Plant Location';

  @override
  String get formSmartEngineTitle => 'Smart Care Engine';

  @override
  String get formSmartEngineSubtitle =>
      'Dynamically adjusts watering days by season, pot & soil, and tracks fertilizer needs.';

  @override
  String formSmartPreviewDays(int days) {
    return 'Calculated interval right now: $days days';
  }

  @override
  String get formPlantCategoryLabel => 'Plant Category';

  @override
  String get plantTypeStandard => 'Standard / Mediterranean';

  @override
  String get plantTypeTropical => 'Tropical / Foliage';

  @override
  String get plantTypeSucculent => 'Succulent / Cactus';

  @override
  String get plantTypeBulb => 'Flowering Bulb';

  @override
  String get plantTypeWoody => 'Woody / Conifer / Bonsai';

  @override
  String get envPot => 'In Pot';

  @override
  String get envGround => 'In Ground';

  @override
  String get formPotMaterialLabel => 'Pot Material';

  @override
  String get potPlastic => 'Plastic';

  @override
  String get potTerracotta => 'Terracotta (Clay)';

  @override
  String get potGlazedCeramic => 'Glazed Ceramic';

  @override
  String get potFabric => 'Fabric Pot';

  @override
  String get formSoilLabel => 'Soil / Substrate';

  @override
  String get soilBalanced => 'Balanced Potting Mix';

  @override
  String get soilInorganic => 'Gritty / Inorganic Succulent';

  @override
  String get soilBarkOrchid => 'Pine Bark (Orchids)';

  @override
  String get soilPeatHeavy => 'Peat-Heavy (Moisture retaining)';

  @override
  String get soilSandyCoastal => 'Sandy / Coastal';

  @override
  String get soilClayHeavy => 'Heavy Clay';

  @override
  String get soilRockyChalky => 'Rocky / Chalky';

  @override
  String formPotVolume(String volume) {
    return 'Pot volume: $volume L';
  }

  @override
  String formRootDepth(int cm) {
    return 'Root depth: $cm cm';
  }

  @override
  String get formMulchLabel => 'Surface Mulch applied';

  @override
  String get formShelteredLabel => 'Under roof/awning (sheltered from rain)';

  @override
  String get formDormantLabel => 'Plant is currently dormant';

  @override
  String get tourTitle => 'Quick Tour';

  @override
  String get tourStep1Title => '1. Add Your Plants';

  @override
  String get tourStep1Desc =>
      'Tap \"New Plant\" at the bottom right. Enter a name or species and the app will auto-suggest substrate and watering intervals.';

  @override
  String get tourStep2Title => '2. Quick Watering & Gestures';

  @override
  String get tourStep2Desc =>
      'Tap the water drop icon on any card (or swipe right in list view) to log watering. Swipe left to delete.';

  @override
  String get tourStep3Title => '3. Smart Engine & Fertilizing (NPK)';

  @override
  String get tourStep3Desc =>
      'The smart engine factors in local weather (ET₀, rain, frost), pot material, and shows an \"NPK\" badge when fertilizer is due.';

  @override
  String get tourStep4Title => '4. Offline-First & Optional Cloud';

  @override
  String get tourStep4Desc =>
      'No account required to start! Whenever you want, tap the profile icon at the top right to sync across devices.';

  @override
  String get tourBack => 'Back';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Get Started!';

  @override
  String weatherMetricsLine(int humidity, int wind, String et0) {
    return 'Humidity $humidity% • Wind $wind km/h • ET₀ $et0 mm';
  }

  @override
  String get weatherRefresh => 'Refresh';

  @override
  String weatherFrostAlertSensitive(int temp, int count) {
    return 'Frost risk ($temp°C)! You have $count sensitive outdoor plants — protect them.';
  }

  @override
  String weatherFrostAlertGeneral(int temp) {
    return 'Low temperatures ($temp°C) — check sensitive outdoor plants.';
  }

  @override
  String weatherHeatwaveAlert(int temp) {
    return 'Heatwave ($temp°C) — water early morning, provide shade & pause fertilizing.';
  }

  @override
  String weatherRainAlert(String rain) {
    return 'Rain expected (~$rain mm) — check outdoor plants before watering.';
  }

  @override
  String get weatherSelectLocation => 'Select Location';

  @override
  String get weatherSearchCityHint =>
      'Search city (e.g. London, Paris, Athens)...';

  @override
  String get samplePothosName => 'Pothos (Demo)';

  @override
  String get sampleMonsteraName => 'Monstera (Demo)';

  @override
  String get sampleSeaDaffodilName => 'Sea Daffodil (Demo)';

  @override
  String wateredMultipleSuccess(int count) {
    return 'Watered $count plants!';
  }

  @override
  String get listViewTooltip => 'List View';

  @override
  String get gridViewTooltip => 'Grid View';

  @override
  String get lightModeTooltip => 'Light Mode';

  @override
  String get darkModeTooltip => 'Dark Mode';

  @override
  String get sortTooltip => 'Sort';

  @override
  String get moreTooltip => 'More';

  @override
  String get lightModeMenu => 'Light mode';

  @override
  String get darkModeMenu => 'Dark mode';

  @override
  String get languageMenu => 'Language';

  @override
  String thirstyCountText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plants need water',
      one: '1 plant needs water',
    );
    return '$_temp0';
  }

  @override
  String waterAllBtn(int count) {
    return 'Water all ($count)';
  }

  @override
  String get welcomeTitle => 'Welcome to Plant Tracker!';

  @override
  String get welcomeSubtitle => 'Your smart watering & fertilizing assistant.';

  @override
  String get welcomeStep1 =>
      'Add a plant (or pick a species from the botanical presets).';

  @override
  String get welcomeStep2 =>
      'Set location, pot & substrate for weather-aware scheduling.';

  @override
  String get welcomeStep3 =>
      'Get morning reminders when watering or NPK feeding is due.';

  @override
  String get welcomeAddFirstBtn => 'Add your first plant';

  @override
  String get welcomeTryDemoBtn => 'Try with 3 sample plants (Demo)';

  @override
  String get fertilizerDueTooltip => 'Fertilizer due!';
}
