import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class SmartPlantPreset {
  final String plantType;
  final String soilType;
  final int suggestedBaseInterval;
  final bool isDormantNow;

  const SmartPlantPreset({
    required this.plantType,
    required this.soilType,
    required this.suggestedBaseInterval,
    this.isDormantNow = false,
  });
}

class BotanicalLookupService {
  static final Dio _gbifDio = Dio(
    BaseOptions(
      baseUrl: 'https://api.gbif.org/v1',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  // In-memory cache για να μην ξαναγίνονται κλήσεις για το ίδιο query
  static final Map<String, List<String>> _apiCache = {};

  // Πολυγλωσσικό τοπικό λεξικό (EL, EN, FR, DE, IT, ES κοινά ονόματα - 0ms)
  static final Map<String, List<String>> _localDictionary = {
    // Ελληνικά
    'ποθος': ['Epipremnum aureum', 'Scindapsus pictus'],
    'μονστερα': ['Monstera deliciosa', 'Monstera adansonii'],
    'ελιχρυσος': ['Helichrysum italicum', 'Helichrysum stoechas'],
    'μαυρη πευκη': ['Pinus thunbergii'],
    'πευκο': ['Pinus pinaster', 'Pinus halepensis', 'Pinus thunbergii'],
    'κρινακι της θαλασσας': ['Pancratium maritimum'],
    'κρινος της θαλασσας': ['Pancratium maritimum'],
    'ασκελετουρα': ['Drimia maritima'],
    'πλουμερια': ['Plumeria rubra'],
    'φραντζιπανι': ['Plumeria rubra'],
    'αβοκαντο': ['Persea americana'],
    'καφεοδεντρο': ['Coffea arabica'],
    'καφες': ['Coffea arabica'],
    'παιωνια': ['Paeonia suffruticosa'],
    'στεφανωτη': ['Stephanotis floribunda'],
    'κυκλαμινο': ['Cyclamen persicum'],
    'νεραγκουλα': ['Ranunculus asiaticus'],
    'ανεμωνη': ['Anemone coronaria'],
    'ναρκισσος': ['Narcissus tazetta'],
    'σαλεπι': ['Himantoglossum robertianum'],
    'ανθρωπακι': ['Orchis italica'],
    'αζαλεα': ['Rhododendron simsii'],
    'λεβαντα': ['Lavandula angustifolia', 'Lavandula stoechas'],
    'δεντρολιβανο': ['Salvia rosmarinus'],
    'βασιλικος': ['Ocimum basilicum'],
    'αλοη': ['Aloe vera'],
    'σανσεβιερια': ['Dracaena trifasciata'],
    'ζαμιοκουλκας': ['Zamioculcas zamiifolia'],
    'ζαμια': ['Zamioculcas zamiifolia'],
    'σπαθιφυλλο': ['Spathiphyllum wallisii'],
    'φικος': ['Ficus benjamina', 'Ficus lyrata', 'Ficus elastica'],
    'καλαθεα': ['Goeppertia'],
    'ορχιδεα': ['Phalaenopsis'],
    'λεμονια': ['Citrus limon'],
    'φιστικια': ['Pistacia vera'],
    'πλατανος': ['Platanus orientalis'],
    'γαρδενια': ['Gardenia jasminoides'],
    'ιβισκος': ['Hibiscus rosa-sinensis'],
    'βουκαμβιλια': ['Bougainvillea spectabilis'],
    'γιασεμι': ['Jasminum officinale', 'Trachelospermum jasminoides'],

    // English / International
    'pothos': ['Epipremnum aureum', 'Scindapsus pictus'],
    'monstera': ['Monstera deliciosa', 'Monstera adansonii'],
    'swiss cheese plant': ['Monstera deliciosa'],
    'snake plant': ['Dracaena trifasciata'],
    'zz plant': ['Zamioculcas zamiifolia'],
    'peace lily': ['Spathiphyllum wallisii'],
    'fiddle leaf fig': ['Ficus lyrata'],
    'rubber plant': ['Ficus elastica'],
    'orchid': ['Phalaenopsis'],
    'lavender': ['Lavandula angustifolia'],
    'rosemary': ['Salvia rosmarinus'],
    'basil': ['Ocimum basilicum'],
    'lemon tree': ['Citrus limon'],
    'olive tree': ['Olea europaea'],
    'bougainvillea': ['Bougainvillea spectabilis'],
    'jasmine': ['Jasminum officinale'],
    'hibiscus': ['Hibiscus rosa-sinensis'],
    'cyclamen': ['Cyclamen persicum'],
    'avocado': ['Persea americana'],
    'coffee plant': ['Coffea arabica'],

    // Français (FR)
    'lavande': ['Lavandula angustifolia'],
    'romarin': ['Salvia rosmarinus'],
    'basilic': ['Ocimum basilicum'],
    'citronnier': ['Citrus limon'],
    'olivier': ['Olea europaea'],
    'orchidee': ['Phalaenopsis'],
    'fleur de lune': ['Spathiphyllum wallisii'],
    'langue de belle-mere': ['Dracaena trifasciata'],
    'caoutchouc': ['Ficus elastica'],
    'jasmin': ['Jasminum officinale'],
    'bougainvillier': ['Bougainvillea spectabilis'],

    // Deutsch (DE)
    'efeutute': ['Epipremnum aureum'],
    'fensterblatt': ['Monstera deliciosa'],
    'bogenhanf': ['Dracaena trifasciata'],
    'glucksfeder': ['Zamioculcas zamiifolia'],
    'einblatt': ['Spathiphyllum wallisii'],
    'geigenfeige': ['Ficus lyrata'],
    'gummibaum': ['Ficus elastica'],
    'lavendel': ['Lavandula angustifolia'],
    'rosmarin': ['Salvia rosmarinus'],
    'basilikum': ['Ocimum basilicum'],
    'zitronenbaum': ['Citrus limon'],
    'olivenbaum': ['Olea europaea'],

    // Italiano (IT)
    'lavanda': ['Lavandula angustifolia'],
    'rosmarino': ['Salvia rosmarinus'],
    'basilico': ['Ocimum basilicum'],
    'limone': ['Citrus limon'],
    'ulivo': ['Olea europaea'],
    'orchidea': ['Phalaenopsis'],
    'spatifillo': ['Spathiphyllum wallisii'],
    'lingua di suocera': ['Dracaena trifasciata'],
    'gelsomino': ['Jasminum officinale'],
    'ciclamino': ['Cyclamen persicum'],

    // Español (ES)
    'poto': ['Epipremnum aureum'],
    'costilla de adan': ['Monstera deliciosa'],
    'lengua de suegra': ['Dracaena trifasciata'],
    'espatifilo': ['Spathiphyllum wallisii'],
    'albahaca': ['Ocimum basilicum'],
    'romero': ['Salvia rosmarinus'],
    'limonero': ['Citrus limon'],
    'olivo': ['Olea europaea'],
    'orquidea': ['Phalaenopsis'],
    'jazmin': ['Jasminum officinale'],
    'buganvilla': ['Bougainvillea spectabilis'],
  };

  static String _normalize(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll('ά', 'α')
        .replaceAll('έ', 'ε')
        .replaceAll('ή', 'η')
        .replaceAll('ί', 'ι')
        .replaceAll('ό', 'ο')
        .replaceAll('ύ', 'υ')
        .replaceAll('ώ', 'ω')
        .replaceAll('ϊ', 'ι')
        .replaceAll('ϋ', 'υ')
        .replaceAll('ΐ', 'ι')
        .replaceAll('ΰ', 'υ')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('á', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  /// 1. Άμεση αναζήτηση στο τοπικό λεξικό (Offline)
  static List<String> searchLocal(String query) {
    final clean = _normalize(query);
    if (clean.length < 3) return [];

    if (_localDictionary.containsKey(clean)) {
      return _localDictionary[clean]!;
    }

    final matches = <String>{};
    for (final entry in _localDictionary.entries) {
      if (clean.contains(entry.key) || entry.key.startsWith(clean)) {
        matches.addAll(entry.value);
      }
    }
    return matches.toList();
  }

  /// 2. Online αναζήτηση από το πεδίο "Κοινό Όνομα" (Υποστηρίζει όλες τις γλώσσες μέσω GBIF + Wikipedia)
  static Future<List<String>> searchOnline(
    String query, {
    String languageCode = 'en',
  }) async {
    final clean = query.trim();
    if (clean.length < 3) return [];

    final cacheKey = 'common_${languageCode}_${clean.toLowerCase()}';
    if (_apiCache.containsKey(cacheKey) && _apiCache[cacheKey]!.isNotEmpty) {
      return _apiCache[cacheKey]!;
    }

    final results = <String>{};

    // Α. Αναζήτηση στο GBIF (Vernacular names + Scientific names)
    try {
      final gbifResponse = await _gbifDio.get(
        '/species/search',
        queryParameters: {
          'q': clean,
          'highertaxon_key': 6, // 6 = Βασίλειο Plantae (Φυτά)
          'status': 'ACCEPTED',
          'limit': 6,
        },
      );

      final data = gbifResponse.data as Map<String, dynamic>;
      final list = data['results'] as List<dynamic>? ?? [];

      for (final item in list) {
        final map = item as Map<String, dynamic>;
        final canonical = map['canonicalName'] as String?;
        if (canonical != null && canonical.isNotEmpty) {
          results.add(canonical);
        }
      }
    } catch (_) {}

    // Β. Αν το GBIF δεν έδωσε αποτελέσματα και η γλώσσα δεν είναι Αγγλικά,
    // ψάχνουμε στην τοπική Wikipedia (el, fr, de, it, es) -> Αγγλικός τίτλος -> Επαλήθευση στο GBIF
    if (results.isEmpty && languageCode != 'en') {
      try {
        final wikiDio = Dio(
          BaseOptions(
            baseUrl: 'https://$languageCode.wikipedia.org/w',
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
            headers: {'User-Agent': 'PlantTrackerApp/1.2'},
          ),
        );

        final wikiResponse = await wikiDio.get(
          '/api.php',
          queryParameters: {
            'action': 'query',
            'generator': 'search',
            'gsrsearch': clean,
            'gsrlimit': 3,
            'prop': 'langlinks',
            'lllang': 'en',
            'format': 'json',
          },
        );

        final wikiData = wikiResponse.data as Map<String, dynamic>;
        final pages =
            (wikiData['query'] as Map<String, dynamic>?)?['pages']
                as Map<String, dynamic>?;

        if (pages != null) {
          for (final page in pages.values) {
            final pageMap = page as Map<String, dynamic>;
            final langlinks = pageMap['langlinks'] as List<dynamic>?;
            if (langlinks != null && langlinks.isNotEmpty) {
              final enTitle =
                  (langlinks.first as Map<String, dynamic>)['*'] as String?;
              if (enTitle != null && enTitle.isNotEmpty) {
                final verified = await _verifyPlantInGbif(enTitle);
                if (verified != null) {
                  results.add(verified);
                }
              }
            }
          }
        }
      } catch (_) {}
    }

    final finalList = results.take(4).toList();
    if (finalList.isNotEmpty) {
      _apiCache[cacheKey] = finalList;
    }
    return finalList;
  }

  /// 3. Prefix Autocomplete καθώς πληκτρολογείς λατινικά στο πεδίο του Είδους (π.χ. "Pinus ")
  static Future<List<String>> suggestScientificPrefix(String rawInput) async {
    final clean = rawInput.trim();
    if (clean.length < 3) return [];

    final lowerClean = clean.toLowerCase();

    final localGenusMatches = <String>{};
    for (final list in _localDictionary.values) {
      for (final scientific in list) {
        if (scientific.toLowerCase().startsWith(lowerClean)) {
          localGenusMatches.add(scientific);
        }
      }
    }

    final cacheKey = 'prefix_$lowerClean';
    if (_apiCache.containsKey(cacheKey) && _apiCache[cacheKey]!.isNotEmpty) {
      return {...localGenusMatches, ..._apiCache[cacheKey]!}.take(5).toList();
    }

    try {
      final response = await _gbifDio.get(
        '/species/suggest',
        queryParameters: {'q': clean, 'limit': 20},
      );

      final data = response.data as List<dynamic>;
      final results = <String>{...localGenusMatches};

      for (final item in data) {
        final map = item as Map<String, dynamic>;
        final kingdom = map['kingdom']?.toString().toLowerCase();
        final rank = map['rank']?.toString().toUpperCase();
        final rawName = (map['canonicalName'] ?? map['scientificName'])
            ?.toString();

        if (kingdom == 'plantae' &&
            rank == 'SPECIES' &&
            rawName != null &&
            rawName.toLowerCase().startsWith(lowerClean)) {
          final parts = rawName.trim().split(RegExp(r'\s+'));
          if (parts.length >= 2) {
            results.add('${parts[0]} ${parts[1]}');
          }
        }
      }

      final finalList = results.take(6).toList();
      if (finalList.isNotEmpty) {
        _apiCache[cacheKey] = finalList;
      }
      return finalList;
    } catch (e) {
      debugPrint('GBIF lookup error: $e');
      return localGenusMatches.take(5).toList();
    }
  }

  /// 4. Αυτόματες προεπιλογές παραμέτρων Smart Engine βάσει επιστημονικού ονόματος
  static SmartPlantPreset? inferSmartDefaults(String species) {
    final s = species.trim().toLowerCase();
    if (s.isEmpty) return null;

    final month = DateTime.now().month;
    final isSummer = month >= 6 && month <= 9;

    // Επίγειες & επιφυτικές ορχιδέες
    if (RegExp(
      r'\b(orchis|himantoglossum|ophrys|serapias|anacamptis|phalaenopsis|dendrobium|cattleya)\b',
    ).hasMatch(s)) {
      final isTerrestrialMed = RegExp(
        r'\b(orchis|himantoglossum|ophrys|serapias|anacamptis)\b',
      ).hasMatch(s);
      return SmartPlantPreset(
        plantType: 'flowering_bulb',
        soilType: 'bark_orchid',
        suggestedBaseInterval: 7,
        isDormantNow: isTerrestrialMed && isSummer,
      );
    }

    // Μεσογειακοί βολβοί & γεώφυτα με θερινό λήθαργο
    if (RegExp(
      r'\b(pancratium|drimia|urginea|amaryllis|narcissus|anemone|cyclamen|ranunculus|freesia|tulipa|hippeastrum)\b',
    ).hasMatch(s)) {
      final hasSummerDormancy = RegExp(
        r'\b(pancratium|drimia|urginea|amaryllis|anemone|cyclamen)\b',
      ).hasMatch(s);
      return SmartPlantPreset(
        plantType: 'flowering_bulb',
        soilType: s.contains('pancratium')
            ? 'sandy_coastal'
            : 'balanced_potting',
        suggestedBaseInterval: 8,
        isDormantNow: hasSummerDormancy && isSummer,
      );
    }

    // Κωνοφόρα, ξυλώδη & Bonsai
    if (RegExp(
      r'\b(pinus|cupressus|juniperus|cedrus|picea|acer|olea|platanus|pistacia|citrus|bougainvillea|paeonia|ficus)\b',
    ).hasMatch(s)) {
      return const SmartPlantPreset(
        plantType: 'woody_bonsai',
        soilType: 'inorganic_succulent',
        suggestedBaseInterval: 6,
      );
    }

    // Παχύφυτα & Κάκτοι
    if (RegExp(
      r'\b(crassula|echeveria|aloe|haworthia|opuntia|sedum|agave|euphorbia|kalanchoe|sempervivum|mammillaria|dracaena|zamioculcas)\b',
    ).hasMatch(s)) {
      return const SmartPlantPreset(
        plantType: 'succulent_cactus',
        soilType: 'inorganic_succulent',
        suggestedBaseInterval: 14,
      );
    }

    // Τροπικά & Φυλλώδη
    if (RegExp(
      r'\b(monstera|epipremnum|scindapsus|philodendron|calathea|goeppertia|maranta|spathiphyllum|anthurium|coffea|plumeria|brighamia|persea|gardenia|rhododendron)\b',
    ).hasMatch(s)) {
      return const SmartPlantPreset(
        plantType: 'foliage_tropical',
        soilType: 'peat_heavy',
        suggestedBaseInterval: 6,
      );
    }

    return null;
  }

  /// Βοηθητική μέθοδος επαλήθευσης φυτού στο GBIF
  static Future<String?> _verifyPlantInGbif(String name) async {
    try {
      final res = await _gbifDio.get(
        '/species/match',
        queryParameters: {'name': name, 'kingdom': 'Plantae'},
      );
      final data = res.data as Map<String, dynamic>;
      if (data['matchType'] != 'NONE' && data['canonicalName'] != null) {
        return data['canonicalName'] as String;
      }
    } catch (_) {}
    return null;
  }
}
