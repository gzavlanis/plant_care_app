// lib/models/plant.dart
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/smart_watering_engine.dart';
import '../services/weather_service.dart';

// Enum για τους διαθέσιους χώρους με όνομα και εικονίδιο
enum PlantLocation {
  balconySouth('South Balcony', Icons.wb_sunny_outlined),
  balconyNorth('North Balcony', Icons.cloud_outlined),
  livingRoom('Living Room', Icons.weekend_outlined),
  office('Office', Icons.desk_outlined),
  bedroom('Bedroom', Icons.bed_outlined),
  garden('Garden', Icons.yard_outlined);

  final String label;
  final IconData icon;

  const PlantLocation(this.label, this.icon);

  String get smartLocationType {
    switch (this) {
      case PlantLocation.balconySouth:
      case PlantLocation.garden:
        return 'outdoor_sun';
      case PlantLocation.balconyNorth:
        return 'outdoor_shade';
      case PlantLocation.livingRoom:
      case PlantLocation.office:
      case PlantLocation.bedroom:
        return 'indoor_low_light';
    }
  }

  // Δυναμική μετάφραση βάσει του ενεργού Locale
  String localizedLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return label;

    switch (this) {
      case PlantLocation.balconySouth:
        return l10n.locBalconySouth;
      case PlantLocation.balconyNorth:
        return l10n.locBalconyNorth;
      case PlantLocation.livingRoom:
        return l10n.locLivingRoom;
      case PlantLocation.office:
        return l10n.locOffice;
      case PlantLocation.bedroom:
        return l10n.locBedroom;
      case PlantLocation.garden:
        return l10n.locGarden;
    }
  }
}

class Plant {
  final String id;
  final String name;
  final String species;
  final int wateringIntervalDays;
  final DateTime lastWatered;
  final String? imageUrl;
  final List<DateTime> wateringHistory;
  final PlantLocation location;

  // Smart Watering & Fertilizer Engine Fields
  final bool isSmartMode;
  final String plantType; // standard_houseplant, foliage_tropical, succulent_cactus, flowering_bulb, woody_bonsai
  final String
  growthCycle; // 'auto', 'spring_summer', 'autumn_winter', 'evergreen_indoor'
  final String
  growthPhase; // 'auto', 'vegetative', 'reproductive', 'storage_hardening'
  final String plantingEnvironment; // 'pot' ή 'in_ground'
  final String
  potType; // plastic, terracotta, glazed_ceramic, fabric, none_ground
  final String soilType; // balanced_potting, inorganic_succulent, bark_orchid, peat_heavy, sandy_coastal, clay_heavy, rocky_chalky
  final double potVolumeLiters;
  final double rootDepthMeters;
  final bool hasMulch;
  final bool isSheltered;
  final bool isDormant;
  final int wateringsSinceLastFeed;
  final DateTime? lastFertilized;

  const Plant({
    required this.id,
    required this.name,
    required this.species,
    required this.wateringIntervalDays,
    required this.lastWatered,
    this.imageUrl,
    this.wateringHistory = const [],
    this.location = PlantLocation.balconySouth,
    this.isSmartMode = false,
    this.plantType = 'standard_houseplant',
    this.growthCycle = 'auto',
    this.growthPhase = 'auto',
    this.plantingEnvironment = 'pot',
    this.potType = 'plastic',
    this.soilType = 'balanced_potting',
    this.potVolumeLiters = 4.0,
    this.rootDepthMeters = 0.40,
    this.hasMulch = false,
    this.isSheltered = false,
    this.isDormant = false,
    this.wateringsSinceLastFeed = 0,
    this.lastFertilized,
  });

