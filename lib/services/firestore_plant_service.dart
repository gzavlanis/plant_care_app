// lib/services/firestore_plant_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/plant.dart';
import 'weather_service.dart';

class UserPreferences {
  final String? languageCode;
  final SavedLocation? weatherLocation;

  const UserPreferences({this.languageCode, this.weatherLocation});
}

class FirestorePlantService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference _userDoc(String uid) {
    return _db.collection('users').doc(uid);
  }

  CollectionReference _plantsCollection(String uid) {
    return _userDoc(uid).collection('plants');
  }

  /// Ζωντανή ροή των φυτών του χρήστη από το Firestore
  Stream<List<Plant>> watchUserPlants(String uid) {
    return _plantsCollection(uid).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Plant.fromMap(data, documentId: doc.id);
      }).toList();
    });
  }

  /// Αποθήκευση ή ενημέρωση ενός φυτού στο Firestore
  Future<void> upsertPlant(String uid, Plant plant) async {
    await _plantsCollection(uid).doc(plant.id).set(plant.toMap());
  }

  /// Μαζική μεταφορά τοπικών φυτών στο Firestore (όταν συνδέεται πρώτος λογαριασμός)
  Future<void> batchUploadPlants(String uid, List<Plant> plants) async {
    if (plants.isEmpty) return;
    final batch = _db.batch();
    final col = _plantsCollection(uid);
    for (final plant in plants) {
      batch.set(col.doc(plant.id), plant.toMap());
    }
    await batch.commit();
  }

  /// Διαγραφή φυτού από το Firestore
  Future<void> deletePlant(String uid, String plantId) async {
    await _plantsCollection(uid).doc(plantId).delete();
  }

  /// Μαζική ενημέρωση πολλών φυτών σε μία συναλλαγή (WriteBatch)
  Future<void> updatePlantsBatch(String uid, List<Plant> updatedPlants) async {
    if (updatedPlants.isEmpty) return;

    final batch = _db.batch();
    final col = _plantsCollection(uid);

    for (final plant in updatedPlants) {
      batch.set(col.doc(plant.id), plant.toMap());
    }

    await batch.commit();
  }

  /// Αποθήκευση προτιμήσεων χρήστη (γλώσσα, τοποθεσία καιρού) στο users/{uid}
  Future<void> saveUserPreferences(
    String uid, {
    String? languageCode,
    SavedLocation? weatherLocation,
  }) async {
    final payload = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (languageCode != null) {
      payload['languageCode'] = languageCode;
    }
    if (weatherLocation != null) {
      payload['weatherLocation'] = weatherLocation.toJson();
    }
    await _userDoc(uid).set(payload, SetOptions(merge: true));
  }

  /// Ανάκτηση αποθηκευμένων προτιμήσεων χρήστη από το users/{uid}
  Future<UserPreferences> fetchUserPreferences(String uid) async {
    final doc = await _userDoc(uid).get();
    if (!doc.exists || doc.data() == null) {
      return const UserPreferences();
    }
    final data = doc.data() as Map<String, dynamic>;
    final lang = data['languageCode'] as String?;
    final rawLoc = data['weatherLocation'];
    SavedLocation? loc;
    if (rawLoc is Map<String, dynamic>) {
      loc = SavedLocation.fromJson(rawLoc);
    }
    return UserPreferences(languageCode: lang, weatherLocation: loc);
  }
}
