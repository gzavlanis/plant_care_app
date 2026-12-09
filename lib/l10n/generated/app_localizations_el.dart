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

  @override
  String get languageTitle => 'Γλώσσα';

  @override
  String get notificationFertilizerTag => '(+ Fertilizer / NPK)';

  @override
  String get aboutTitle => 'Σχετικά με την εφαρμογή';

  @override
  String get aboutSubtitle =>
      'Έξυπνη διαχείριση ποτίσματος, λίπανσης και μικροκλίματος για φυτά εσωτερικού χώρου, μπαλκονιού και κήπου.';

  @override
  String get aboutKeyFeatures => 'Βασικές Δυνατότητες';

  @override
  String get aboutFeatureSmartTitle => 'Smart Watering Engine';

  @override
  String get aboutFeatureSmartDesc =>
      'Υπολογίζει τις ημέρες ποτίσματος βάσει εξατμισοδιαπνοής (ET₀), διάρκειας ημέρας, υλικού/όγκου γλάστρας, υποστρώματος και εποχικού ληθάργου.';

  @override
  String get aboutFeatureWeatherTitle => 'Live Καιρός & Πίστωση Βροχής';

  @override
  String get aboutFeatureWeatherDesc =>
      'Προσαρμόζει αυτόματα το πρόγραμμα για ακάλυπτα εξωτερικά φυτά όταν προβλέπεται βροχή και προειδοποιεί για παγετό ή καύσωνα.';

  @override
  String get aboutFeatureFertilizerTitle => 'Έξυπνος Οδηγός Λίπανσης (NPK)';

  @override
  String get aboutFeatureFertilizerDesc =>
      'Ειδοποιεί πότε απαιτείται λίπανση ανά κατηγορία φυτού και παγώνει τη λίπανση σε λήθαργο ή ακραία ζέστη.';

  @override
  String get aboutFeatureCalibrationTitle => 'Αυτο-βαθμονόμηση & Βοτανική Βάση';

  @override
  String get aboutFeatureCalibrationDesc =>
      'Βελτιώνει σταδιακά τη βασική συχνότητα από το ιστορικό ποτισμάτων σου και προσυμπληρώνει παραμέτρους ανά επιστημονικό είδος.';

  @override
  String get aboutFeatureSyncTitle =>
      'Υβριδικός Συγχρονισμός (Offline + Cloud)';

  @override
  String get aboutFeatureSyncDesc =>
      'Άμεση τοπική αποθήκευση χωρίς καθυστέρηση και προαιρετικός συγχρονισμός σε πολλές συσκευές μέσω λογαριασμού.';

  @override
  String get aboutHowSmartWorks => 'Πώς λειτουργεί το Smart Engine';

  @override
  String get aboutOpenSourceLicenses => 'Άδειες Ανοιχτού Κώδικα';

  @override
  String detailFertilizerRecorded(String name) {
    return 'Καταγράφηκε η λίπανση για: $name';
  }

  @override
  String get detailSmartCareTitle => 'Έξυπνη Φροντίδα';

  @override
  String get detailHowItWorks => 'Πώς λειτουργεί;';

  @override
  String detailSmartSuggestion(int suggested, int base) {
    return 'Με βάση την εποχή και τη θέση του, προτείνεται πότισμα κάθε $suggested ημέρες (αντί για $base).';
  }

  @override
  String get detailEnableSmartMode => 'Ενεργοποίηση';

  @override
  String get detailFertilizerAdvisorTitle => 'Σύσταση Λίπανσης';

  @override
  String get detailMarkFertilized => 'Καταγραφή Λίπανσης';

  @override
  String get detailStatusNeedsWater => 'Χρειάζεται άμεσα πότισμα';

  @override
  String get detailStatusGood => 'Εντάξει με το νερό';

  @override
  String get detailStatusOverdue => 'Έχει περάσει η προθεσμία ποτίσματος.';

  @override
  String detailStatusNextIn(int days) {
    return 'Επόμενο πότισμα σε $days ημέρες.';
  }

  @override
  String get detailCareInfoTitle => 'Πληροφορίες Φροντίδας';

  @override
  String get detailFrequency => 'Συχνότητα';

  @override
  String detailFrequencySmart(int effective, int base) {
    return '✨ Κάθε $effective ημέρες (βάση: $base)';
  }

  @override
  String detailFrequencyManual(int days) {
    return 'Κάθε $days ημέρες';
  }

  @override
  String get detailLastWatered => 'Τελευταίο Πότισμα';

  @override
  String get detailLocation => 'Τοποθεσία';

  @override
  String get detailHistoryTitle => 'Ιστορικό Ποτισμάτων';

  @override
  String get detailNoHistory => 'Δεν υπάρχουν παλαιότερες καταγραφές.';

  @override
  String detailRecordNumber(int number) {
    return 'Καταγραφή #$number';
  }

  @override
  String get detailMarkWateredToday => 'Σημείωση ως Ποτισμένο Σήμερα';

  @override
  String get statsDaysShort => 'ημ';

  @override
  String get notifChannelImmediateName => 'Υπενθυμίσεις Ποτίσματος';

  @override
  String get notifChannelImmediateDesc =>
      'Ειδοποιήσεις όταν κάποιο φυτό χρειάζεται πότισμα';

  @override
  String get notifChannelScheduledName => 'Προγραμματισμένα Ποτίσματα';

  @override
  String get notifChannelScheduledDesc =>
      'Αυτόματες υπενθυμίσεις βάσει συχνότητας ποτίσματος';

  @override
  String get notifTitleWatering => 'Ώρα για Πότισμα! 💧';

  @override
  String notifBodyScheduled(String name) {
    return 'Το φυτό \"$name\" χρειάζεται νερό σήμερα.';
  }

  @override
  String get smartInfoTitle => 'Έξυπνο Μοντέλο Φροντίδας';

  @override
  String get smartInfoSeasonTitle => 'Προσαρμόζεται στην εποχή & το φως';

  @override
  String get smartInfoSeasonBody =>
      'Υπολογίζει τη διάρκεια της ημέρας και την εξάτμιση κάθε μήνα, αραιώνοντας αυτόματα τα ποτίσματα τον χειμώνα και αυξάνοντάς τα το καλοκαίρι.';

  @override
  String get smartInfoPotTitle => 'Λαμβάνει υπόψη γλάστρα & υπόστρωμα';

  @override
  String get smartInfoPotBody =>
      'Ξέρει ότι μια πήλινη γλάστρα στον ήλιο ή ο φλοιός ορχιδέας στεγνώνουν πολύ πιο γρήγορα από μια πλαστική γλάστρα με τύρφη.';

  @override
  String get smartInfoFertTitle => 'Έξυπνες προτάσεις λίπανσης';

  @override
  String get smartInfoFertBody =>
      'Μετράει τα ποτίσματα, προτείνει κατάλληλο τύπο NPK και αραίωση, και μπλοκάρει τη λίπανση σε καύσωνα (>33°C) ή λήθαργο.';

  @override
  String get smartInfoFooter =>
      'Η δική σου βασική συχνότητα παραμένει πάντα το σημείο αναφοράς και μπορείς να επιστρέψεις σε χειροκίνητο πρόγραμμα ανά πάσα στιγμή.';

  @override
  String get smartInfoGotIt => 'Κατάλαβα';

  @override
  String get formCommonNameLabel => 'Κοινό Όνομα (π.χ. Πόθος)';

  @override
  String get formCommonNameRequired => 'Παρακαλώ συμπληρώστε όνομα.';

  @override
  String get formSpeciesLabel => 'Είδος / Βοτανικό όνομα';

  @override
  String get formBaseIntervalLabel => 'Βασική συχνότητα αναφοράς (ημέρες)';

  @override
  String get formManualIntervalLabel => 'Συχνότητα ποτίσματος (ημέρες)';

  @override
  String get formIntervalRequired => 'Συμπληρώστε ημέρες.';

  @override
  String get formIntervalInvalid => 'Δώστε έγκυρο αριθμό (> 0).';

  @override
  String get formLocationTitle => 'Τοποθεσία Φυτού';

  @override
  String get formSmartEngineTitle => 'Έξυπνη Φροντίδα (Smart Engine)';

  @override
  String get formSmartEngineSubtitle =>
      'Προσαρμόζει δυναμικά τις ημέρες ποτίσματος ανά εποχή, γλάστρα & υπόστρωμα και υπολογίζει πότε χρειάζεται λίπανση.';

  @override
  String formSmartPreviewDays(int days) {
    return 'Υπολογισμένο διάστημα τώρα: $days ημέρες';
  }

  @override
  String get formPlantCategoryLabel => 'Κατηγορία Φυτού';

  @override
  String get plantTypeStandard => 'Καλλωπιστικό / Μεσογειακό';

  @override
  String get plantTypeTropical => 'Τροπικό / Φυλλώδες';

  @override
  String get plantTypeSucculent => 'Παχύφυτο / Κάκτος';

  @override
  String get plantTypeBulb => 'Βολβώδες / Ανθοφόρο';

  @override
  String get plantTypeWoody => 'Ξυλώδες / Κωνοφόρο / Bonsai';

  @override
  String get envPot => 'Σε Γλάστρα';

  @override
  String get envGround => 'Σε Έδαφος';

  @override
  String get formPotMaterialLabel => 'Υλικό Γλάστρας';

  @override
  String get potPlastic => 'Πλαστική';

  @override
  String get potTerracotta => 'Πήλινη (Terracotta)';

  @override
  String get potGlazedCeramic => 'Εφυαλωμένη Κεραμική';

  @override
  String get potFabric => 'Υφασμάτινη (Fabric)';

  @override
  String get formSoilLabel => 'Υπόστρωμα / Χώμα';

  @override
  String get soilBalanced => 'Γενικής χρήσης (Ισορροπημένο)';

  @override
  String get soilInorganic => 'Ανόργανο / Ελαφρόπετρα-Περλίτης';

  @override
  String get soilBarkOrchid => 'Φλοιός πεύκου (Ορχιδέες)';

  @override
  String get soilPeatHeavy => 'Πλούσιο σε τύρφη';

  @override
  String get soilSandyCoastal => 'Αμμώδες / Παράκτιο';

  @override
  String get soilClayHeavy => 'Αργιλώδες / Βαρύ';

  @override
  String get soilRockyChalky => 'Πετρώδες / Ασβεστολιθικό';

  @override
  String formPotVolume(String volume) {
    return 'Όγκος γλάστρας: $volume L';
  }

  @override
  String formRootDepth(int cm) {
    return 'Βάθος ρίζας: $cm cm';
  }

  @override
  String get formMulchLabel => 'Εδαφοκάλυψη (Mulch / Φλοιός)';

  @override
  String get formShelteredLabel => 'Υπό στέγαστρο (προστατευμένο από βροχή)';

  @override
  String get formDormantLabel => 'Το φυτό βρίσκεται σε λήθαργο';

  @override
  String get tourTitle => 'Γρήγορος Οδηγός';

  @override
  String get tourStep1Title => '1. Πρόσθεσε τα φυτά σου';

  @override
  String get tourStep1Desc =>
      'Πάτησε «Νέο Φυτό» κάτω δεξιά. Γράψε το όνομα ή το είδος και η εφαρμογή θα σου προτείνει αυτόματα υπόστρωμα και συχνότητα ποτίσματος.';

  @override
  String get tourStep2Title => '2. Γρήγορο Πότισμα & Χειρονομίες';

  @override
  String get tourStep2Desc =>
      'Πάτησε το εικονίδιο της σταγόνας σε κάθε κάρτα (ή σύρε δεξιά στη λίστα) για να καταγράψεις πότισμα. Σύρε αριστερά για διαγραφή.';

  @override
  String get tourStep3Title => '3. Smart Engine & Λίπανση (NPK)';

  @override
  String get tourStep3Desc =>
      'Ο έξυπνος αλγόριθμος υπολογίζει τον καιρό (ET₀, βροχή, παγετό), το υλικό της γλάστρας και εμφανίζει badge «NPK» όταν έρθει η ώρα για λίπασμα.';

  @override
  String get tourStep4Title => '4. Λειτουργία Offline & Προαιρετικό Cloud';

  @override
  String get tourStep4Desc =>
      'Δεν χρειάζεσαι λογαριασμό για να ξεκινήσεις! Όποτε θελήσεις, πάτησε το εικονίδιο προφίλ πάνω δεξιά για συγχρονισμό σε άλλες συσκευές.';

  @override
  String get tourBack => 'Πίσω';

  @override
  String get tourSkip => 'Παράλειψη';

  @override
  String get tourNext => 'Επόμενο';

  @override
  String get tourStart => 'Ξεκινάμε!';

  @override
  String weatherMetricsLine(int humidity, int wind, String et0) {
    return 'Υγρασία $humidity% • Άνεμος $wind km/h • ET₀ $et0 mm';
  }

  @override
  String get weatherRefresh => 'Ανανέωση';

  @override
  String weatherFrostAlertSensitive(int temp, int count) {
    return 'Κίνδυνος παγετού ($temp°C)! Έχεις $count ευαίσθητα φυτά έξω — προστάτεψέ τα.';
  }

  @override
  String weatherFrostAlertGeneral(int temp) {
    return 'Χαμηλές θερμοκρασίες ($temp°C) — έλεγξε τα ευαίσθητα φυτά μπαλκονιού.';
  }

  @override
  String weatherHeatwaveAlert(int temp) {
    return 'Καύσωνας ($temp°C) — προτίμησε πρωινό πότισμα, σκίαση & παύση λίπανσης.';
  }

  @override
  String weatherRainAlert(String rain) {
    return 'Αναμένεται βροχή (~$rain mm) — έλεγξε τα εξωτερικά φυτά πριν ποτίσεις.';
  }

  @override
  String get weatherSelectLocation => 'Επιλογή Τοποθεσίας';

  @override
  String get weatherSearchCityHint =>
      'Αναζήτηση πόλης (π.χ. Ηλιούπολη, Ρέθυμνο)...';

  @override
  String get samplePothosName => 'Πόθος (Demo)';

  @override
  String get sampleMonsteraName => 'Μονστέρα (Demo)';

  @override
  String get sampleSeaDaffodilName => 'Κρινάκι της Θάλασσας (Demo)';

  @override
  String wateredMultipleSuccess(int count) {
    return 'Ποτίστηκαν $count φυτά!';
  }

  @override
  String get listViewTooltip => 'Προβολή Λίστας';

  @override
  String get gridViewTooltip => 'Προβολή Καρτών';

  @override
  String get lightModeTooltip => 'Φωτεινό θέμα';

  @override
  String get darkModeTooltip => 'Σκούρο θέμα';

  @override
  String get sortTooltip => 'Ταξινόμηση';

  @override
  String get moreTooltip => 'Περισσότερα';

  @override
  String get lightModeMenu => 'Φωτεινό θέμα';

  @override
  String get darkModeMenu => 'Σκούρο θέμα';

  @override
  String get languageMenu => 'Γλώσσα';

  @override
  String thirstyCountText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count φυτά χρειάζονται πότισμα',
      one: '1 φυτό χρειάζεται πότισμα',
    );
    return '$_temp0';
  }

  @override
  String waterAllBtn(int count) {
    return 'Πότισμα όλων ($count)';
  }

  @override
  String get welcomeTitle => 'Καλώς ήρθες στο Plant Tracker!';

  @override
  String get welcomeSubtitle =>
      'Ο προσωπικός σου βοηθός ποτίσματος & λίπανσης.';

  @override
  String get welcomeStep1 =>
      'Καταχώρησε ένα φυτό (ή διάλεξε είδος από τη βοτανική λίστα).';

  @override
  String get welcomeStep2 =>
      'Ρύθμισε τοποθεσία, γλάστρα & υπόστρωμα για αυτόματο υπολογισμό βάσει καιρού.';

  @override
  String get welcomeStep3 =>
      'Λάβε πρωινές υπενθυμίσεις για πότισμα και λίπανση (NPK).';

  @override
  String get welcomeAddFirstBtn => 'Πρόσθεσε το πρώτο σου φυτό';

  @override
  String get welcomeTryDemoBtn => 'Δοκιμή με 3 έτοιμα φυτά (Demo)';

  @override
  String get fertilizerDueTooltip => 'Ώρα για λίπανση!';
}
