import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/plant.dart';

class FirestorePlantService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference _plantsCollection(String uid) {
    return _db.collection('users').doc(uid).collection('plants');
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
}
