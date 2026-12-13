import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

class BackupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Εξαγωγή όλων των φυτών (μαζί με το ιστορικό φροντίδας τους) σε JSON αρχείο
  Future<void> exportUserBackup() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Δεν βρέθηκε συνδεδεμένος χρήστης.');
    }

    final plantsSnapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('plants')
        .get();

    final plantsList = plantsSnapshot.docs.map((doc) {
      return {'id': doc.id, ..._sanitizeMap(doc.data())};
    }).toList();

    final backupData = {
      'app': 'Kipos Care',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'userId': user.uid,
      'data': {'plants': plantsList},
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(backupData);
    final bytes = Uint8List.fromList(utf8.encode(jsonString));
    final dateTag = DateTime.now().toIso8601String().split('T').first;
    final fileName = 'kipos_care_backup_$dateTag.json';

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, name: fileName, mimeType: 'application/json'),
        ],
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

    if (result.isEmpty) {
      return 0; // Ο χρήστης ακύρωσε την επιλογή
    }

    final picked = result.single;
    final String content;

    if (!kIsWeb && picked.path != null) {
      content = await File(picked.path!).readAsString(encoding: utf8);
    } else {
      content = await picked.xFile.readAsString();
    }

    final Map<String, dynamic> decoded = jsonDecode(content);

    if (decoded['app'] != 'Kipos Care' || decoded['data'] == null) {
      throw const FormatException(
        'Μη έγκυρο αρχείο αντιγράφου ασφαλείας Kipos Care.',
      );
    }

    final plants = (decoded['data']['plants'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final batch = _firestore.batch();
    final userPlantsRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('plants');

    for (final plant in plants) {
      final docId = plant['id'] as String?;
      final data = Map<String, dynamic>.from(plant)..remove('id');
      final docRef = docId != null
          ? userPlantsRef.doc(docId)
          : userPlantsRef.doc();
      batch.set(docRef, data, SetOptions(merge: true));
    }

    await batch.commit();
    return plants.length;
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
