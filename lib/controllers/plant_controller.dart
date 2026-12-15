// lib/controllers/plant_controller.dart
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/plant.dart';
import '../services/firestore_plant_service.dart';
import '../services/notification_service.dart';
import '../services/plant_storage_service.dart';
import '../services/weather_service.dart';
import 'auth_controller.dart';

final storageServiceProvider = Provider<PlantStorageService>((ref) {
  return PlantStorageService();
});

final firestorePlantServiceProvider = Provider<FirestorePlantService>((ref) {
  return FirestorePlantService();
});

// 1. Φίλτρα Κατάστασης
enum PlantFilter { all, needsWater, ok }

class PlantFilterNotifier extends Notifier<PlantFilter> {
  @override
  PlantFilter build() => PlantFilter.all;

  void setFilter(PlantFilter filter) => state = filter;
}

final plantFilterProvider = NotifierProvider<PlantFilterNotifier, PlantFilter>(
  PlantFilterNotifier.new,
);

// 2. Κριτήρια Ταξινόμησης (Sort)
enum PlantSort { needsWaterFirst, nameAsc, recentlyWatered }

class PlantSortNotifier extends Notifier<PlantSort> {
  @override
  PlantSort build() => PlantSort.needsWaterFirst;

  void setSort(PlantSort sort) => state = sort;
}

final plantSortProvider = NotifierProvider<PlantSortNotifier, PlantSort>(
  PlantSortNotifier.new,
);

// 3. Search Query Notifier
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

// 4. Plant List Notifier (Hybrid: Cloud Firestore + Local Cache + Notifications)
class PlantNotifier extends Notifier<List<Plant>> {
  StreamSubscription<List<Plant>>? _firestoreSub;
  bool _initialMigrationChecked = false;

  @override
  List<Plant> build() {
    ref.onDispose(() {
      _firestoreSub?.cancel();
    });

    // Παρακολουθούμε τις αλλαγές χρήστη (Guest -> Registered / Login / Logout)
    final authAsync = ref.watch(authStateProvider);
    final user = authAsync.value;

    _initDataSource(user);
    return stateOrNull ?? [];
  }

  PlantStorageService get _storageService => ref.read(storageServiceProvider);

  FirestorePlantService get _firestoreService =>
      ref.read(firestorePlantServiceProvider);