  Plant copyWith({
    String? id,
    String? name,
    String? species,
    int? wateringIntervalDays,
    DateTime? lastWatered,
    String? imageUrl,
    List<DateTime>? wateringHistory,
    PlantLocation? location,
    bool? isSmartMode,
    String? plantType,
    String? growthCycle,
    String? growthPhase,
    String? plantingEnvironment,
    String? potType,
    String? soilType,
    double? potVolumeLiters,
    double? rootDepthMeters,
    bool? hasMulch,
    bool? isSheltered,
    bool? isDormant,
    int? wateringsSinceLastFeed,
    DateTime? lastFertilized,
  }) {
    return Plant(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      wateringIntervalDays: wateringIntervalDays ?? this.wateringIntervalDays,
      lastWatered: lastWatered ?? this.lastWatered,
      imageUrl: imageUrl ?? this.imageUrl,
      wateringHistory: wateringHistory ?? this.wateringHistory,
      location: location ?? this.location,
      isSmartMode: isSmartMode ?? this.isSmartMode,
      plantType: plantType ?? this.plantType,
      growthCycle: growthCycle ?? this.growthCycle,
      growthPhase: growthPhase ?? this.growthPhase,
      plantingEnvironment: plantingEnvironment ?? this.plantingEnvironment,
      potType: potType ?? this.potType,
      soilType: soilType ?? this.soilType,
      potVolumeLiters: potVolumeLiters ?? this.potVolumeLiters,
      rootDepthMeters: rootDepthMeters ?? this.rootDepthMeters,
      hasMulch: hasMulch ?? this.hasMulch,
      isSheltered: isSheltered ?? this.isSheltered,
      isDormant: isDormant ?? this.isDormant,
      wateringsSinceLastFeed:
          wateringsSinceLastFeed ?? this.wateringsSinceLastFeed,
      lastFertilized: lastFertilized ?? this.lastFertilized,
    );
  }

  /// Ελέγχει αν η τοποθεσία είναι εξωτερικός χώρος (μπαλκόνι ή κήπος)
  bool get isOutdoorLocation =>
      location == PlantLocation.garden ||
      location == PlantLocation.balconySouth ||
      location == PlantLocation.balconyNorth;

  /// Εντοπίζει αυτόματα τον φαινολογικό κύκλο ανάπτυξης όταν growthCycle == 'auto'
  String get resolvedGrowthCycle {
    if (growthCycle != 'auto' && growthCycle.isNotEmpty) {
      return growthCycle;
    }

    final query = '${species.toLowerCase()} ${name.toLowerCase()}';

    // Αναγνώριση γεωφύτων φθινοπωρινής/χειμερινής βλάστησης (θερινός λήθαργος)
    const autumnWinterKeywords = [
      'pancratium',
      'sea daffodil',
      'κρινακι',
      'κρινάκι',
      'narcissus',
      'daffodil',
      'paperwhite',
      'ναρκισσ',
      'νάρκισσ',
      'cyclamen',
      'κυκλαμιν',
      'κυκλάμιν',
      'anemone',
      'ανεμων',
      'ανεμών',
      'freesia',
      'φρεζι',
      'φρέζι',
      'drimia',
      'urginea',
      'ασκιλλα',
      'ασκίλλα',
      'himantoglossum',
      'orchis',
      'ophrys',
      'serapias',
      'muscari',
      'crocus',
      'κροκος',
      'κρόκος',
      'iris reticulata',
      'iris unguicularis',
      'oxalis',
      'οξαλιδ',
      'tulipa',
      'τουλιπ',
      'τουλίπ',
      'hyacinth',
      'υακινθ',
      'υάκινθ',
      'galanthus',
      'γαλανθ',
      'γάλανθ',
      'allium',
      'ranunculus',
      'νεραγκουλ',
      'νεράγκουλ',
    ];

    if (autumnWinterKeywords.any(query.contains)) {
      return 'autumn_winter';
    }

    // Σε εσωτερικό χώρο τα φυτά διατηρούν συνεχή μεταβολισμό υπό ελεγχόμενη θερμοκρασία
    if (!isOutdoorLocation) {
      return 'evergreen_indoor';
    }

    return 'spring_summer';
  }

