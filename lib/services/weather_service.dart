// lib/services/weather_service.dart
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/auth_controller.dart';
import '../controllers/plant_controller.dart';

class SavedLocation {
  final String name;
  final double latitude;
  final double longitude;

  const SavedLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory SavedLocation.fromJson(Map<String, dynamic> json) => SavedLocation(
    name: json['name'] as String? ?? 'Athens',
    latitude: (json['latitude'] as num?)?.toDouble() ?? 37.9838,
    longitude: (json['longitude'] as num?)?.toDouble() ?? 23.7275,
  );
}

class DailyForecast {
  final DateTime date;
  final int weatherCode;
  final double tempMax;
  final double tempMin;
  final double precipitationMm;
  final double et0Fao;
  final double daylightHours;

  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.tempMax,
    required this.tempMin,
    required this.precipitationMm,
    required this.et0Fao,
    required this.daylightHours,
  });

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'weatherCode': weatherCode,
    'tempMax': tempMax,
    'tempMin': tempMin,
    'precipitationMm': precipitationMm,
    'et0Fao': et0Fao,
    'daylightHours': daylightHours,
  };

  factory DailyForecast.fromJson(Map<String, dynamic> json) => DailyForecast(
    date: DateTime.parse(json['date'] as String),
    weatherCode: (json['weatherCode'] as num).toInt(),
    tempMax: (json['tempMax'] as num).toDouble(),
    tempMin: (json['tempMin'] as num).toDouble(),
    precipitationMm: (json['precipitationMm'] as num).toDouble(),
    et0Fao: (json['et0Fao'] as num).toDouble(),
    daylightHours: (json['daylightHours'] as num).toDouble(),
  );
}

class WeatherSnapshot {
  final SavedLocation location;
  final double currentTemp;
  final int currentHumidity;
  final double currentWindKmh;
  final int currentWeatherCode;
  final List<DailyForecast> forecast6Days;
  final DateTime fetchedAt;

  const WeatherSnapshot({
    required this.location,
    required this.currentTemp,
    required this.currentHumidity,
    required this.currentWindKmh,
    required this.currentWeatherCode,
    required this.forecast6Days,
    required this.fetchedAt,
  });

  /// Μέσο ET0 των επόμενων 3 ημερών για σταθερό υπολογισμό ποτίσματος
  double get meanEt0 {
    if (forecast6Days.isEmpty) return 3.5;
    final sample = forecast6Days.take(3).toList();
    final sum = sample.fold<double>(0.0, (acc, d) => acc + d.et0Fao);
    return sum / sample.length;
  }

  /// Μέγιστη θερμοκρασία ημέρας (για έλεγχο θερμικού στρες >33°C στη λίπανση)
  double get todayMaxTemp =>
      forecast6Days.isNotEmpty ? forecast6Days.first.tempMax : currentTemp;

  /// Διάρκεια ημέρας σε ώρες
  double get todayDaylightHours =>
      forecast6Days.isNotEmpty ? forecast6Days.first.daylightHours : 12.0;

  /// Συνολική βροχόπτωση σήμερα + αύριο (mm)
  double get upcomingRainMm {
    return forecast6Days
        .take(2)
        .fold<double>(0.0, (acc, d) => acc + d.precipitationMm);
  }

  Map<String, dynamic> toJson() => {
    'location': location.toJson(),
    'currentTemp': currentTemp,
    'currentHumidity': currentHumidity,
    'currentWindKmh': currentWindKmh,
    'currentWeatherCode': currentWeatherCode,
    'forecast6Days': forecast6Days.map((e) => e.toJson()).toList(),
    'fetchedAt': fetchedAt.toIso8601String(),
  };

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) =>
      WeatherSnapshot(
        location: SavedLocation.fromJson(
          json['location'] as Map<String, dynamic>,
        ),
        currentTemp: (json['currentTemp'] as num).toDouble(),
        currentHumidity: (json['currentHumidity'] as num).toInt(),
        currentWindKmh: (json['currentWindKmh'] as num).toDouble(),
        currentWeatherCode: (json['currentWeatherCode'] as num).toInt(),
        forecast6Days: (json['forecast6Days'] as List<dynamic>)
            .map((e) => DailyForecast.fromJson(e as Map<String, dynamic>))
            .toList(),
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      );
}

class WeatherService {
  static const _locKey = 'weather_saved_location';
  static const _cacheKey = 'weather_cached_snapshot';
  static const _cacheTtl = Duration(hours: 2);

  /// In-memory τιμές ώστε να τις διαβάζει σύγχρονα το Plant model
  static WeatherSnapshot? latestSnapshot;

