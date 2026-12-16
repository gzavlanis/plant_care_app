// lib/controllers/auth_controller.dart
import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Παρακολουθεί ζωντανά την κατάσταση σύνδεσης & αλλαγές προφίλ (displayName / photoURL)
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.userChanges();
});

/// Real-time stream των στοιχείων προφίλ από το Firestore (users/{uid})
final userProfileProvider = StreamProvider((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null || user.isAnonymous) {
    return Stream.value(null);
  }
  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) => doc.data());
});

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static bool _googleInitialized = false;

  static const String _androidPlayClientId =
      '1025159052397-vku1225lmiia35n61s2nol7ic4ao099e.apps.googleusercontent.com';
  static const String _webServerClientId =
      '1025159052397-n6avk3ipmtnfo0ijoo4mkmi5vf3t65pu.apps.googleusercontent.com';

  User? get currentUser => _auth.currentUser;

  /// Ελέγχει αν η τρέχουσα πλατφόρμα υποστηρίζει Google Sign-In
  static bool get isGoogleSignInSupported {
    if (kIsWeb) return true;
    return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: !kIsWeb && Platform.isAndroid ? _androidPlayClientId : null,
      serverClientId: _webServerClientId,
    );
    _googleInitialized = true;
  }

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
    final trimmedEmail = email.trim();
    final credential = EmailAuthProvider.credential(
      email: trimmedEmail,
      password: password,
    );

    UserCredential result;
    if (user != null && user.isAnonymous) {
      result = await user.linkWithCredential(credential);
    } else {
      result = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
    }

    final createdUser = result.user;
    if (createdUser != null) {
      final trimmedName = displayName?.trim() ?? '';
      if (trimmedName.isNotEmpty) {
        await createdUser.updateDisplayName(trimmedName);
        await createdUser.reload();
      }

      await _firestore.collection('users').doc(createdUser.uid).set({
        'email': trimmedEmail,
        if (trimmedName.isNotEmpty) 'displayName': trimmedName,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// Σύνδεση σε υπάρχοντα λογαριασμό με Email/Password
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Σύνδεση ή εγγραφή μέσω Google (Web Popup + Mobile Native GoogleSignIn):
  /// - Εντοπίζει αυτόματα υπάρχοντα λογαριασμό με το ίδιο email (διατηρώντας τα cloud δεδομένα)
  /// - Αν είναι νέος χρήστης, αναβαθμίζει τον τρέχοντα Guest λογαριασμό
  /// - Επιστρέφει false αν ο χρήστης ακύρωσε το παράθυρο επιλογής λογαριασμού
  Future<bool> signInWithGoogle() async {
    if (!isGoogleSignInSupported) return false;

    final previousUser = _auth.currentUser;
    final previousGuestUid = (previousUser != null && previousUser.isAnonymous)
        ? previousUser.uid
        : null;

    // Αποθηκεύουμε τυχόν guest φυτά πριν αλλάξει το uid (σε περίπτωση σύνδεσης σε υπάρχοντα λογαριασμό)
    final List<QueryDocumentSnapshot> guestPlants = [];
    if (previousGuestUid != null) {
      try {
        final snap = await _firestore
            .collection('users')
            .doc(previousGuestUid)
            .collection('plants')
            .get();
        guestPlants.addAll(snap.docs);
      } catch (_) {}
    }

    UserCredential result;
    String? fallbackGoogleName;

    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});

      try {
        if (previousUser != null && previousUser.isAnonymous) {
          try {
            result = await previousUser.linkWithPopup(provider);
          } on FirebaseAuthException catch (e) {
            if (e.code == 'credential-already-in-use' ||
                e.code == 'email-already-in-use') {
              result = await _auth.signInWithPopup(provider);
            } else {
              rethrow;
            }
          }
        } else {
          result = await _auth.signInWithPopup(provider);
        }
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return false;
        }
        rethrow;
      }
    } else {
      await _ensureGoogleInitialized();

      final GoogleSignInAccount googleUser;
      try {
        googleUser = await GoogleSignIn.instance
            .authenticate(scopeHint: const ['email', 'profile'])
            .timeout(const Duration(seconds: 25));
      } on GoogleSignInException catch (e) {
        if (e.code == GoogleSignInExceptionCode.canceled) {
          return false; // Ο χρήστης έκλεισε το παράθυρο επιλογής λογαριασμού
        }
        rethrow;
      }

      fallbackGoogleName = googleUser.displayName;
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError(
          'Google Sign-In returned a null idToken (check SHA-1 / serverClientId).',
        );
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      if (previousUser != null && previousUser.isAnonymous) {
        try {
          // Αν είναι νέος χρήστης, αναβαθμίζουμε τον Guest λογαριασμό στο ίδιο uid
          result = await previousUser.linkWithCredential(credential);
        } on FirebaseAuthException catch (e) {
          if (e.code == 'credential-already-in-use' ||
              e.code == 'email-already-in-use') {
            // Υπάρχει ήδη λογαριασμός με αυτό το Google / Gmail -> συνδεόμαστε σε αυτόν
            result = await _auth.signInWithCredential(credential);
          } else {
            rethrow;
          }
        }
      } else {
        result = await _auth.signInWithCredential(credential);
      }
    }

    final signedInUser = result.user;
    if (signedInUser != null) {
      // Αν μεταβήκαμε σε υπάρχον uid (διαφορετικό από το guest uid), συγχωνεύουμε τυχόν τοπικά guest φυτά
      if (previousGuestUid != null &&
          signedInUser.uid != previousGuestUid &&
          guestPlants.isNotEmpty) {
        final batch = _firestore.batch();
        for (final doc in guestPlants) {
          final targetRef = _firestore
              .collection('users')
              .doc(signedInUser.uid)
              .collection('plants')
              .doc(doc.id);
          batch.set(
            targetRef,
            doc.data() as Map<String, dynamic>,
            SetOptions(merge: true),
          );
          batch.delete(doc.reference);
        }
        await batch.commit();
      }

      // Ενημερώνουμε το προφίλ μόνο με όσα πεδία λείπουν (ώστε να μην πατήσουμε custom avatar/όνομα)
      final profileRef = _firestore.collection('users').doc(signedInUser.uid);
      final existingSnap = await profileRef.get();
      final existingData = existingSnap.data();

      final updates = <String, dynamic>{
        if (signedInUser.email != null) 'email': signedInUser.email,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final existingName = (existingData?['displayName'] as String?)?.trim();
      final googleName = (signedInUser.displayName ?? fallbackGoogleName ?? '')
          .trim();
      if ((existingName == null || existingName.isEmpty) &&
          googleName.isNotEmpty) {
        updates['displayName'] = googleName;
        if ((signedInUser.displayName ?? '').trim().isEmpty) {
          await signedInUser.updateDisplayName(googleName);
        }
      }

      await profileRef.set(updates, SetOptions(merge: true));
      await signedInUser.reload();
    }

    return true;
  }

  /// Ενημέρωση στοιχείων προφίλ (Firebase Auth + Firestore users/{uid})
  Future<void> updateProfile({
    String? displayName,
    String? photoDataUri,
    bool removePhoto = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final updates = <String, dynamic>{
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (displayName != null) {
      final trimmed = displayName.trim();
      await user.updateDisplayName(trimmed);
      updates['displayName'] = trimmed;
    }

    if (removePhoto) {
      await user.updatePhotoURL(null);
      updates['photoData'] = FieldValue.delete();
    } else if (photoDataUri != null) {
      // Αποθηκεύουμε το Base64 στο Firestore (όχι στο Auth photoURL που έχει όριο 2KB)
      updates['photoData'] = photoDataUri;
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(updates, SetOptions(merge: true));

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
    if (!kIsWeb && isGoogleSignInSupported) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _auth.signOut();
    await _auth.signInAnonymously();
  }

  /// Ελέγχει αν ο τρέχων χρήστης έχει συνδεδεμένο πάροχο Email/Password
  bool get hasPasswordProvider {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.providerData.any((info) => info.providerId == 'password');
  }

  /// Ελέγχει αν ο τρέχων χρήστης έχει συνδεδεμένο πάροχο Google
  bool get hasGoogleProvider {
    final user = _auth.currentUser;
    if (user == null) return false;
    return user.providerData.any((info) => info.providerId == 'google.com');
  }

  /// Οριστική διαγραφή λογαριασμού, διαγραφή cloud φυτών και επιστροφή σε Guest session
  Future<void> deleteAccount({String? currentPassword}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    // 1. Re-authentication (υποχρεωτικό από το Firebase για delete())
    if (hasPasswordProvider && user.email != null) {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword ?? '',
      );
      await user.reauthenticateWithCredential(cred);
    } else if (hasGoogleProvider && isGoogleSignInSupported) {
      if (kIsWeb) {
        await user.reauthenticateWithPopup(GoogleAuthProvider());
      } else {
        await _ensureGoogleInitialized();
        final googleUser = await GoogleSignIn.instance
            .authenticate(scopeHint: const ['email', 'profile'])
            .timeout(const Duration(seconds: 25));
        final idToken = googleUser.authentication.idToken;
        final cred = GoogleAuthProvider.credential(idToken: idToken);
        await user.reauthenticateWithCredential(cred);
      }
    }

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
    if (!kIsWeb && isGoogleSignInSupported) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _auth.signInAnonymously();
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
