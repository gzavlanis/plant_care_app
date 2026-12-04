// lib/utils/image_helper.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class ImageHelper {
  /// Μετατρέπει ένα XFile (ή File) σε Base64 Data URI έτοιμο για Firestore.
  /// Επιστρέφει null αν το αρχείο είναι υπερβολικά μεγάλο (> 750 KB).
  static Future<String?> xFileToBase64DataUri(XFile file) async {
    final bytes = await file.readAsBytes();
    if (bytes.lengthInBytes > 750 * 1024) {
      debugPrint(
        'Image exceeds 750KB limit (${bytes.lengthInBytes} bytes). Consider lower resolution.',
      );
      return null;
    }
    final base64Str = base64Encode(bytes);
    return 'data:image/jpeg;base64,$base64Str';
  }

  /// Επιστρέφει τον κατάλληλο ImageProvider για οποιοδήποτε imageUrl (Base64, HTTP ή τοπικό File)
  static ImageProvider? getImageProvider(String? source) {
    if (source == null || source.trim().isEmpty) return null;

    if (source.startsWith('data:image')) {
      try {
        final base64Part = source.split(',').last;
        final bytes = base64Decode(base64Part);
        return MemoryImage(bytes);
      } catch (e) {
        debugPrint('Invalid base64 image: $e');
        return null;
      }
    }

    if (source.startsWith('http://') || source.startsWith('https://')) {
      return NetworkImage(source);
    }

    if (!kIsWeb) {
      final file = File(source);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    return null;
  }

  /// Ελέγχει αν υπάρχει έγκυρη εικόνα προς προβολή
  static bool hasValidImage(String? source) {
    return getImageProvider(source) != null;
  }
}
