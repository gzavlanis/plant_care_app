// lib/controllers/auth_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Παρακολουθεί ζωντανά την κατάσταση σύνδεσης & αλλαγές προφίλ (displayName / photoURL)
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.userChanges();
});

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// Εξασφαλίζει ότι υπάρχει πάντα ενεργός χρήστης (Guest-first)
  Future<User> ensureSignedIn() async {
    if (_auth.currentUser != null) {
      return _auth.currentUser!;
    }
    final credential = await _auth.signInAnonymously();
    return credential.user!;
  }

  /// Δημιουργία λογαριασμού: Συνδέει τον υπάρχοντα Guest λογαριασμό με Email/Password
  Future<void> upgradeGuestToEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final user = _auth.currentUser;
    final credential = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );

    UserCredential result;
    if (user != null && user.isAnonymous) {
      result = await user.linkWithCredential(credential);
    } else {
      result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    }

    if (displayName != null && displayName.trim().isNotEmpty) {
      await result.user?.updateDisplayName(displayName.trim());
      await result.user?.reload();
    }
  }

  /// Σύνδεση σε υπάρχοντα λογαριασμό
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Ενημέρωση στοιχείων προφίλ (Όνομα & Φωτογραφία)
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
    bool removePhoto = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    if (displayName != null) {
      await user.updateDisplayName(displayName.trim());
    }

    if (removePhoto) {
      await user.updatePhotoURL(null);
    } else if (photoUrl != null) {
      await user.updatePhotoURL(photoUrl);
    }

    await user.reload();
  }

  /// Αλλαγή κωδικού πρόσβασης (με re-authentication για ασφάλεια)
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return;

    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  /// Επαναφορά κωδικού πρόσβασης μέσω email
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Αποσύνδεση και άμεση μετάβαση σε νέο Guest session
  Future<void> signOut() async {
    await _auth.signOut();
    await _auth.signInAnonymously();
  }

  /// Οριστική διαγραφή λογαριασμού, διαγραφή cloud φυτών και επιστροφή σε Guest session
  Future<void> deleteAccount({required String currentPassword}) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) return;

    // 1. Re-authentication (υποχρεωτικό από το Firebase για delete())
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);

    // 2. Διαγραφή των cloud φυτών του χρήστη από το Firestore
    final uid = user.uid;
    final plantsSnap = await _firestore
        .collection('users')
        .doc(uid)
        .collection('plants')
        .get();

    final batch = _firestore.batch();
    for (final doc in plantsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_firestore.collection('users').doc(uid));
    await batch.commit();

    // 3. Διαγραφή του χρήστη από το Firebase Auth & νέο Guest session
    await user.delete();
    await _auth.signInAnonymously();
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());