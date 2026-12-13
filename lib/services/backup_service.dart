import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Εξαγωγή όλων των δεδομένων του χρήστη σε JSON αρχείο
  Future<void> exportUserBackup() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Δεν βρέθηκε συνδεδεμένος χρήστης.');
    }

    // 1. Ανάκτηση συλλογών του χρήστη (προσάρμοσε τα collection names στα δικά σου)
    final plantsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('plants')
        .get();

    final careLogsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('care_logs')
        .get();

    // 2. Μετατροπή των Firestore Timestamps σε ISO-8601 strings για έγκυρο JSON
    final plantsList = plantsSnapshot.docs.map((doc) {
      return {'id': doc.id, ..._sanitizeMap(doc.data())};
    }).toList();

    final logsList = careLogsSnapshot.docs.map((doc) {
      return {'id': doc.id, ..._sanitizeMap(doc.data())};
    }).toList();

    // 3. Δομή του Backup payload
    final backupData = {
      'app': 'Kipos Care',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'userId': user.uid,
      'data': {'plants': plantsList, 'care_logs': logsList},
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(backupData);

    // 4. Δημιουργία προσωρινού αρχείου με ημερομηνία στο όνομα
    final tempDir = await getTemporaryDirectory();
    final dateTag = DateTime.now().toIso8601String().split('T').first;
    final file = File('${tempDir.path}/kipos_care_backup_$dateTag.json');
    await file.writeAsString(jsonString, encoding: utf8);

    // 5. Άνοιγμα του Android Share / Save sheet (Downloads, Drive, Files κ.λπ.)
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Kipos Care Backup ($dateTag)',
      ),
    );
  }

  /// Επαναφορά δεδομένων από επιλεγμένο JSON αρχείο backup
  Future<int> importUserBackup() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Δεν βρέθηκε συνδεδεμένος χρήστης.');
    }

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result.isEmpty || result.single.path == null) {
      return 0; // Ο χρήστης ακύρωσε την επιλογή
    }

    final file = File(result.single.path!);
    final content = await file.readAsString(encoding: utf8);
    final Map<String, dynamic> decoded = jsonDecode(content);

    if (decoded['app'] != 'Kipos Care' || decoded['data'] == null) {
      throw const FormatException(
        'Μη έγκυρο αρχείο αντιγράφου ασφαλείας Kipos Care.',
      );
    }

    final plants = (decoded['data']['plants'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final careLogs = (decoded['data']['care_logs'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final batch = _firestore.batch();
    final userDoc = _firestore.collection('users').doc(user.uid);
    final userPlantsRef = userDoc.collection('plants');
    final userLogsRef = userDoc.collection('care_logs');

    for (final plant in plants) {
      final docId = plant['id'] as String?;
      final data = Map<String, dynamic>.from(plant)..remove('id');
      final docRef = docId != null
          ? userPlantsRef.doc(docId)
          : userPlantsRef.doc();
      batch.set(docRef, data, SetOptions(merge: true));
    }

    for (final log in careLogs) {
      final docId = log['id'] as String?;
      final data = Map<String, dynamic>.from(log)..remove('id');
      final docRef = docId != null ? userLogsRef.doc(docId) : userLogsRef.doc();
      batch.set(docRef, data, SetOptions(merge: true));
    }

    await batch.commit();
    return plants.length + careLogs.length;
  }

  /// Βοηθητική συνάρτηση για μετατροπή Firestore Timestamp σε String
  Map<String, dynamic> _sanitizeMap(Map<String, dynamic> raw) {
    return raw.map((key, value) {
      if (value is Timestamp) {
        return MapEntry(key, value.toDate().toIso8601String());
      } else if (value is Map<String, dynamic>) {
        return MapEntry(key, _sanitizeMap(value));
      }
      return MapEntry(key, value);
    });
  }
}