  String? get _currentUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null; // Linux Desktop fallback
    }
  }

  Future<void> _initDataSource(User? user) async {
    await _firestoreSub?.cancel();
    _firestoreSub = null;

    // 1. Φορτώνουμε πάντα πρώτα τα τοπικά δεδομένα για άμεση εμφάνιση (0ms)
    final localPlants = await _storageService.loadPlants();
    if (state.isEmpty) {
      state = localPlants;
      _rescheduleAllNotifications(localPlants);
    }

    final uid = user?.uid ?? _currentUid;
    if (uid == null) {
      // Offline / Linux Desktop mode: δουλεύουμε αποκλειστικά με local storage
      state = localPlants;
      _rescheduleAllNotifications(localPlants);
      return;
    }

    // 2. Σύνδεση με Cloud Firestore για το συγκεκριμένο uid
    try {
      _firestoreSub = _firestoreService
          .watchUserPlants(uid)
          .listen(
            (cloudPlants) async {
              if (cloudPlants.isEmpty &&
                  localPlants.isNotEmpty &&
                  !_initialMigrationChecked) {
                // Πρώτη σύνδεση: ανεβάζουμε τα υπάρχοντα τοπικά φυτά στο cloud
                _initialMigrationChecked = true;
                await _firestoreService.batchUploadPlants(uid, localPlants);
                return;
              }

              _initialMigrationChecked = true;
              state = cloudPlants;
              _rescheduleAllNotifications(cloudPlants);
              // Κρατάμε ενημερωμένο και το τοπικό cache
              await _storageService.savePlants(cloudPlants);
            },
            onError: (e) {
              debugPrint('Firestore stream error (falling back to local): $e');
            },
          );
    } catch (e) {
      debugPrint('Firestore unavailable on this platform: $e');
    }
  }

  // Helper για μοναδικό int ID ειδοποίησης
  int _getNotificationId(String plantId) => plantId.hashCode.abs();

  /// Επαναπρογραμματίζει όλες τις μελλοντικές ειδοποιήσεις για τη λίστα φυτών
  void _rescheduleAllNotifications(List<Plant> plants) {
    for (final plant in plants) {
      _scheduleNotificationForPlant(plant);
    }
  }

  // Helper για προγραμματισμό ειδοποίησης στις 09:00 π.μ. την ημέρα λήξης
  void _scheduleNotificationForPlant(Plant plant) {
    final nextWateringDate = plant.lastWatered.add(
      Duration(days: plant.effectiveWateringInterval),
    );

    final reminderDateTime = DateTime(
      nextWateringDate.year,
      nextWateringDate.month,
      nextWateringDate.day,
      9, // 09:00 π.μ.
      0,
    );

    final lang = ref.read(localeProvider).languageCode;
    String notificationLabel = plant.name;

    if (plant.isSmartMode) {
      final simulatedAfterWatering = plant.copyWith(
        lastWatered: nextWateringDate,
        wateringsSinceLastFeed: plant.wateringsSinceLastFeed + 1,
      );
      final nextFeedCheck = simulatedAfterWatering.evaluateFertilizer(
        languageCode: lang,
      );
      final fertDueDay = nextFeedCheck.estimatedNextDate;
      final isFertDueOnWateringDay =
          nextFeedCheck.shouldFertilize ||
          (fertDueDay != null &&
              !fertDueDay.isAfter(
                DateTime(
                  nextWateringDate.year,
                  nextWateringDate.month,
                  nextWateringDate.day,
                ),
              ));

      if (isFertDueOnWateringDay) {
        final fertTag = switch (lang) {
          'el' => '(+ Λίπανση / NPK)',
          'fr' => '(+ Engrais / NPK)',
          'de' => '(+ Dünger / NPK)',
          'it' => '(+ Concime / NPK)',
          'es' => '(+ Fertilizante / NPK)',
          _ => '(+ Fertilizer / NPK)',
        };
        notificationLabel = '${plant.name} $fertTag';
      }
    }

    NotificationService().schedulePlantWatering(
      notificationId: _getNotificationId(plant.id),
      plantName: notificationLabel,
      scheduledDate: reminderDateTime,
      languageCode: lang,
    );
  }

  /// Αυτο-βαθμονόμηση baseInterval όταν υπάρχει συστηματική απόκλιση >= 2 ημερών
  /// σε 2 συνεχόμενα ποτίσματα της ίδιας φοράς (νωρίτερα ή αργότερα).
  int _computeCalibratedBaseInterval(Plant plant, DateTime now) {
    if (!plant.isSmartMode) return plant.wateringIntervalDays;

    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(
      plant.lastWatered.year,
      plant.lastWatered.month,
      plant.lastWatered.day,
    );
    final actualDays = today.difference(lastDay).inDays;
    final predictedDays = plant.effectiveWateringInterval;

    // Αγνοούμε αυθημερόν διπλά πατήματα (< 1 ημέρα) ή ακραίες απουσίες (> 2x πρόβλεψη)
    if (actualDays < 1 || actualDays > predictedDays * 2) {
      return plant.wateringIntervalDays;
    }

    final diff = actualDays - predictedDays;
    if (diff.abs() < 2) {
      return plant.wateringIntervalDays;
    }

    if (plant.wateringHistory.isNotEmpty) {
      final prevWatered = plant.wateringHistory.first;
      final prevDay = DateTime(
        prevWatered.year,
        prevWatered.month,
        prevWatered.day,
      );
      final prevInterval = lastDay.difference(prevDay).inDays;
      final prevDiff = prevInterval - predictedDays;

      if (diff <= -2 && prevDiff <= -1) {
        return (plant.wateringIntervalDays - 1).clamp(2, 30);
      } else if (diff >= 2 && prevDiff >= 1) {
        return (plant.wateringIntervalDays + 1).clamp(2, 30);
      }
    }

    return plant.wateringIntervalDays;
  }

  Future<void> addPlant(Plant plant) async {
    state = [...state, plant];
    await _storageService.savePlants(state);
    _scheduleNotificationForPlant(plant);

    final uid = _currentUid;
    if (uid != null) {
      await _firestoreService.upsertPlant(uid, plant);
    }
  }

  Future<void> updatePlant(Plant updatedPlant) async {
    state = [
      for (final plant in state)
        if (plant.id == updatedPlant.id) updatedPlant else plant,
    ];
    await _storageService.savePlants(state);
    _scheduleNotificationForPlant(updatedPlant);

    final uid = _currentUid;
    if (uid != null) {
      await _firestoreService.upsertPlant(uid, updatedPlant);
    }
  }

  Future<void> deletePlant(String id) async {
    NotificationService().cancelNotification(_getNotificationId(id));
    state = state.where((p) => p.id != id).toList();
    await _storageService.savePlants(state);

    final uid = _currentUid;
    if (uid != null) {
      await _firestoreService.deletePlant(uid, id);
    }
  }

  Future<void> waterPlant(String id) async {
    Plant? updated;
    final now = DateTime.now();

    state = [
      for (final plant in state)
        if (plant.id == id)
          updated = plant.copyWith(
            wateringIntervalDays: _computeCalibratedBaseInterval(plant, now),
            lastWatered: now,
            wateringHistory: [plant.lastWatered, ...plant.wateringHistory],
            wateringsSinceLastFeed: plant.wateringsSinceLastFeed + 1,
          )
        else
          plant,
    ];
    await _storageService.savePlants(state);
    if (updated != null) {
      _scheduleNotificationForPlant(updated);
      final uid = _currentUid;
      if (uid != null) {
        await _firestoreService.upsertPlant(uid, updated);
      }
    }
  }

  Future<void> undoWatering(String id) async {
    Plant? restored;
    state = [
      for (final plant in state)
        if (plant.id == id && plant.wateringHistory.isNotEmpty)
          restored = plant.copyWith(
            lastWatered: plant.wateringHistory.first,
            wateringHistory: plant.wateringHistory.sublist(1),
            wateringsSinceLastFeed: (plant.wateringsSinceLastFeed - 1).clamp(
              0,
              999,
            ),
          )
        else
          plant,
    ];
    await _storageService.savePlants(state);
    if (restored != null) {
      _scheduleNotificationForPlant(restored);
      final uid = _currentUid;
      if (uid != null) {
        await _firestoreService.upsertPlant(uid, restored);
      }
    }
  }

  Future<void> fertilizePlant(String id) async {
    Plant? updated;
    state = [
      for (final plant in state)
        if (plant.id == id)
          updated = plant.copyWith(
            wateringsSinceLastFeed: 0,
            lastFertilized: DateTime.now(),
          )
        else
          plant,
    ];
    await _storageService.savePlants(state);
    if (updated != null) {
      _scheduleNotificationForPlant(updated);
      final uid = _currentUid;
      if (uid != null) {
        await _firestoreService.upsertPlant(uid, updated);
      }
    }
  }

  /// Γρήγορη εναλλαγή Χειροκίνητου <-> Έξυπνου Μοντέλου για υπάρχον φυτό
  Future<void> toggleSmartMode(String id, bool enabled) async {
    Plant? updated;
    state = [
      for (final plant in state)
        if (plant.id == id)
          updated = plant.copyWith(isSmartMode: enabled)
        else
          plant,
    ];
    await _storageService.savePlants(state);
    if (updated != null) {
      _scheduleNotificationForPlant(updated);
      final uid = _currentUid;
      if (uid != null) {
        await _firestoreService.upsertPlant(uid, updated);
      }
    }
  }

  /// Ποτίζει μαζικά όλα τα φυτά από τα δοθέντα IDs που χρειάζονται νερό.
  /// Επιστρέφει το snapshot των φυτών ΠΡΙΝ το πότισμα (για Undo).
  Future<List<Plant>> waterMultiplePlants(List<String> plantIds) async {
    final targetSet = plantIds.toSet();
    final previousSnapshots = <Plant>[];
    final updatedPlants = <Plant>[];
    final now = DateTime.now();

    final nextState = state.map((plant) {
      if (targetSet.contains(plant.id) && plant.needsWater) {
        previousSnapshots.add(plant);
        final watered = plant.copyWith(
          wateringIntervalDays: _computeCalibratedBaseInterval(plant, now),
          lastWatered: now,
          wateringHistory: [now, ...plant.wateringHistory],
          wateringsSinceLastFeed: plant.wateringsSinceLastFeed + 1,
        );
        updatedPlants.add(watered);
        return watered;
      }
      return plant;
    }).toList();

    if (updatedPlants.isEmpty) return const [];

    state = nextState;
    await _storageService.savePlants(state);

    final uid = _currentUid;
    if (uid != null) {
      await _firestoreService.updatePlantsBatch(uid, updatedPlants);
    }

    for (final plant in updatedPlants) {
      _scheduleNotificationForPlant(plant);
    }

    return previousSnapshots;
  }

  /// Επαναφέρει μαζικά τα φυτά στην κατάσταση πριν το μαζικό πότισμα
  Future<void> restorePlantsBatch(List<Plant> previousSnapshots) async {
    if (previousSnapshots.isEmpty) return;

    final restoreMap = {for (final p in previousSnapshots) p.id: p};

    state = state.map((plant) {
      return restoreMap[plant.id] ?? plant;
    }).toList();

    await _storageService.savePlants(state);

    final uid = _currentUid;
    if (uid != null) {
      await _firestoreService.updatePlantsBatch(uid, previousSnapshots);
    }

    for (final plant in previousSnapshots) {
      final scheduledDate = plant.lastWatered.add(
        Duration(days: plant.effectiveWateringInterval),
      );
      if (scheduledDate.isAfter(DateTime.now())) {
        _scheduleNotificationForPlant(plant);
      } else {
        await NotificationService().cancelNotification(
          _getNotificationId(plant.id),
        );
      }
    }
  }
}

