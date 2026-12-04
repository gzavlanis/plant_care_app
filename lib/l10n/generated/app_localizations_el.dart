// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'Plant Tracker';

  @override
  String get myPlants => 'Φυτά';

  @override
  String get searchHint => 'Αναζήτηση με όνομα ή είδος...';

  @override
  String get filterAll => 'Όλα';

  @override
  String get filterThirsty => 'Διψασμένα 💧';

  @override
  String get filterOk => 'Εντάξει 🌿';

  @override
  String get noPlantsFound => 'Δεν βρέθηκαν φυτά.';

  @override
  String get newPlant => 'Νέο Φυτό';

  @override
  String get editPlant => 'Επεξεργασία Φυτού';

  @override
  String get addPlant => 'Προσθήκη Φυτού';

  @override
  String get savePlant => 'Αποθήκευση Φυτού';

  @override
  String get updatePlant => 'Ενημέρωση Φυτού';

  @override
  String get deletePlant => 'Διαγραφή Φυτού';

  @override
  String confirmDelete(String name) {
    return 'Θέλεις σίγουρα να διαγράψεις το φυτό \"$name\";';
  }

  @override
  String get cancel => 'Άκυρο';

  @override
  String get delete => 'Διαγραφή';

  @override
  String get water => 'Πότισμα';

  @override
  String get undo => 'ΑΝΑΙΡΕΣΗ';

  @override
  String plantWatered(String name) {
    return 'Το φυτό \"$name\" ποτίστηκε! 💧';
  }

  @override
  String get needsWater => 'Χρειάζεται πότισμα!';

  @override
  String nextWateringIn(int days) {
    return 'Επόμενο σε $days μέρες';
  }

  @override
  String get navPlants => 'Φυτά';

  @override
  String get navStats => 'Στατιστικά';

  @override
  String get sortNeedsWater => 'Πιο διψασμένα πρώτα';

  @override
  String get sortName => 'Αλφαβητικά (Α-Ω)';

  @override
  String get sortRecent => 'Πρόσφατα ποτισμένα';

  @override
  String get statsTitle => 'Στατιστικά Φροντίδας';

  @override
  String get statsTotal => 'Σύνολο';

  @override
  String get statsThirsty => 'Διψασμένα';

  @override
  String get statsAvgInterval => 'Μ.Ο. Συχνότητας';

  @override
  String get hydrationState => 'Κατάσταση Ενυδάτωσης';

  @override
  String get plantsByLocation => 'Φυτά ανά Χώρο';

  @override
  String get locBalconySouth => 'Νότιο Μπαλκόνι';

  @override
  String get locBalconyNorth => 'Βόρειο Μπαλκόνι';

  @override
  String get locLivingRoom => 'Σαλόνι';

  @override
  String get locOffice => 'Γραφείο';

  @override
  String get locBedroom => 'Υπνοδωμάτιο';

  @override
  String get locGarden => 'Κήπος';

  @override
  String get plantHelichrysum => 'Ελίχρυσος';

  @override
  String get plantBlackPine => 'Μαύρη Πεύκη';

  @override
  String get navCalendar => 'Ημερολόγιο';

  @override
  String get calendarTitle => 'Ημερολόγιο Ποτίσματος';

  @override
  String get calendarWatered => 'Ποτίστηκε';

  @override
  String get calendarDue => 'Θέλει πότισμα';

  @override
  String get calendarUpcoming => 'Προγραμματισμένο';

  @override
  String get calendarNoEvents => 'Κανένα πότισμα για αυτή την ημέρα.';

  @override
  String get calendarToday => 'Σήμερα';

  @override
  String get accountTitle => 'Διαχείριση Λογαριασμού';

  @override
  String get accountPhotoUpdated => 'Η φωτογραφία προφίλ ενημερώθηκε!';

  @override
  String accountPhotoError(String error) {
    return 'Σφάλμα ενημέρωσης φωτογραφίας: $error';
  }

  @override
  String get accountChooseGallery => 'Επιλογή από τη Συλλογή';

  @override
  String get accountTakePhoto => 'Λήψη Φωτογραφίας';

  @override
  String get accountRemovePhoto => 'Αφαίρεση Φωτογραφίας';

  @override
  String get accountDetailsSaved => 'Τα στοιχεία αποθηκεύτηκαν!';

  @override
  String accountSaveError(String error) {
    return 'Σφάλμα αποθήκευσης: $error';
  }

  @override
  String get accountChangePasswordTitle => 'Αλλαγή Κωδικού Πρόσβασης';

  @override
  String get accountCurrentPassword => 'Τρέχων κωδικός';

  @override
  String get accountRequiredField => 'Υποχρεωτικό πεδίο';

  @override
  String get accountNewPasswordHint => 'Νέος κωδικός (τουλ. 6 χαρακτήρες)';

  @override
  String get accountMinChars => 'Τουλάχιστον 6 χαρακτήρες';

  @override
  String get accountSave => 'Αποθήκευση';

  @override
  String get accountPasswordChanged => 'Ο κωδικός πρόσβασης άλλαξε επιτυχώς!';

  @override
  String get accountWrongCurrentPassword => 'Λάθος τρέχων κωδικός.';

  @override
  String get accountPasswordChangeError => 'Σφάλμα αλλαγής κωδικού.';

  @override
  String get accountDeleteTitle => 'Οριστική Διαγραφή Λογαριασμού';

  @override
  String get accountDeleteWarning =>
      'Η ενέργεια αυτή είναι μη αναστρέψιμη. Θα διαγραφούν μόνιμα ο λογαριασμός σας και όλα τα αποθηκευμένα φυτά από το cloud.';

  @override
  String get accountConfirmPassword => 'Επιβεβαιώστε τον κωδικό σας';

  @override
  String get accountEnterPassword => 'Εισάγετε τον κωδικό σας';

  @override
  String get accountDeletedSuccess => 'Ο λογαριασμός σας διαγράφηκε οριστικά.';

  @override
  String get accountWrongPassword => 'Λάθος κωδικός πρόσβασης.';

  @override
  String get accountDeleteFailed => 'Αποτυχία διαγραφής λογαριασμού.';

  @override
  String get accountDeleteConfirmBtn => 'Οριστική Διαγραφή';

  @override
  String get accountDefaultUser => 'Χρήστης Plant Tracker';

  @override
  String get accountPersonalInfo => 'Προσωπικά Στοιχεία';

  @override
  String get accountDisplayName => 'Όνομα Εμφάνισης';

  @override
  String get accountEmailLabel => 'Email Λογαριασμού';

  @override
  String get accountSaveChanges => 'Αποθήκευση Αλλαγών';

  @override
  String get accountLogout => 'Αποσύνδεση';

  @override
  String get accountLogoutSubtitle =>
      'Επιστροφή σε τοπική λειτουργία επισκέπτη';

  @override
  String get accountDeleteBtn => 'Διαγραφή Λογαριασμού';

  @override
  String get authTitle => 'Λογαριασμός & Συγχρονισμός';

  @override
  String get authConnectedAccount => 'Συνδεδεμένος Λογαριασμός';

  @override
  String get authCreateAccountTitle => 'Δημιουργία Λογαριασμού';

  @override
  String get authSignInTitle => 'Σύνδεση στον Λογαριασμό σας';

  @override
  String get authCreateAccountSubtitle =>
      'Αποθηκεύστε τα φυτά και το ιστορικό ποτίσματος στο cloud ώστε να έχετε πρόσβαση από κάθε συσκευή.';

  @override
  String get authSignInSubtitle =>
      'Συνδεθείτε για να ανακτήσετε τα αποθηκευμένα φυτά σας.';

  @override
  String get authDisplayNameOptional => 'Όνομα Εμφάνισης (προαιρετικό)';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authInvalidEmail => 'Εισάγετε έγκυρο email.';

  @override
  String get authPasswordLabel => 'Κωδικός πρόσβασης';

  @override
  String get authPasswordMinChars => 'Τουλάχιστον 6 χαρακτήρες.';

  @override
  String get authForgotPassword => 'Ξεχάσατε τον κωδικό σας;';

  @override
  String authResetEmailSent(String email) {
    return 'Στάλθηκε email επαναφοράς κωδικού στο $email.';
  }

  @override
  String get authEnterEmailFirst => 'Συμπληρώστε πρώτα το email σας.';

  @override
  String get authRegisterAndSyncBtn => 'Εγγραφή & Συγχρονισμός';

  @override
  String get authSignInBtn => 'Σύνδεση';

  @override
  String get authHaveAccountSignIn => 'Έχετε ήδη λογαριασμό; Σύνδεση';

  @override
  String get authNewUserCreateAccount => 'Νέος χρήστης; Δημιουργία λογαριασμού';

  @override
  String get authRegisterSuccess =>
      'Ο λογαριασμός δημιουργήθηκε και τα φυτά σας συγχρονίστηκαν!';

  @override
  String get authSignInSuccess => 'Επιτυχής σύνδεση!';

  @override
  String get authErrorEmailInUse =>
      'Αυτό το email χρησιμοποιείται ήδη. Δοκιμάστε Σύνδεση.';

  @override
  String get authErrorInvalidEmail => 'Μη έγκυρη διεύθυνση email.';

  @override
  String get authErrorWeakPassword =>
      'Ο κωδικός πρέπει να έχει τουλάχιστον 6 χαρακτήρες.';

  @override
  String get authErrorInvalidCredential => 'Λάθος email ή κωδικός πρόσβασης.';

  @override
  String get authErrorGeneric => 'Προέκυψε σφάλμα αυθεντικοποίησης.';
}
