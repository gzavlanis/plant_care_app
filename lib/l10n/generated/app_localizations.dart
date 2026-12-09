import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In el, this message translates to:
  /// **'Plant Tracker'**
  String get appTitle;

  /// No description provided for @myPlants.
  ///
  /// In el, this message translates to:
  /// **'Φυτά'**
  String get myPlants;

  /// No description provided for @searchHint.
  ///
  /// In el, this message translates to:
  /// **'Αναζήτηση με όνομα ή είδος...'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In el, this message translates to:
  /// **'Όλα'**
  String get filterAll;

  /// No description provided for @filterThirsty.
  ///
  /// In el, this message translates to:
  /// **'Διψασμένα 💧'**
  String get filterThirsty;

  /// No description provided for @filterOk.
  ///
  /// In el, this message translates to:
  /// **'Εντάξει 🌿'**
  String get filterOk;

  /// No description provided for @noPlantsFound.
  ///
  /// In el, this message translates to:
  /// **'Δεν βρέθηκαν φυτά.'**
  String get noPlantsFound;

  /// No description provided for @newPlant.
  ///
  /// In el, this message translates to:
  /// **'Νέο Φυτό'**
  String get newPlant;

  /// No description provided for @editPlant.
  ///
  /// In el, this message translates to:
  /// **'Επεξεργασία Φυτού'**
  String get editPlant;

  /// No description provided for @addPlant.
  ///
  /// In el, this message translates to:
  /// **'Προσθήκη Φυτού'**
  String get addPlant;

  /// No description provided for @savePlant.
  ///
  /// In el, this message translates to:
  /// **'Αποθήκευση Φυτού'**
  String get savePlant;

  /// No description provided for @updatePlant.
  ///
  /// In el, this message translates to:
  /// **'Ενημέρωση Φυτού'**
  String get updatePlant;

  /// No description provided for @deletePlant.
  ///
  /// In el, this message translates to:
  /// **'Διαγραφή Φυτού'**
  String get deletePlant;

  /// No description provided for @confirmDelete.
  ///
  /// In el, this message translates to:
  /// **'Θέλεις σίγουρα να διαγράψεις το φυτό \"{name}\";'**
  String confirmDelete(String name);

  /// No description provided for @cancel.
  ///
  /// In el, this message translates to:
  /// **'Άκυρο'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In el, this message translates to:
  /// **'Διαγραφή'**
  String get delete;

  /// No description provided for @water.
  ///
  /// In el, this message translates to:
  /// **'Πότισμα'**
  String get water;

  /// No description provided for @undo.
  ///
  /// In el, this message translates to:
  /// **'ΑΝΑΙΡΕΣΗ'**
  String get undo;

  /// No description provided for @plantWatered.
  ///
  /// In el, this message translates to:
  /// **'Το φυτό \"{name}\" ποτίστηκε! 💧'**
  String plantWatered(String name);

  /// No description provided for @needsWater.
  ///
  /// In el, this message translates to:
  /// **'Χρειάζεται πότισμα!'**
  String get needsWater;

  /// No description provided for @nextWateringIn.
  ///
  /// In el, this message translates to:
  /// **'Επόμενο σε {days} μέρες'**
  String nextWateringIn(int days);

  /// No description provided for @navPlants.
  ///
  /// In el, this message translates to:
  /// **'Φυτά'**
  String get navPlants;

  /// No description provided for @navStats.
  ///
  /// In el, this message translates to:
  /// **'Στατιστικά'**
  String get navStats;

  /// No description provided for @sortNeedsWater.
  ///
  /// In el, this message translates to:
  /// **'Πιο διψασμένα πρώτα'**
  String get sortNeedsWater;

  /// No description provided for @sortName.
  ///
  /// In el, this message translates to:
  /// **'Αλφαβητικά (Α-Ω)'**
  String get sortName;

  /// No description provided for @sortRecent.
  ///
  /// In el, this message translates to:
  /// **'Πρόσφατα ποτισμένα'**
  String get sortRecent;

  /// No description provided for @statsTitle.
  ///
  /// In el, this message translates to:
  /// **'Στατιστικά Φροντίδας'**
  String get statsTitle;

  /// No description provided for @statsTotal.
  ///
  /// In el, this message translates to:
  /// **'Σύνολο'**
  String get statsTotal;

  /// No description provided for @statsThirsty.
  ///
  /// In el, this message translates to:
  /// **'Διψασμένα'**
  String get statsThirsty;

  /// No description provided for @statsAvgInterval.
  ///
  /// In el, this message translates to:
  /// **'Μ.Ο. Συχνότητας'**
  String get statsAvgInterval;

  /// No description provided for @hydrationState.
  ///
  /// In el, this message translates to:
  /// **'Κατάσταση Ενυδάτωσης'**
  String get hydrationState;

  /// No description provided for @plantsByLocation.
  ///
  /// In el, this message translates to:
  /// **'Φυτά ανά Χώρο'**
  String get plantsByLocation;

  /// No description provided for @locBalconySouth.
  ///
  /// In el, this message translates to:
  /// **'Νότιο Μπαλκόνι'**
  String get locBalconySouth;

  /// No description provided for @locBalconyNorth.
  ///
  /// In el, this message translates to:
  /// **'Βόρειο Μπαλκόνι'**
  String get locBalconyNorth;

  /// No description provided for @locLivingRoom.
  ///
  /// In el, this message translates to:
  /// **'Σαλόνι'**
  String get locLivingRoom;

  /// No description provided for @locOffice.
  ///
  /// In el, this message translates to:
  /// **'Γραφείο'**
  String get locOffice;

  /// No description provided for @locBedroom.
  ///
  /// In el, this message translates to:
  /// **'Υπνοδωμάτιο'**
  String get locBedroom;

  /// No description provided for @locGarden.
  ///
  /// In el, this message translates to:
  /// **'Κήπος'**
  String get locGarden;

  /// No description provided for @plantHelichrysum.
  ///
  /// In el, this message translates to:
  /// **'Ελίχρυσος'**
  String get plantHelichrysum;

  /// No description provided for @plantBlackPine.
  ///
  /// In el, this message translates to:
  /// **'Μαύρη Πεύκη'**
  String get plantBlackPine;

  /// No description provided for @navCalendar.
  ///
  /// In el, this message translates to:
  /// **'Ημερολόγιο'**
  String get navCalendar;

  /// No description provided for @calendarTitle.
  ///
  /// In el, this message translates to:
  /// **'Ημερολόγιο Ποτίσματος'**
  String get calendarTitle;

  /// No description provided for @calendarWatered.
  ///
  /// In el, this message translates to:
  /// **'Ποτίστηκε'**
  String get calendarWatered;

  /// No description provided for @calendarDue.
  ///
  /// In el, this message translates to:
  /// **'Θέλει πότισμα'**
  String get calendarDue;

  /// No description provided for @calendarUpcoming.
  ///
  /// In el, this message translates to:
  /// **'Προγραμματισμένο'**
  String get calendarUpcoming;

  /// No description provided for @calendarNoEvents.
  ///
  /// In el, this message translates to:
  /// **'Κανένα πότισμα για αυτή την ημέρα.'**
  String get calendarNoEvents;

  /// No description provided for @calendarToday.
  ///
  /// In el, this message translates to:
  /// **'Σήμερα'**
  String get calendarToday;

  /// No description provided for @accountTitle.
  ///
  /// In el, this message translates to:
  /// **'Διαχείριση Λογαριασμού'**
  String get accountTitle;

  /// No description provided for @accountPhotoUpdated.
  ///
  /// In el, this message translates to:
  /// **'Η φωτογραφία προφίλ ενημερώθηκε!'**
  String get accountPhotoUpdated;

  /// No description provided for @accountPhotoError.
  ///
  /// In el, this message translates to:
  /// **'Σφάλμα ενημέρωσης φωτογραφίας: {error}'**
  String accountPhotoError(String error);

  /// No description provided for @accountChooseGallery.
  ///
  /// In el, this message translates to:
  /// **'Επιλογή από τη Συλλογή'**
  String get accountChooseGallery;

  /// No description provided for @accountTakePhoto.
  ///
  /// In el, this message translates to:
  /// **'Λήψη Φωτογραφίας'**
  String get accountTakePhoto;

  /// No description provided for @accountRemovePhoto.
  ///
  /// In el, this message translates to:
  /// **'Αφαίρεση Φωτογραφίας'**
  String get accountRemovePhoto;

  /// No description provided for @accountDetailsSaved.
  ///
  /// In el, this message translates to:
  /// **'Τα στοιχεία αποθηκεύτηκαν!'**
  String get accountDetailsSaved;

  /// No description provided for @accountSaveError.
  ///
  /// In el, this message translates to:
  /// **'Σφάλμα αποθήκευσης: {error}'**
  String accountSaveError(String error);

  /// No description provided for @accountChangePasswordTitle.
  ///
  /// In el, this message translates to:
  /// **'Αλλαγή Κωδικού Πρόσβασης'**
  String get accountChangePasswordTitle;

  /// No description provided for @accountCurrentPassword.
  ///
  /// In el, this message translates to:
  /// **'Τρέχων κωδικός'**
  String get accountCurrentPassword;

  /// No description provided for @accountRequiredField.
  ///
  /// In el, this message translates to:
  /// **'Υποχρεωτικό πεδίο'**
  String get accountRequiredField;

  /// No description provided for @accountNewPasswordHint.
  ///
  /// In el, this message translates to:
  /// **'Νέος κωδικός (τουλ. 6 χαρακτήρες)'**
  String get accountNewPasswordHint;

  /// No description provided for @accountMinChars.
  ///
  /// In el, this message translates to:
  /// **'Τουλάχιστον 6 χαρακτήρες'**
  String get accountMinChars;

  /// No description provided for @accountSave.
  ///
  /// In el, this message translates to:
  /// **'Αποθήκευση'**
  String get accountSave;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In el, this message translates to:
  /// **'Ο κωδικός πρόσβασης άλλαξε επιτυχώς!'**
  String get accountPasswordChanged;

  /// No description provided for @accountWrongCurrentPassword.
  ///
  /// In el, this message translates to:
  /// **'Λάθος τρέχων κωδικός.'**
  String get accountWrongCurrentPassword;

  /// No description provided for @accountPasswordChangeError.
  ///
  /// In el, this message translates to:
  /// **'Σφάλμα αλλαγής κωδικού.'**
  String get accountPasswordChangeError;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In el, this message translates to:
  /// **'Οριστική Διαγραφή Λογαριασμού'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteWarning.
  ///
  /// In el, this message translates to:
  /// **'Η ενέργεια αυτή είναι μη αναστρέψιμη. Θα διαγραφούν μόνιμα ο λογαριασμός σας και όλα τα αποθηκευμένα φυτά από το cloud.'**
  String get accountDeleteWarning;

  /// No description provided for @accountConfirmPassword.
  ///
  /// In el, this message translates to:
  /// **'Επιβεβαιώστε τον κωδικό σας'**
  String get accountConfirmPassword;

  /// No description provided for @accountEnterPassword.
  ///
  /// In el, this message translates to:
  /// **'Εισάγετε τον κωδικό σας'**
  String get accountEnterPassword;

  /// No description provided for @accountDeletedSuccess.
  ///
  /// In el, this message translates to:
  /// **'Ο λογαριασμός σας διαγράφηκε οριστικά.'**
  String get accountDeletedSuccess;

  /// No description provided for @accountWrongPassword.
  ///
  /// In el, this message translates to:
  /// **'Λάθος κωδικός πρόσβασης.'**
  String get accountWrongPassword;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In el, this message translates to:
  /// **'Αποτυχία διαγραφής λογαριασμού.'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleteConfirmBtn.
  ///
  /// In el, this message translates to:
  /// **'Οριστική Διαγραφή'**
  String get accountDeleteConfirmBtn;

  /// No description provided for @accountDefaultUser.
  ///
  /// In el, this message translates to:
  /// **'Χρήστης Plant Tracker'**
  String get accountDefaultUser;

  /// No description provided for @accountPersonalInfo.
  ///
  /// In el, this message translates to:
  /// **'Προσωπικά Στοιχεία'**
  String get accountPersonalInfo;

  /// No description provided for @accountDisplayName.
  ///
  /// In el, this message translates to:
  /// **'Όνομα Εμφάνισης'**
  String get accountDisplayName;

  /// No description provided for @accountEmailLabel.
  ///
  /// In el, this message translates to:
  /// **'Email Λογαριασμού'**
  String get accountEmailLabel;

  /// No description provided for @accountSaveChanges.
  ///
  /// In el, this message translates to:
  /// **'Αποθήκευση Αλλαγών'**
  String get accountSaveChanges;

  /// No description provided for @accountLogout.
  ///
  /// In el, this message translates to:
  /// **'Αποσύνδεση'**
  String get accountLogout;

  /// No description provided for @accountLogoutSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Επιστροφή σε τοπική λειτουργία επισκέπτη'**
  String get accountLogoutSubtitle;

  /// No description provided for @accountDeleteBtn.
  ///
  /// In el, this message translates to:
  /// **'Διαγραφή Λογαριασμού'**
  String get accountDeleteBtn;

  /// No description provided for @authTitle.
  ///
  /// In el, this message translates to:
  /// **'Λογαριασμός & Συγχρονισμός'**
  String get authTitle;

  /// No description provided for @authConnectedAccount.
  ///
  /// In el, this message translates to:
  /// **'Συνδεδεμένος Λογαριασμός'**
  String get authConnectedAccount;

  /// No description provided for @authCreateAccountTitle.
  ///
  /// In el, this message translates to:
  /// **'Δημιουργία Λογαριασμού'**
  String get authCreateAccountTitle;

  /// No description provided for @authSignInTitle.
  ///
  /// In el, this message translates to:
  /// **'Σύνδεση στον Λογαριασμό σας'**
  String get authSignInTitle;

  /// No description provided for @authCreateAccountSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Αποθηκεύστε τα φυτά και το ιστορικό ποτίσματος στο cloud ώστε να έχετε πρόσβαση από κάθε συσκευή.'**
  String get authCreateAccountSubtitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Συνδεθείτε για να ανακτήσετε τα αποθηκευμένα φυτά σας.'**
  String get authSignInSubtitle;

  /// No description provided for @authDisplayNameOptional.
  ///
  /// In el, this message translates to:
  /// **'Όνομα Εμφάνισης (προαιρετικό)'**
  String get authDisplayNameOptional;

  /// No description provided for @authEmailLabel.
  ///
  /// In el, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authInvalidEmail.
  ///
  /// In el, this message translates to:
  /// **'Εισάγετε έγκυρο email.'**
  String get authInvalidEmail;

  /// No description provided for @authPasswordLabel.
  ///
  /// In el, this message translates to:
  /// **'Κωδικός πρόσβασης'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordMinChars.
  ///
  /// In el, this message translates to:
  /// **'Τουλάχιστον 6 χαρακτήρες.'**
  String get authPasswordMinChars;

  /// No description provided for @authForgotPassword.
  ///
  /// In el, this message translates to:
  /// **'Ξεχάσατε τον κωδικό σας;'**
  String get authForgotPassword;

  /// No description provided for @authResetEmailSent.
  ///
  /// In el, this message translates to:
  /// **'Στάλθηκε email επαναφοράς κωδικού στο {email}.'**
  String authResetEmailSent(String email);

  /// No description provided for @authEnterEmailFirst.
  ///
  /// In el, this message translates to:
  /// **'Συμπληρώστε πρώτα το email σας.'**
  String get authEnterEmailFirst;

  /// No description provided for @authRegisterAndSyncBtn.
  ///
  /// In el, this message translates to:
  /// **'Εγγραφή & Συγχρονισμός'**
  String get authRegisterAndSyncBtn;

  /// No description provided for @authSignInBtn.
  ///
  /// In el, this message translates to:
  /// **'Σύνδεση'**
  String get authSignInBtn;

  /// No description provided for @authHaveAccountSignIn.
  ///
  /// In el, this message translates to:
  /// **'Έχετε ήδη λογαριασμό; Σύνδεση'**
  String get authHaveAccountSignIn;

  /// No description provided for @authNewUserCreateAccount.
  ///
  /// In el, this message translates to:
  /// **'Νέος χρήστης; Δημιουργία λογαριασμού'**
  String get authNewUserCreateAccount;

  /// No description provided for @authRegisterSuccess.
  ///
  /// In el, this message translates to:
  /// **'Ο λογαριασμός δημιουργήθηκε και τα φυτά σας συγχρονίστηκαν!'**
  String get authRegisterSuccess;

  /// No description provided for @authSignInSuccess.
  ///
  /// In el, this message translates to:
  /// **'Επιτυχής σύνδεση!'**
  String get authSignInSuccess;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In el, this message translates to:
  /// **'Αυτό το email χρησιμοποιείται ήδη. Δοκιμάστε Σύνδεση.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In el, this message translates to:
  /// **'Μη έγκυρη διεύθυνση email.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In el, this message translates to:
  /// **'Ο κωδικός πρέπει να έχει τουλάχιστον 6 χαρακτήρες.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorInvalidCredential.
  ///
  /// In el, this message translates to:
  /// **'Λάθος email ή κωδικός πρόσβασης.'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorGeneric.
  ///
  /// In el, this message translates to:
  /// **'Προέκυψε σφάλμα αυθεντικοποίησης.'**
  String get authErrorGeneric;

  /// No description provided for @languageTitle.
  ///
  /// In el, this message translates to:
  /// **'Γλώσσα'**
  String get languageTitle;

  /// No description provided for @notificationFertilizerTag.
  ///
  /// In el, this message translates to:
  /// **'(+ Fertilizer / NPK)'**
  String get notificationFertilizerTag;

  /// No description provided for @aboutTitle.
  ///
  /// In el, this message translates to:
  /// **'Σχετικά με την εφαρμογή'**
  String get aboutTitle;

  /// No description provided for @aboutSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Έξυπνη διαχείριση ποτίσματος, λίπανσης και μικροκλίματος για φυτά εσωτερικού χώρου, μπαλκονιού και κήπου.'**
  String get aboutSubtitle;

  /// No description provided for @aboutKeyFeatures.
  ///
  /// In el, this message translates to:
  /// **'Βασικές Δυνατότητες'**
  String get aboutKeyFeatures;

  /// No description provided for @aboutFeatureSmartTitle.
  ///
  /// In el, this message translates to:
  /// **'Smart Watering Engine'**
  String get aboutFeatureSmartTitle;

  /// No description provided for @aboutFeatureSmartDesc.
  ///
  /// In el, this message translates to:
  /// **'Υπολογίζει τις ημέρες ποτίσματος βάσει εξατμισοδιαπνοής (ET₀), διάρκειας ημέρας, υλικού/όγκου γλάστρας, υποστρώματος και εποχικού ληθάργου.'**
  String get aboutFeatureSmartDesc;

  /// No description provided for @aboutFeatureWeatherTitle.
  ///
  /// In el, this message translates to:
  /// **'Live Καιρός & Πίστωση Βροχής'**
  String get aboutFeatureWeatherTitle;

  /// No description provided for @aboutFeatureWeatherDesc.
  ///
  /// In el, this message translates to:
  /// **'Προσαρμόζει αυτόματα το πρόγραμμα για ακάλυπτα εξωτερικά φυτά όταν προβλέπεται βροχή και προειδοποιεί για παγετό ή καύσωνα.'**
  String get aboutFeatureWeatherDesc;

  /// No description provided for @aboutFeatureFertilizerTitle.
  ///
  /// In el, this message translates to:
  /// **'Έξυπνος Οδηγός Λίπανσης (NPK)'**
  String get aboutFeatureFertilizerTitle;

  /// No description provided for @aboutFeatureFertilizerDesc.
  ///
  /// In el, this message translates to:
  /// **'Ειδοποιεί πότε απαιτείται λίπανση ανά κατηγορία φυτού και παγώνει τη λίπανση σε λήθαργο ή ακραία ζέστη.'**
  String get aboutFeatureFertilizerDesc;

  /// No description provided for @aboutFeatureCalibrationTitle.
  ///
  /// In el, this message translates to:
  /// **'Αυτο-βαθμονόμηση & Βοτανική Βάση'**
  String get aboutFeatureCalibrationTitle;

  /// No description provided for @aboutFeatureCalibrationDesc.
  ///
  /// In el, this message translates to:
  /// **'Βελτιώνει σταδιακά τη βασική συχνότητα από το ιστορικό ποτισμάτων σου και προσυμπληρώνει παραμέτρους ανά επιστημονικό είδος.'**
  String get aboutFeatureCalibrationDesc;

  /// No description provided for @aboutFeatureSyncTitle.
  ///
  /// In el, this message translates to:
  /// **'Υβριδικός Συγχρονισμός (Offline + Cloud)'**
  String get aboutFeatureSyncTitle;

  /// No description provided for @aboutFeatureSyncDesc.
  ///
  /// In el, this message translates to:
  /// **'Άμεση τοπική αποθήκευση χωρίς καθυστέρηση και προαιρετικός συγχρονισμός σε πολλές συσκευές μέσω λογαριασμού.'**
  String get aboutFeatureSyncDesc;

  /// No description provided for @aboutHowSmartWorks.
  ///
  /// In el, this message translates to:
  /// **'Πώς λειτουργεί το Smart Engine'**
  String get aboutHowSmartWorks;

  /// No description provided for @aboutOpenSourceLicenses.
  ///
  /// In el, this message translates to:
  /// **'Άδειες Ανοιχτού Κώδικα'**
  String get aboutOpenSourceLicenses;

  /// No description provided for @detailFertilizerRecorded.
  ///
  /// In el, this message translates to:
  /// **'Καταγράφηκε η λίπανση για: {name}'**
  String detailFertilizerRecorded(String name);

  /// No description provided for @detailSmartCareTitle.
  ///
  /// In el, this message translates to:
  /// **'Έξυπνη Φροντίδα'**
  String get detailSmartCareTitle;

  /// No description provided for @detailHowItWorks.
  ///
  /// In el, this message translates to:
  /// **'Πώς λειτουργεί;'**
  String get detailHowItWorks;

  /// No description provided for @detailSmartSuggestion.
  ///
  /// In el, this message translates to:
  /// **'Με βάση την εποχή και τη θέση του, προτείνεται πότισμα κάθε {suggested} ημέρες (αντί για {base}).'**
  String detailSmartSuggestion(int suggested, int base);

  /// No description provided for @detailEnableSmartMode.
  ///
  /// In el, this message translates to:
  /// **'Ενεργοποίηση'**
  String get detailEnableSmartMode;

  /// No description provided for @detailFertilizerAdvisorTitle.
  ///
  /// In el, this message translates to:
  /// **'Σύσταση Λίπανσης'**
  String get detailFertilizerAdvisorTitle;

  /// No description provided for @detailMarkFertilized.
  ///
  /// In el, this message translates to:
  /// **'Καταγραφή Λίπανσης'**
  String get detailMarkFertilized;

  /// No description provided for @detailStatusNeedsWater.
  ///
  /// In el, this message translates to:
  /// **'Χρειάζεται άμεσα πότισμα'**
  String get detailStatusNeedsWater;

  /// No description provided for @detailStatusGood.
  ///
  /// In el, this message translates to:
  /// **'Εντάξει με το νερό'**
  String get detailStatusGood;

  /// No description provided for @detailStatusOverdue.
  ///
  /// In el, this message translates to:
  /// **'Έχει περάσει η προθεσμία ποτίσματος.'**
  String get detailStatusOverdue;

  /// No description provided for @detailStatusNextIn.
  ///
  /// In el, this message translates to:
  /// **'Επόμενο πότισμα σε {days} ημέρες.'**
  String detailStatusNextIn(int days);

  /// No description provided for @detailCareInfoTitle.
  ///
  /// In el, this message translates to:
  /// **'Πληροφορίες Φροντίδας'**
  String get detailCareInfoTitle;

  /// No description provided for @detailFrequency.
  ///
  /// In el, this message translates to:
  /// **'Συχνότητα'**
  String get detailFrequency;

  /// No description provided for @detailFrequencySmart.
  ///
  /// In el, this message translates to:
  /// **'✨ Κάθε {effective} ημέρες (βάση: {base})'**
  String detailFrequencySmart(int effective, int base);

  /// No description provided for @detailFrequencyManual.
  ///
  /// In el, this message translates to:
  /// **'Κάθε {days} ημέρες'**
  String detailFrequencyManual(int days);

  /// No description provided for @detailLastWatered.
  ///
  /// In el, this message translates to:
  /// **'Τελευταίο Πότισμα'**
  String get detailLastWatered;

  /// No description provided for @detailLocation.
  ///
  /// In el, this message translates to:
  /// **'Τοποθεσία'**
  String get detailLocation;

  /// No description provided for @detailHistoryTitle.
  ///
  /// In el, this message translates to:
  /// **'Ιστορικό Ποτισμάτων'**
  String get detailHistoryTitle;

  /// No description provided for @detailNoHistory.
  ///
  /// In el, this message translates to:
  /// **'Δεν υπάρχουν παλαιότερες καταγραφές.'**
  String get detailNoHistory;

  /// No description provided for @detailRecordNumber.
  ///
  /// In el, this message translates to:
  /// **'Καταγραφή #{number}'**
  String detailRecordNumber(int number);

  /// No description provided for @detailMarkWateredToday.
  ///
  /// In el, this message translates to:
  /// **'Σημείωση ως Ποτισμένο Σήμερα'**
  String get detailMarkWateredToday;

  /// No description provided for @statsDaysShort.
  ///
  /// In el, this message translates to:
  /// **'ημ'**
  String get statsDaysShort;

  /// No description provided for @notifChannelImmediateName.
  ///
  /// In el, this message translates to:
  /// **'Υπενθυμίσεις Ποτίσματος'**
  String get notifChannelImmediateName;

  /// No description provided for @notifChannelImmediateDesc.
  ///
  /// In el, this message translates to:
  /// **'Ειδοποιήσεις όταν κάποιο φυτό χρειάζεται πότισμα'**
  String get notifChannelImmediateDesc;

  /// No description provided for @notifChannelScheduledName.
  ///
  /// In el, this message translates to:
  /// **'Προγραμματισμένα Ποτίσματα'**
  String get notifChannelScheduledName;

  /// No description provided for @notifChannelScheduledDesc.
  ///
  /// In el, this message translates to:
  /// **'Αυτόματες υπενθυμίσεις βάσει συχνότητας ποτίσματος'**
  String get notifChannelScheduledDesc;

  /// No description provided for @notifTitleWatering.
  ///
  /// In el, this message translates to:
  /// **'Ώρα για Πότισμα! 💧'**
  String get notifTitleWatering;

  /// No description provided for @notifBodyScheduled.
  ///
  /// In el, this message translates to:
  /// **'Το φυτό \"{name}\" χρειάζεται νερό σήμερα.'**
  String notifBodyScheduled(String name);

  /// No description provided for @smartInfoTitle.
  ///
  /// In el, this message translates to:
  /// **'Έξυπνο Μοντέλο Φροντίδας'**
  String get smartInfoTitle;

  /// No description provided for @smartInfoSeasonTitle.
  ///
  /// In el, this message translates to:
  /// **'Προσαρμόζεται στην εποχή & το φως'**
  String get smartInfoSeasonTitle;

  /// No description provided for @smartInfoSeasonBody.
  ///
  /// In el, this message translates to:
  /// **'Υπολογίζει τη διάρκεια της ημέρας και την εξάτμιση κάθε μήνα, αραιώνοντας αυτόματα τα ποτίσματα τον χειμώνα και αυξάνοντάς τα το καλοκαίρι.'**
  String get smartInfoSeasonBody;

  /// No description provided for @smartInfoPotTitle.
  ///
  /// In el, this message translates to:
  /// **'Λαμβάνει υπόψη γλάστρα & υπόστρωμα'**
  String get smartInfoPotTitle;

  /// No description provided for @smartInfoPotBody.
  ///
  /// In el, this message translates to:
  /// **'Ξέρει ότι μια πήλινη γλάστρα στον ήλιο ή ο φλοιός ορχιδέας στεγνώνουν πολύ πιο γρήγορα από μια πλαστική γλάστρα με τύρφη.'**
  String get smartInfoPotBody;

  /// No description provided for @smartInfoFertTitle.
  ///
  /// In el, this message translates to:
  /// **'Έξυπνες προτάσεις λίπανσης'**
  String get smartInfoFertTitle;

  /// No description provided for @smartInfoFertBody.
  ///
  /// In el, this message translates to:
  /// **'Μετράει τα ποτίσματα, προτείνει κατάλληλο τύπο NPK και αραίωση, και μπλοκάρει τη λίπανση σε καύσωνα (>33°C) ή λήθαργο.'**
  String get smartInfoFertBody;

  /// No description provided for @smartInfoFooter.
  ///
  /// In el, this message translates to:
  /// **'Η δική σου βασική συχνότητα παραμένει πάντα το σημείο αναφοράς και μπορείς να επιστρέψεις σε χειροκίνητο πρόγραμμα ανά πάσα στιγμή.'**
  String get smartInfoFooter;

  /// No description provided for @smartInfoGotIt.
  ///
  /// In el, this message translates to:
  /// **'Κατάλαβα'**
  String get smartInfoGotIt;

  /// No description provided for @formCommonNameLabel.
  ///
  /// In el, this message translates to:
  /// **'Κοινό Όνομα (π.χ. Πόθος)'**
  String get formCommonNameLabel;

  /// No description provided for @formCommonNameRequired.
  ///
  /// In el, this message translates to:
  /// **'Παρακαλώ συμπληρώστε όνομα.'**
  String get formCommonNameRequired;

  /// No description provided for @formSpeciesLabel.
  ///
  /// In el, this message translates to:
  /// **'Είδος / Βοτανικό όνομα'**
  String get formSpeciesLabel;

  /// No description provided for @formBaseIntervalLabel.
  ///
  /// In el, this message translates to:
  /// **'Βασική συχνότητα αναφοράς (ημέρες)'**
  String get formBaseIntervalLabel;

  /// No description provided for @formManualIntervalLabel.
  ///
  /// In el, this message translates to:
  /// **'Συχνότητα ποτίσματος (ημέρες)'**
  String get formManualIntervalLabel;

  /// No description provided for @formIntervalRequired.
  ///
  /// In el, this message translates to:
  /// **'Συμπληρώστε ημέρες.'**
  String get formIntervalRequired;

  /// No description provided for @formIntervalInvalid.
  ///
  /// In el, this message translates to:
  /// **'Δώστε έγκυρο αριθμό (> 0).'**
  String get formIntervalInvalid;

  /// No description provided for @formLocationTitle.
  ///
  /// In el, this message translates to:
  /// **'Τοποθεσία Φυτού'**
  String get formLocationTitle;

  /// No description provided for @formSmartEngineTitle.
  ///
  /// In el, this message translates to:
  /// **'Έξυπνη Φροντίδα (Smart Engine)'**
  String get formSmartEngineTitle;

  /// No description provided for @formSmartEngineSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Προσαρμόζει δυναμικά τις ημέρες ποτίσματος ανά εποχή, γλάστρα & υπόστρωμα και υπολογίζει πότε χρειάζεται λίπανση.'**
  String get formSmartEngineSubtitle;

  /// No description provided for @formSmartPreviewDays.
  ///
  /// In el, this message translates to:
  /// **'Υπολογισμένο διάστημα τώρα: {days} ημέρες'**
  String formSmartPreviewDays(int days);

  /// No description provided for @formPlantCategoryLabel.
  ///
  /// In el, this message translates to:
  /// **'Κατηγορία Φυτού'**
  String get formPlantCategoryLabel;

  /// No description provided for @plantTypeStandard.
  ///
  /// In el, this message translates to:
  /// **'Καλλωπιστικό / Μεσογειακό'**
  String get plantTypeStandard;

  /// No description provided for @plantTypeTropical.
  ///
  /// In el, this message translates to:
  /// **'Τροπικό / Φυλλώδες'**
  String get plantTypeTropical;

  /// No description provided for @plantTypeSucculent.
  ///
  /// In el, this message translates to:
  /// **'Παχύφυτο / Κάκτος'**
  String get plantTypeSucculent;

  /// No description provided for @plantTypeBulb.
  ///
  /// In el, this message translates to:
  /// **'Βολβώδες / Ανθοφόρο'**
  String get plantTypeBulb;

  /// No description provided for @plantTypeWoody.
  ///
  /// In el, this message translates to:
  /// **'Ξυλώδες / Κωνοφόρο / Bonsai'**
  String get plantTypeWoody;

  /// No description provided for @envPot.
  ///
  /// In el, this message translates to:
  /// **'Σε Γλάστρα'**
  String get envPot;

  /// No description provided for @envGround.
  ///
  /// In el, this message translates to:
  /// **'Σε Έδαφος'**
  String get envGround;

  /// No description provided for @formPotMaterialLabel.
  ///
  /// In el, this message translates to:
  /// **'Υλικό Γλάστρας'**
  String get formPotMaterialLabel;

  /// No description provided for @potPlastic.
  ///
  /// In el, this message translates to:
  /// **'Πλαστική'**
  String get potPlastic;

  /// No description provided for @potTerracotta.
  ///
  /// In el, this message translates to:
  /// **'Πήλινη (Terracotta)'**
  String get potTerracotta;

  /// No description provided for @potGlazedCeramic.
  ///
  /// In el, this message translates to:
  /// **'Εφυαλωμένη Κεραμική'**
  String get potGlazedCeramic;

  /// No description provided for @potFabric.
  ///
  /// In el, this message translates to:
  /// **'Υφασμάτινη (Fabric)'**
  String get potFabric;

  /// No description provided for @formSoilLabel.
  ///
  /// In el, this message translates to:
  /// **'Υπόστρωμα / Χώμα'**
  String get formSoilLabel;

  /// No description provided for @soilBalanced.
  ///
  /// In el, this message translates to:
  /// **'Γενικής χρήσης (Ισορροπημένο)'**
  String get soilBalanced;

  /// No description provided for @soilInorganic.
  ///
  /// In el, this message translates to:
  /// **'Ανόργανο / Ελαφρόπετρα-Περλίτης'**
  String get soilInorganic;

  /// No description provided for @soilBarkOrchid.
  ///
  /// In el, this message translates to:
  /// **'Φλοιός πεύκου (Ορχιδέες)'**
  String get soilBarkOrchid;

  /// No description provided for @soilPeatHeavy.
  ///
  /// In el, this message translates to:
  /// **'Πλούσιο σε τύρφη'**
  String get soilPeatHeavy;

  /// No description provided for @soilSandyCoastal.
  ///
  /// In el, this message translates to:
  /// **'Αμμώδες / Παράκτιο'**
  String get soilSandyCoastal;

  /// No description provided for @soilClayHeavy.
  ///
  /// In el, this message translates to:
  /// **'Αργιλώδες / Βαρύ'**
  String get soilClayHeavy;

  /// No description provided for @soilRockyChalky.
  ///
  /// In el, this message translates to:
  /// **'Πετρώδες / Ασβεστολιθικό'**
  String get soilRockyChalky;

  /// No description provided for @formPotVolume.
  ///
  /// In el, this message translates to:
  /// **'Όγκος γλάστρας: {volume} L'**
  String formPotVolume(String volume);

  /// No description provided for @formRootDepth.
  ///
  /// In el, this message translates to:
  /// **'Βάθος ρίζας: {cm} cm'**
  String formRootDepth(int cm);

  /// No description provided for @formMulchLabel.
  ///
  /// In el, this message translates to:
  /// **'Εδαφοκάλυψη (Mulch / Φλοιός)'**
  String get formMulchLabel;

  /// No description provided for @formShelteredLabel.
  ///
  /// In el, this message translates to:
  /// **'Υπό στέγαστρο (προστατευμένο από βροχή)'**
  String get formShelteredLabel;

  /// No description provided for @formDormantLabel.
  ///
  /// In el, this message translates to:
  /// **'Το φυτό βρίσκεται σε λήθαργο'**
  String get formDormantLabel;

  /// No description provided for @tourTitle.
  ///
  /// In el, this message translates to:
  /// **'Γρήγορος Οδηγός'**
  String get tourTitle;

  /// No description provided for @tourStep1Title.
  ///
  /// In el, this message translates to:
  /// **'1. Πρόσθεσε τα φυτά σου'**
  String get tourStep1Title;

  /// No description provided for @tourStep1Desc.
  ///
  /// In el, this message translates to:
  /// **'Πάτησε «Νέο Φυτό» κάτω δεξιά. Γράψε το όνομα ή το είδος και η εφαρμογή θα σου προτείνει αυτόματα υπόστρωμα και συχνότητα ποτίσματος.'**
  String get tourStep1Desc;

  /// No description provided for @tourStep2Title.
  ///
  /// In el, this message translates to:
  /// **'2. Γρήγορο Πότισμα & Χειρονομίες'**
  String get tourStep2Title;

  /// No description provided for @tourStep2Desc.
  ///
  /// In el, this message translates to:
  /// **'Πάτησε το εικονίδιο της σταγόνας σε κάθε κάρτα (ή σύρε δεξιά στη λίστα) για να καταγράψεις πότισμα. Σύρε αριστερά για διαγραφή.'**
  String get tourStep2Desc;

  /// No description provided for @tourStep3Title.
  ///
  /// In el, this message translates to:
  /// **'3. Smart Engine & Λίπανση (NPK)'**
  String get tourStep3Title;

  /// No description provided for @tourStep3Desc.
  ///
  /// In el, this message translates to:
  /// **'Ο έξυπνος αλγόριθμος υπολογίζει τον καιρό (ET₀, βροχή, παγετό), το υλικό της γλάστρας και εμφανίζει badge «NPK» όταν έρθει η ώρα για λίπασμα.'**
  String get tourStep3Desc;

  /// No description provided for @tourStep4Title.
  ///
  /// In el, this message translates to:
  /// **'4. Λειτουργία Offline & Προαιρετικό Cloud'**
  String get tourStep4Title;

  /// No description provided for @tourStep4Desc.
  ///
  /// In el, this message translates to:
  /// **'Δεν χρειάζεσαι λογαριασμό για να ξεκινήσεις! Όποτε θελήσεις, πάτησε το εικονίδιο προφίλ πάνω δεξιά για συγχρονισμό σε άλλες συσκευές.'**
  String get tourStep4Desc;

  /// No description provided for @tourBack.
  ///
  /// In el, this message translates to:
  /// **'Πίσω'**
  String get tourBack;

  /// No description provided for @tourSkip.
  ///
  /// In el, this message translates to:
  /// **'Παράλειψη'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In el, this message translates to:
  /// **'Επόμενο'**
  String get tourNext;

  /// No description provided for @tourStart.
  ///
  /// In el, this message translates to:
  /// **'Ξεκινάμε!'**
  String get tourStart;

  /// No description provided for @weatherMetricsLine.
  ///
  /// In el, this message translates to:
  /// **'Υγρασία {humidity}% • Άνεμος {wind} km/h • ET₀ {et0} mm'**
  String weatherMetricsLine(int humidity, int wind, String et0);

  /// No description provided for @weatherRefresh.
  ///
  /// In el, this message translates to:
  /// **'Ανανέωση'**
  String get weatherRefresh;

  /// No description provided for @weatherFrostAlertSensitive.
  ///
  /// In el, this message translates to:
  /// **'Κίνδυνος παγετού ({temp}°C)! Έχεις {count} ευαίσθητα φυτά έξω — προστάτεψέ τα.'**
  String weatherFrostAlertSensitive(int temp, int count);

  /// No description provided for @weatherFrostAlertGeneral.
  ///
  /// In el, this message translates to:
  /// **'Χαμηλές θερμοκρασίες ({temp}°C) — έλεγξε τα ευαίσθητα φυτά μπαλκονιού.'**
  String weatherFrostAlertGeneral(int temp);

  /// No description provided for @weatherHeatwaveAlert.
  ///
  /// In el, this message translates to:
  /// **'Καύσωνας ({temp}°C) — προτίμησε πρωινό πότισμα, σκίαση & παύση λίπανσης.'**
  String weatherHeatwaveAlert(int temp);

  /// No description provided for @weatherRainAlert.
  ///
  /// In el, this message translates to:
  /// **'Αναμένεται βροχή (~{rain} mm) — έλεγξε τα εξωτερικά φυτά πριν ποτίσεις.'**
  String weatherRainAlert(String rain);

  /// No description provided for @weatherSelectLocation.
  ///
  /// In el, this message translates to:
  /// **'Επιλογή Τοποθεσίας'**
  String get weatherSelectLocation;

  /// No description provided for @weatherSearchCityHint.
  ///
  /// In el, this message translates to:
  /// **'Αναζήτηση πόλης (π.χ. Ηλιούπολη, Ρέθυμνο)...'**
  String get weatherSearchCityHint;

  /// No description provided for @samplePothosName.
  ///
  /// In el, this message translates to:
  /// **'Πόθος (Demo)'**
  String get samplePothosName;

  /// No description provided for @sampleMonsteraName.
  ///
  /// In el, this message translates to:
  /// **'Μονστέρα (Demo)'**
  String get sampleMonsteraName;

  /// No description provided for @sampleSeaDaffodilName.
  ///
  /// In el, this message translates to:
  /// **'Κρινάκι της Θάλασσας (Demo)'**
  String get sampleSeaDaffodilName;

  /// No description provided for @wateredMultipleSuccess.
  ///
  /// In el, this message translates to:
  /// **'Ποτίστηκαν {count} φυτά!'**
  String wateredMultipleSuccess(int count);

  /// No description provided for @listViewTooltip.
  ///
  /// In el, this message translates to:
  /// **'Προβολή Λίστας'**
  String get listViewTooltip;

  /// No description provided for @gridViewTooltip.
  ///
  /// In el, this message translates to:
  /// **'Προβολή Καρτών'**
  String get gridViewTooltip;

  /// No description provided for @lightModeTooltip.
  ///
  /// In el, this message translates to:
  /// **'Φωτεινό θέμα'**
  String get lightModeTooltip;

  /// No description provided for @darkModeTooltip.
  ///
  /// In el, this message translates to:
  /// **'Σκούρο θέμα'**
  String get darkModeTooltip;

  /// No description provided for @sortTooltip.
  ///
  /// In el, this message translates to:
  /// **'Ταξινόμηση'**
  String get sortTooltip;

  /// No description provided for @moreTooltip.
  ///
  /// In el, this message translates to:
  /// **'Περισσότερα'**
  String get moreTooltip;

  /// No description provided for @lightModeMenu.
  ///
  /// In el, this message translates to:
  /// **'Φωτεινό θέμα'**
  String get lightModeMenu;

  /// No description provided for @darkModeMenu.
  ///
  /// In el, this message translates to:
  /// **'Σκούρο θέμα'**
  String get darkModeMenu;

  /// No description provided for @languageMenu.
  ///
  /// In el, this message translates to:
  /// **'Γλώσσα'**
  String get languageMenu;

  /// No description provided for @thirstyCountText.
  ///
  /// In el, this message translates to:
  /// **'{count, plural, =1{1 φυτό χρειάζεται πότισμα} other{{count} φυτά χρειάζονται πότισμα}}'**
  String thirstyCountText(int count);

  /// No description provided for @waterAllBtn.
  ///
  /// In el, this message translates to:
  /// **'Πότισμα όλων ({count})'**
  String waterAllBtn(int count);

  /// No description provided for @welcomeTitle.
  ///
  /// In el, this message translates to:
  /// **'Καλώς ήρθες στο Plant Tracker!'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In el, this message translates to:
  /// **'Ο προσωπικός σου βοηθός ποτίσματος & λίπανσης.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeStep1.
  ///
  /// In el, this message translates to:
  /// **'Καταχώρησε ένα φυτό (ή διάλεξε είδος από τη βοτανική λίστα).'**
  String get welcomeStep1;

  /// No description provided for @welcomeStep2.
  ///
  /// In el, this message translates to:
  /// **'Ρύθμισε τοποθεσία, γλάστρα & υπόστρωμα για αυτόματο υπολογισμό βάσει καιρού.'**
  String get welcomeStep2;

  /// No description provided for @welcomeStep3.
  ///
  /// In el, this message translates to:
  /// **'Λάβε πρωινές υπενθυμίσεις για πότισμα και λίπανση (NPK).'**
  String get welcomeStep3;

  /// No description provided for @welcomeAddFirstBtn.
  ///
  /// In el, this message translates to:
  /// **'Πρόσθεσε το πρώτο σου φυτό'**
  String get welcomeAddFirstBtn;

  /// No description provided for @welcomeTryDemoBtn.
  ///
  /// In el, this message translates to:
  /// **'Δοκιμή με 3 έτοιμα φυτά (Demo)'**
  String get welcomeTryDemoBtn;

  /// No description provided for @fertilizerDueTooltip.
  ///
  /// In el, this message translates to:
  /// **'Ώρα για λίπανση!'**
  String get fertilizerDueTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'el',
    'en',
    'es',
    'fr',
    'it',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