final plantListProvider = NotifierProvider<PlantNotifier, List<Plant>>(
  PlantNotifier.new,
);

// 5. Σύνθετος Computed Provider: Filter + Search + Sort
final filteredPlantsProvider = Provider<List<Plant>>((ref) {
  ref.watch(weatherProvider);
  final plants = ref.watch(plantListProvider);
  final filter = ref.watch(plantFilterProvider);
  final sort = ref.watch(plantSortProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  var result = plants.where((p) {
    switch (filter) {
      case PlantFilter.needsWater:
        return p.needsWater;
      case PlantFilter.ok:
        return !p.needsWater;
      case PlantFilter.all:
        return true;
    }
  }).toList();

  if (query.isNotEmpty) {
    result = result.where((p) {
      final nameMatches = p.name.toLowerCase().contains(query);
      final speciesMatches = p.species.toLowerCase().contains(query);
      return nameMatches || speciesMatches;
    }).toList();
  }

  switch (sort) {
    case PlantSort.needsWaterFirst:
      result.sort((a, b) => a.hydrationLevel.compareTo(b.hydrationLevel));
      break;
    case PlantSort.nameAsc:
      result.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      break;
    case PlantSort.recentlyWatered:
      result.sort((a, b) => b.lastWatered.compareTo(a.lastWatered));
      break;
  }

  return result;
});

// Locale State Management (6 γλώσσες + auto-detect + Cloud sync ανά χρήστη)
class LocaleNotifier extends Notifier<Locale> {
  static const _localePrefKey = 'user_locale_code';
  static const supportedCodes = ['en', 'el', 'fr', 'de', 'it', 'es'];

  String? get _currentUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  @override
  Locale build() {
    final authUser = ref.watch(authStateProvider).value;
    final uid = authUser?.uid ?? _currentUid;
    _loadAndSyncLocale(uid);
    return _detectDeviceLocale();
  }

  Locale _detectDeviceLocale() {
    final deviceCode =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    if (supportedCodes.contains(deviceCode)) {
      return Locale(deviceCode);
    }
    return const Locale('en');
  }

  Future<void> _loadAndSyncLocale(String? uid) async {
    final prefs = await SharedPreferences.getInstance();
    final localCode = prefs.getString(_localePrefKey);
    if (localCode != null && supportedCodes.contains(localCode)) {
      state = Locale(localCode);
    }

    if (uid != null) {
      try {
        final cloudPrefs = await ref
            .read(firestorePlantServiceProvider)
            .fetchUserPreferences(uid);
        final cloudCode = cloudPrefs.languageCode;
        if (cloudCode != null && supportedCodes.contains(cloudCode)) {
          if (state.languageCode != cloudCode) {
            state = Locale(cloudCode);
          }
          await prefs.setString(_localePrefKey, cloudCode);
        } else if (localCode != null && supportedCodes.contains(localCode)) {
          await ref
              .read(firestorePlantServiceProvider)
              .saveUserPreferences(uid, languageCode: localCode);
        }
      } catch (_) {}
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localePrefKey, locale.languageCode);

    final uid = _currentUid;
    if (uid != null) {
      try {
        await ref
            .read(firestorePlantServiceProvider)
            .saveUserPreferences(uid, languageCode: locale.languageCode);
      } catch (_) {}
    }
  }

  Future<void> toggleLocale() async {
    final nextIndex =
        (supportedCodes.indexOf(state.languageCode) + 1) %
        supportedCodes.length;
    await setLocale(Locale(supportedCodes[nextIndex]));
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
