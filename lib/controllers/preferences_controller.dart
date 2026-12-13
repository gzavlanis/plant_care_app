// lib/controllers/preferences_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  @override
  UserPreferencesState build() {
    _loadFromDisk();
    return const UserPreferencesState();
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

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setCardLayout(PlantCardLayout layout) async {
    state = state.copyWith(cardLayout: layout);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_layoutKey, layout.name);
  }
}

final userPreferencesProvider =
    NotifierProvider<UserPreferencesNotifier, UserPreferencesState>(
      UserPreferencesNotifier.new,
    );