  /// Υπολογίζει πίστωση ημερών λόγω επερχόμενης βροχής (μόνο για ακάλυπτα εξωτερικά φυτά)
  int get rainwaterOffsetDays {
    if (!isSmartMode || !isOutdoorLocation || isSheltered) return 0;
    final rainMm = WeatherService.latestSnapshot?.upcomingRainMm ?? 0.0;
    if (rainMm >= 12.0) return 2;
    if (rainMm >= 6.0) return 1;
    return 0;
  }

  /// Υπολογίζει το διάστημα με το Smart Engine ανεξάρτητα από το αν είναι ενεργό
  int get smartCalculatedInterval {
    final liveWeather = WeatherService.latestSnapshot;
    return SmartWateringEngine.calculateNextIntervalDays(
      baseInterval: wateringIntervalDays.toDouble(),
      plantType: plantType,
      plantingEnvironment: plantingEnvironment,
      potType: plantingEnvironment == 'in_ground' ? 'none_ground' : potType,
      soilType: soilType,
      locationType: location.smartLocationType,
      meanEt0: liveWeather?.meanEt0 ?? MediterraneanClimateHelper.currentEt0(),
      potVolumeLiters: potVolumeLiters,
      rootDepthMeters: rootDepthMeters,
      dayLengthHours:
          liveWeather?.todayDaylightHours ??
          MediterraneanClimateHelper.currentDayLength(),
      hasMulch: hasMulch,
      isDormant: isDormant,
    );
  }

  /// Ενεργό διάστημα ποτίσματος (Χειροκίνητο ή Smart Engine + Πίστωση Βροχής)
  int get effectiveWateringInterval {
    if (!isSmartMode) return wateringIntervalDays;
    return (smartCalculatedInterval + rainwaterOffsetDays).clamp(1, 45);
  }

  /// Αξιολόγηση λίπανσης βάσει φυσιολογικού, φαινολογικού & κλιματικού μοντέλου
  FertilizerDecision evaluateFertilizer({bool? isGreek, String? languageCode}) {
    final effectiveLang = languageCode ?? ((isGreek ?? false) ? 'el' : 'en');
    final liveWeather = WeatherService.latestSnapshot;
    return SmartFertilizerEngine.evaluate(
      plantType: plantType,
      growthCycle: resolvedGrowthCycle,
      growthPhase: growthPhase,
      soilType: soilType,
      wateringsSinceLastFeed: wateringsSinceLastFeed,
      currentTempCelsius:
          liveWeather?.todayMaxTemp ??
          MediterraneanClimateHelper.currentMaxTemp(),
      plantingEnvironment: plantingEnvironment,
      isIndoor: !isOutdoorLocation,
      isDehydrated: needsWater,
      lastFertilized: lastFertilized,
      nextWateringDate: nextWateringDate,
      wateringIntervalDays: effectiveWateringInterval,
      isDormant: isDormant,
      languageCode: effectiveLang,
    );
  }

  /// True αν το φυτό λιπαίνεται ενεργά αυτή την εποχή (όχι σε λήθαργο/χειμερινή παύση)
  bool get isFertilizableThisSeason =>
      isSmartMode && evaluateFertilizer().isSeasonallyActive;

  /// Εκτιμώμενη ημερομηνία επόμενης λίπανσης (null αν είναι εκτός εποχής)
  DateTime? get nextFertilizationDate =>
      isSmartMode ? evaluateFertilizer().estimatedNextDate : null;

