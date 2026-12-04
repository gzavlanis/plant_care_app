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
}