  /// Προ-φόρτωση του τελευταίου αποθηκευμένου καιρού πριν το runApp()
  static Future<void> hydrateFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedRaw = prefs.getString(_cacheKey);
      if (cachedRaw != null) {
        latestSnapshot = WeatherSnapshot.fromJson(
          json.decode(cachedRaw) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
  }

  static SavedLocation defaultLocationFor(String languageCode) {
    return switch (languageCode) {
      'el' => const SavedLocation(
        name: 'Αθήνα',
        latitude: 37.9838,
        longitude: 23.7275,
      ),
      'fr' => const SavedLocation(
        name: 'Paris',
        latitude: 48.8566,
        longitude: 2.3522,
      ),
      'de' => const SavedLocation(
        name: 'Berlin',
        latitude: 52.5200,
        longitude: 13.4050,
      ),
      'it' => const SavedLocation(
        name: 'Roma',
        latitude: 41.9028,
        longitude: 12.4964,
      ),
      'es' => const SavedLocation(
        name: 'Madrid',
        latitude: 40.4168,
        longitude: -3.7038,
      ),
      _ => const SavedLocation(
        name: 'London',
        latitude: 51.5072,
        longitude: -0.1276,
      ),
    };
  }

  static List<SavedLocation> presetCitiesFor(String languageCode) {
    if (languageCode == 'el') {
      return const [
        SavedLocation(name: 'Αθήνα', latitude: 37.9838, longitude: 23.7275),
        SavedLocation(name: 'Ρέθυμνο', latitude: 35.3669, longitude: 24.4823),
        SavedLocation(
          name: 'Θεσσαλονίκη',
          latitude: 40.6401,
          longitude: 22.9444,
        ),
        SavedLocation(name: 'Ηράκλειο', latitude: 35.3387, longitude: 25.1442),
        SavedLocation(name: 'Χανιά', latitude: 35.5138, longitude: 24.0180),
        SavedLocation(name: 'Πάτρα', latitude: 38.2466, longitude: 21.7346),
      ];
    }
    return const [
      SavedLocation(name: 'London', latitude: 51.5072, longitude: -0.1276),
      SavedLocation(name: 'Paris', latitude: 48.8566, longitude: 2.3522),
      SavedLocation(name: 'Berlin', latitude: 52.5200, longitude: 13.4050),
      SavedLocation(name: 'Rome', latitude: 41.9028, longitude: 12.4964),
      SavedLocation(name: 'Madrid', latitude: 40.4168, longitude: -3.7038),
      SavedLocation(name: 'Athens', latitude: 37.9838, longitude: 23.7275),
    ];
  }

  static Future<SavedLocation?> getExplicitSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_locKey);
    if (raw == null) return null;
    try {
      return SavedLocation.fromJson(json.decode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<SavedLocation> getSavedLocation({
    String languageCode = 'en',
  }) async {
    final explicit = await getExplicitSavedLocation();
    return explicit ?? defaultLocationFor(languageCode);
  }

  static Future<void> saveLocation(SavedLocation loc) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_locKey, json.encode(loc.toJson()));
    await prefs.remove(_cacheKey); // Ακύρωση cache ώστε να φέρει νέο καιρό
  }

  /// Αναζήτηση πόλης μέσω Open-Meteo Geocoding API
  static Future<List<SavedLocation>> searchCities(
    String query, {
    String languageCode = 'en',
  }) async {
    final q = query.trim();
    if (q.length < 2) return const [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': q,
      'count': '6',
      'language': languageCode,
      'format': 'json',
    });

    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return const [];
      final data = json.decode(res.body) as Map<String, dynamic>;
      final results = data['results'] as List<dynamic>?;
      if (results == null) return const [];