  /// Υπολειπόμενες ημέρες έως την επόμενη λίπανση (null αν είναι εκτός εποχής)
  int? get daysUntilFertilization {
    final nextDate = nextFertilizationDate;
    if (nextDate == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = nextDate.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Ημερομηνία επόμενου ποτίσματος (κανονικοποιημένη στην αρχή της ημέρας)
  DateTime get nextWateringDate {
    final raw = lastWatered.add(Duration(days: effectiveWateringInterval));
    return DateTime(raw.year, raw.month, raw.day);
  }

  /// Υπολειπόμενες ημερολογιακές ημέρες (0 = σήμερα ή εκπρόθεσμο)
  int get daysUntilWatering {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final difference = nextWateringDate.difference(today).inDays;
    return difference < 0 ? 0 : difference;
  }

  /// True όταν απομένουν 0 μέρες (σήμερα) ή λιγότερες (εκπρόθεσμο)
  bool get needsWater => daysUntilWatering <= 0;

  double get hydrationLevel {
    if (needsWater) return 0.0;
    final totalDays = effectiveWateringInterval;
    if (totalDays <= 0) return 0.0;

    final ratio = daysUntilWatering / totalDays;
    return ratio.clamp(0.0, 1.0);
  }

  String localizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return name;

    switch (id) {
      case '1':
        return l10n.plantHelichrysum;
      case '2':
        return l10n.plantBlackPine;
      default:
        return name;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'species': species,
      'wateringIntervalDays': wateringIntervalDays,
      'lastWatered': lastWatered.toIso8601String(),
      'imageUrl': imageUrl,
      'wateringHistory': wateringHistory
          .map((d) => d.toIso8601String())
          .toList(),
      'location': location.name,
      'isSmartMode': isSmartMode,
      'plantType': plantType,
      'growthCycle': growthCycle,
      'growthPhase': growthPhase,
      'plantingEnvironment': plantingEnvironment,
      'potType': potType,
      'soilType': soilType,
      'potVolumeLiters': potVolumeLiters,
      'rootDepthMeters': rootDepthMeters,
      'hasMulch': hasMulch,
      'isSheltered': isSheltered,
      'isDormant': isDormant,
      'wateringsSinceLastFeed': wateringsSinceLastFeed,
      'lastFertilized': lastFertilized?.toIso8601String(),
    };
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.parse(raw);
    return DateTime.now();
  }

  factory Plant.fromMap(Map<String, dynamic> map, {String? documentId}) {
    PlantLocation parsedLocation = PlantLocation.balconySouth;
    if (map['location'] != null) {
      parsedLocation = PlantLocation.values.firstWhere(
        (loc) => loc.name == map['location'],
        orElse: () => PlantLocation.balconySouth,
      );
    }

    return Plant(
      id: (map['id'] as String?) ?? documentId ?? '',
      name: (map['name'] as String?) ?? '',
      species: (map['species'] as String?) ?? '',
      wateringIntervalDays: (map['wateringIntervalDays'] as num?)?.toInt() ?? 7,
      lastWatered: _parseDate(map['lastWatered']),
      imageUrl: map['imageUrl'] as String?,
      wateringHistory: map['wateringHistory'] != null
          ? (map['wateringHistory'] as List<dynamic>).map(_parseDate).toList()
          : [],
      location: parsedLocation,
      isSmartMode: (map['isSmartMode'] as bool?) ?? false,
      plantType: (map['plantType'] as String?) ?? 'standard_houseplant',
      growthCycle: (map['growthCycle'] as String?) ?? 'auto',
      growthPhase: (map['growthPhase'] as String?) ?? 'auto',
      plantingEnvironment: (map['plantingEnvironment'] as String?) ?? 'pot',
      potType: (map['potType'] as String?) ?? 'plastic',
      soilType: (map['soilType'] as String?) ?? 'balanced_potting',
      potVolumeLiters: (map['potVolumeLiters'] as num?)?.toDouble() ?? 4.0,
      rootDepthMeters: (map['rootDepthMeters'] as num?)?.toDouble() ?? 0.40,
      hasMulch: (map['hasMulch'] as bool?) ?? false,
      isSheltered: (map['isSheltered'] as bool?) ?? false,
      isDormant: (map['isDormant'] as bool?) ?? false,
      wateringsSinceLastFeed:
          (map['wateringsSinceLastFeed'] as num?)?.toInt() ?? 0,
      lastFertilized: map['lastFertilized'] != null
          ? _parseDate(map['lastFertilized'])
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory Plant.fromJson(String source) =>
      Plant.fromMap(json.decode(source) as Map<String, dynamic>);
}
