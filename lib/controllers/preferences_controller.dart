// lib/controllers/preferences_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_controller.dart';

/// Τρόπος εμφάνισης καρτών φυτών
enum PlantCardLayout { grid, list, compact }

class UserPreferencesState {
  final ThemeMode themeMode;
  final PlantCardLayout cardLayout;

  const UserPreferencesState({
    this.themeMode = ThemeMode.system,
    this.cardLayout = PlantCardLayout.grid,
  });

  UserPreferencesState copyWith({
    ThemeMode? themeMode,
    PlantCardLayout? cardLayout,
  }) {
    return UserPreferencesState(
      themeMode: themeMode ?? this.themeMode,
      cardLayout: cardLayout ?? this.cardLayout,
    );
  }
}

class UserPreferencesNotifier extends Notifier<UserPreferencesState> {
  static const _themeKey = 'pref_theme_mode';
  static const _layoutKey = 'pref_plant_card_layout';

  bool _localLoaded = false;

  @override
  UserPreferencesState build() {
    if (!_localLoaded) {
      _localLoaded = true;
      _loadFromDisk();
    }

    // Ζωντανός συγχρονισμός από το Firestore όταν αλλάζει το προφίλ του συνδεδεμένου χρήστη
    ref.listen(userProfileProvider, (previous, next) {
      final profile = next.value;
      if (profile == null) return;
      _syncFromCloudProfile(profile);
    });

    return stateOrNull ?? const UserPreferencesState();
  }

  Future<void> _loadFromDisk() async {
    final prefs = await SharedPreferences.getInstance();

    final savedTheme = prefs.getString(_themeKey);
    final savedLayout = prefs.getString(_layoutKey);

    final themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == savedTheme,
      orElse: () => ThemeMode.system,
    );

    final cardLayout = PlantCardLayout.values.firstWhere(
      (e) => e.name == savedLayout,
      orElse: () => PlantCardLayout.grid,
    );

    state = UserPreferencesState(themeMode: themeMode, cardLayout: cardLayout);
  }

  Future<void> _syncFromCloudProfile(Map<String, dynamic> profile) async {
    final rawPrefs = profile['preferences'];
    if (rawPrefs is! Map) {
      // Ο χρήστης δεν έχει ακόμα preferences στο cloud -> ανεβάζουμε τις τρέχουσες τοπικές
      await _pushToCloud(state);
      return;
    }

    final cloudTheme = rawPrefs['themeMode'] as String?;
    final cloudLayout = rawPrefs['cardLayout'] as String?;

    final nextTheme = cloudTheme != null
        ? ThemeMode.values.firstWhere(
            (e) => e.name == cloudTheme,
            orElse: () => state.themeMode,
          )
        : state.themeMode;

    final nextLayout = cloudLayout != null
        ? PlantCardLayout.values.firstWhere(
            (e) => e.name == cloudLayout,
            orElse: () => state.cardLayout,
          )
        : state.cardLayout;

    if (nextTheme != state.themeMode || nextLayout != state.cardLayout) {
      state = UserPreferencesState(
        themeMode: nextTheme,
        cardLayout: nextLayout,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, nextTheme.name);
      await prefs.setString(_layoutKey, nextLayout.name);
    }
  }

  Future<void> _pushToCloud(UserPreferencesState target) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.isAnonymous) return;

      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'preferences': {
          'themeMode': target.themeMode.name,
          'cardLayout': target.cardLayout.name,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Cloud preferences sync skipped: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
    await _pushToCloud(next);
  }

  Future<void> setCardLayout(PlantCardLayout layout) async {
    final next = state.copyWith(cardLayout: layout);
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_layoutKey, layout.name);
    await _pushToCloud(next);
  }
}

final userPreferencesProvider =
    NotifierProvider<UserPreferencesNotifier, UserPreferencesState>(
      UserPreferencesNotifier.new,
    );