      return results.map((item) {
        final m = item as Map<String, dynamic>;
        final name = m['name'] as String? ?? '';
        final admin = m['admin1'] as String?;
        final country = m['country'] as String? ?? '';
        final label = [
          name,
          if (admin != null && admin != name) admin,
          country,
        ].where((s) => s.isNotEmpty).join(', ');
        return SavedLocation(
          name: label,
          latitude: (m['latitude'] as num).toDouble(),
          longitude: (m['longitude'] as num).toDouble(),
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Φέρνει τον τρέχοντα καιρό + 6ήμερη πρόγνωση (με 2ωρο cache)
  static Future<WeatherSnapshot?> fetchWeather({
    bool forceRefresh = false,
    String languageCode = 'en',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final loc = await getSavedLocation(languageCode: languageCode);

    final cachedRaw = prefs.getString(_cacheKey);
    if (cachedRaw != null) {
      try {
        final cached = WeatherSnapshot.fromJson(
          json.decode(cachedRaw) as Map<String, dynamic>,
        );
        final isSameLoc =
            (cached.location.latitude - loc.latitude).abs() < 0.01 &&
            (cached.location.longitude - loc.longitude).abs() < 0.01;
        if (isSameLoc) {
          latestSnapshot = cached;
          if (!forceRefresh &&
              DateTime.now().difference(cached.fetchedAt) < _cacheTtl) {
            return cached;
          }
        }
      } catch (_) {}
    }

    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': loc.latitude.toString(),
      'longitude': loc.longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,et0_fao_evapotranspiration,daylight_duration',
      'timezone': 'auto',
      'forecast_days': '6',
    });

    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return latestSnapshot;

      final data = json.decode(res.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>;
      final daily = data['daily'] as Map<String, dynamic>;

      final times = (daily['time'] as List<dynamic>).cast<String>();
      final codes = (daily['weather_code'] as List<dynamic>);
      final maxTemps = (daily['temperature_2m_max'] as List<dynamic>);
      final minTemps = (daily['temperature_2m_min'] as List<dynamic>);
      final precips = (daily['precipitation_sum'] as List<dynamic>);
      final et0s = (daily['et0_fao_evapotranspiration'] as List<dynamic>);
      final daylights = (daily['daylight_duration'] as List<dynamic>);

      final forecasts = <DailyForecast>[];
      for (int i = 0; i < times.length; i++) {
        forecasts.add(
          DailyForecast(
            date: DateTime.parse(times[i]),
            weatherCode: (codes[i] as num).toInt(),
            tempMax: (maxTemps[i] as num).toDouble(),
            tempMin: (minTemps[i] as num).toDouble(),
            precipitationMm: (precips[i] as num?)?.toDouble() ?? 0.0,
            et0Fao: (et0s[i] as num?)?.toDouble() ?? 3.5,
            daylightHours:
                ((daylights[i] as num?)?.toDouble() ?? 43200.0) / 3600.0,
          ),
        );
      }

      final snapshot = WeatherSnapshot(
        location: loc,
        currentTemp: (current['temperature_2m'] as num).toDouble(),
        currentHumidity: (current['relative_humidity_2m'] as num).toInt(),
        currentWindKmh: (current['wind_speed_10m'] as num).toDouble(),
        currentWeatherCode: (current['weather_code'] as num).toInt(),
        forecast6Days: forecasts,
        fetchedAt: DateTime.now(),
      );

      latestSnapshot = snapshot;
      await prefs.setString(_cacheKey, json.encode(snapshot.toJson()));
      return snapshot;
    } catch (_) {
      return latestSnapshot;
    }
  }
}

/// Riverpod Notifier για τον Καιρό (με συγχρονισμό Firestore ανά χρήστη)
class WeatherNotifier extends AsyncNotifier<WeatherSnapshot?> {
  String? get _currentUid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WeatherSnapshot?> build() async {
    final lang = ref.watch(localeProvider).languageCode;
    final authUser = ref.watch(authStateProvider).value;
    final uid = authUser?.uid ?? _currentUid;

    if (uid != null) {
      try {
        final cloudPrefs = await ref
            .read(firestorePlantServiceProvider)
            .fetchUserPreferences(uid);
        final cloudLoc = cloudPrefs.weatherLocation;
        final localLoc = await WeatherService.getExplicitSavedLocation();

        if (cloudLoc != null) {
          final differsFromLocal =
              localLoc == null ||
              (localLoc.latitude - cloudLoc.latitude).abs() >= 0.01 ||
              (localLoc.longitude - cloudLoc.longitude).abs() >= 0.01 ||
              localLoc.name != cloudLoc.name;
          if (differsFromLocal) {
            await WeatherService.saveLocation(cloudLoc);
          }
        } else if (localLoc != null) {
          await ref
              .read(firestorePlantServiceProvider)
              .saveUserPreferences(uid, weatherLocation: localLoc);
        }
      } catch (_) {}
    }

    return WeatherService.fetchWeather(languageCode: lang);
  }

  Future<void> refresh() async {
    final lang = ref.read(localeProvider).languageCode;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => WeatherService.fetchWeather(forceRefresh: true, languageCode: lang),
    );
  }

  Future<void> changeLocation(SavedLocation location) async {
    final lang = ref.read(localeProvider).languageCode;
    await WeatherService.saveLocation(location);

    final uid = _currentUid;
    if (uid != null) {
      try {
        await ref
            .read(firestorePlantServiceProvider)
            .saveUserPreferences(uid, weatherLocation: location);
      } catch (_) {}
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => WeatherService.fetchWeather(forceRefresh: true, languageCode: lang),
    );
  }
}

final weatherProvider =
    AsyncNotifierProvider<WeatherNotifier, WeatherSnapshot?>(
      WeatherNotifier.new,
    );
