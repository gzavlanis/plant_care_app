// lib/services/smart_watering_engine.dart
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';

/// Αποτέλεσμα αξιολόγησης ανάγκης λίπανσης
enum FertilizerStatus {
  recommended,
  notNeededYet,
  windowOpenGarden,
  blockedSeasonalGarden,
  blockedHeatStress,
  blockedColdStress,
  blockedDehydrated,
  blockedDormancy,
  blockedWinterRest,
}

class FertilizerDecision {
  final FertilizerStatus status;
  final bool shouldFertilize;
  final bool isSeasonallyActive;
  final int wateringsRemaining;
  final double dilutionRate;
  final String recommendedNpkType; // 'balanced', 'balanced_or_nitrogen', 'bloom_pk', 'high_potassium', 'none'
  final DateTime? estimatedNextDate;
  final String userMessage;

  const FertilizerDecision({
    required this.status,
    required this.shouldFertilize,
    this.isSeasonallyActive = false,
    required this.wateringsRemaining,
    required this.dilutionRate,
    required this.recommendedNpkType,
    this.estimatedNextDate,
    required this.userMessage,
  });
}

/// Offline κλιματικά δεδομένα αναφοράς (Μεσόγειος / Νότια Ελλάδα) ανά μήνα (1-12)
class MediterraneanClimateHelper {
  // Μέση ημερήσια εξατμισοδιαπνοή αναφοράς ET0 (mm/day)
  static const Map<int, double> monthlyEt0 = {
    1: 1.4,
    2: 1.8,
    3: 2.6,
    4: 3.6,
    5: 4.8,
    6: 6.0,
    7: 6.6,
    8: 6.1,
    9: 4.5,
    10: 3.0,
    11: 1.9,
    12: 1.4,
  };

  // Μέση διάρκεια ημέρας (ώρες φωτοπεριόδου)
  static const Map<int, double> monthlyDayLength = {
    1: 9.8,
    2: 10.7,
    3: 11.9,
    4: 13.2,
    5: 14.3,
    6: 14.8,
    7: 14.5,
    8: 13.6,
    9: 12.4,
    10: 11.2,
    11: 10.1,
    12: 9.5,
  };

  // Μέση ημερήσια μέγιστη θερμοκρασία (°C) για αξιολόγηση θερμικού στρες λίπανσης
  static const Map<int, double> monthlyMaxTempC = {
    1: 13.5,
    2: 14.2,
    3: 16.5,
    4: 20.5,
    5: 25.5,
    6: 30.5,
    7: 33.5,
    8: 33.2,
    9: 29.0,
    10: 23.5,
    11: 18.5,
    12: 14.8,
  };

  static double currentEt0([int? month]) =>
      monthlyEt0[month ?? DateTime.now().month] ?? 3.5;

  static double currentDayLength([int? month]) =>
      monthlyDayLength[month ?? DateTime.now().month] ?? 12.0;

  static double currentMaxTemp([int? month]) =>
      monthlyMaxTempC[month ?? DateTime.now().month] ?? 22.0;
}

class SmartFertilizerEngine {
  static String npkLabel(String npk, String lang) {
    return switch (npk) {
      'high_potassium' => switch (lang) {
        'el' => 'υψηλού Καλίου (K)',
        'fr' => 'riche en Potassium (K)',
        'de' => 'kaliumbetont (K)',
        'it' => 'ricco di Potassio (K)',
        'es' => 'alto en Potasio (K)',
        _ => 'high-Potassium (K)',
      },
      'bloom_pk' => switch (lang) {
        'el' => 'ανθοφορίας (P-K)',
        'fr' => 'floraison (P-K)',
        'de' => 'Blütendünger (P-K)',
        'it' => 'fioritura (P-K)',
        'es' => 'floración (P-K)',
        _ => 'bloom-boosting (P-K)',
      },
      'balanced_or_nitrogen' => switch (lang) {
        'el' => 'ισόρροπο ή ενισχυμένο σε Άζωτο (N)',
        'fr' => 'équilibré ou riche en Azote (N)',
        'de' => 'ausgewogen oder stickstoffbetont (N)',
        'it' => 'bilanciato o ricco di Azoto (N)',
        'es' => 'equilibrado o rico en Nitrógeno (N)',
        _ => 'balanced or Nitrogen-rich (N)',
      },
      _ => switch (lang) {
        'el' => 'ισόρροπο NPK',
        'fr' => 'NPK équilibré',
        'de' => 'ausgewogenes NPK',
        'it' => 'NPK bilanciato',
        'es' => 'NPK equilibrado',
        _ => 'balanced NPK',
      },
    };
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static FertilizerDecision evaluate({
    required String plantType,
    String growthCycle =
        'spring_summer', // 'spring_summer', 'autumn_winter', 'evergreen_indoor'
    String growthPhase =
        'auto', // 'auto', 'vegetative', 'reproductive', 'storage_hardening'
    required String soilType,
    required int wateringsSinceLastFeed,
    required double currentTempCelsius,
    String plantingEnvironment = 'pot', // 'pot' ή 'in_ground'
    bool isIndoor = false,
    bool isDehydrated = false,
    DateTime? lastFertilized,
    DateTime? nextWateringDate,
    int wateringIntervalDays = 7,
    bool isDormant = false,
    int? currentMonth,
    bool? isGreek,
    String? languageCode,
  }) {
    final lang = languageCode ?? ((isGreek ?? false) ? 'el' : 'en');
    final now = DateTime.now();
    final today = _dateOnly(now);
    final month = currentMonth ?? now.month;

    // 1. Αυστηρή διακοπή σε δηλωμένο λήθαργο
    if (isDormant) {
      return FertilizerDecision(
        status: FertilizerStatus.blockedDormancy,
        shouldFertilize: false,
        isSeasonallyActive: false,
        wateringsRemaining: 0,
        dilutionRate: 0.0,
        recommendedNpkType: 'none',
        userMessage: switch (lang) {
          'el' => 'Το φυτό βρίσκεται σε λήθαργο. Η λίπανση αναστέλλεται.',
          'fr' => 'La plante est en dormance. La fertilisation est suspendue.',
          'de' => 'Die Pflanze ist in Ruhephase. Düngung ist pausiert.',
          'it' => 'La pianta è in dormienza. La concimazione è sospesa.',
          'es' => 'La planta está en latencia. El abonado está pausado.',
          _ => 'Plant is dormant. Fertilizing is paused.',
        },
      );
    }

    // 2. Heat Stress Lock (>=33°C — κλείσιμο στομάτων & κίνδυνος ωσμωτικού εγκαύματος)
    if (currentTempCelsius >= 33.0) {
      return FertilizerDecision(
        status: FertilizerStatus.blockedHeatStress,
        shouldFertilize: false,
        isSeasonallyActive: false,
        wateringsRemaining: 0,
        dilutionRate: 0.0,
        recommendedNpkType: 'none',
        userMessage: switch (lang) {
          'el' => 'Υψηλή θερμοκρασία (>33°C). Αποφύγετε τη λίπανση λόγω θερμικού στρες.',
          'fr' => 'Température élevée (>33°C). Évitez de fertiliser en raison du stress thermique.',
          'de' =>
            'Hohe Temperatur (>33°C). Vermeiden Sie Düngung wegen Hitzestress.',
          'it' => 'Temperatura elevata (>33°C). Evita di concimare per stress da calore.',
          'es' => 'Temperatura alta (>33°C). Evita abonar por estrés térmico.',
          _ =>
            'High temperature (>33°C). Avoid fertilizing due to heat stress.',
        },
      );
    }

    // 3. Cold Stress Lock ανά οικο-φυσιολογική ομάδα (μόνο σε εξωτερικό χώρο)
    if (!isIndoor) {
      final double minActiveTempC;
      if (growthCycle == 'autumn_winter') {
        minActiveTempC = 5.0; // Ανθεκτικά χειμερινής βλάστησης γεώφυτα
      } else if (plantType == 'foliage_tropical' || soilType == 'bark_orchid') {
        minActiveTempC = 13.0; // Τροπικά & επίφυτα
      } else if (plantType == 'succulent_cactus') {
        minActiveTempC = 10.0; // Κάκτοι & παχύφυτα
      } else {
        minActiveTempC = 8.0; // Εύκρατα, ξυλώδη & γενικά εξωτερικού χώρου
      }

      if (currentTempCelsius < minActiveTempC) {
        final tempLabel = minActiveTempC.toStringAsFixed(0);
        return FertilizerDecision(
          status: FertilizerStatus.blockedColdStress,
          shouldFertilize: false,
          isSeasonallyActive: false,
          wateringsRemaining: 0,
          dilutionRate: 0.0,
          recommendedNpkType: 'none',
          userMessage: switch (lang) {
            'el' =>
              'Χαμηλή θερμοκρασία (<$tempLabel°C). Αναστέλλεται η ριζική απορρόφηση θρεπτικών.',
            'fr' =>
              'Température basse (<$tempLabel°C). L’absorption racinaire est suspendue.',
            'de' =>
              'Niedrige Temperatur (<$tempLabel°C). Nährstoffaufnahme ist pausiert.',
            'it' =>
              'Temperatura bassa (<$tempLabel°C). L’assorbimento radicale è sospeso.',
            'es' =>
              'Temperatura baja (<$tempLabel°C). Se suspende la absorción radicular.',
            _ =>
              'Low temperature (<$tempLabel°C). Root nutrient uptake is suspended.',
          },
        );
      }
    }

    // 4. Φαινολογικός έλεγχος εποχικότητας
    final isWinter = month == 12 || month == 1 || month == 2;
    final isHighSummer = month >= 6 && month <= 8;

    if (growthCycle == 'autumn_winter') {
      // Γεώφυτα φθινοπωρινής/χειμερινής ανάπτυξης -> θερινός λήθαργος Ιούνιο–Αύγουστο
      if (isHighSummer) {
        return FertilizerDecision(
          status: FertilizerStatus.blockedDormancy,
          shouldFertilize: false,
          isSeasonallyActive: false,
          wateringsRemaining: 0,
          dilutionRate: 0.0,
          recommendedNpkType: 'none',
          userMessage: switch (lang) {
            'el' =>
              'Θερινή περίοδος λήθαργου. Καμία λίπανση μέχρι το φθινόπωρο.',
            'fr' => 'Dormance estivale. Aucun engrais avant l’automne.',
            'de' => 'Sommerruhephase. Keine Düngung bis zum Herbst.',
            'it' => 'Dormienza estiva. Nessun concime fino all’autunno.',
            'es' => 'Latencia estival. Sin abono hasta otoño.',
            _ => 'Summer dormancy period. Pause feeding until autumn.',
          },
        );
      }
    } else if (growthCycle == 'spring_summer') {
      // Φυτά εαρινής/θερινής ανάπτυξης σε εξωτερικό χώρο
      if (!isIndoor && isWinter && plantType != 'foliage_tropical') {
        return FertilizerDecision(
          status: FertilizerStatus.blockedWinterRest,
          shouldFertilize: false,
          isSeasonallyActive: false,
          wateringsRemaining: 0,
          dilutionRate: 0.0,
          recommendedNpkType: 'none',
          userMessage: switch (lang) {
            'el' => 'Χειμερινή περίοδος ανάπαυσης. Δεν συνιστάται λίπανση.',
            'fr' => 'Période de repos hivernal. Fertilisation déconseillée.',
            'de' => 'Winterruhephase. Düngung wird nicht empfohlen.',
            'it' => 'Periodo di riposo invernale. Concimazione sconsigliata.',
            'es' => 'Período de reposo invernal. No se recomienda abonar.',
            _ => 'Winter rest period. Fertilizing is not recommended.',
          },
        );
      }
    }

    // 5. Επίλυση Βιολογικού Σταδίου (growthPhase) & Δυναμικού NPK
    final String resolvedPhase;
    if (growthPhase != 'auto' && growthPhase.isNotEmpty) {
      resolvedPhase = growthPhase;
    } else if (growthCycle == 'autumn_winter') {
      if (month == 1 || month == 2) {
        resolvedPhase = 'reproductive'; // Άνθηση χειμερινών βολβών
      } else if (month >= 3 && month <= 5) {
        resolvedPhase =
            'storage_hardening'; // Μετα-ανθική πλήρωση βολβού/κονδύλου
      } else {
        resolvedPhase = 'vegetative'; // Φθινοπωρινή έκπτυξη φύλλων & ριζών
      }
    } else {
      if ((month >= 5 && month <= 7) &&
          (plantType == 'flowering_bulb' || plantType == 'succulent_cactus')) {
        resolvedPhase = 'reproductive'; // Εαρινή/θερινή ανθοφορία
      } else if (month >= 8 && month <= 10) {
        resolvedPhase =
            'storage_hardening'; // Ξυλοποίηση / αποταμίευση πριν τον χειμώνα
      } else {
        resolvedPhase = 'vegetative';
      }
    }

    final String npk;
    if (resolvedPhase == 'storage_hardening') {
      npk = 'high_potassium';
    } else if (resolvedPhase == 'reproductive') {
      npk = 'bloom_pk';
    } else if (plantType == 'foliage_tropical') {
      npk = 'balanced_or_nitrogen';
    } else {
      npk = 'balanced';
    }

    final npkText = npkLabel(npk, lang);

    // 6. Εξειδίκευση για Ανοιχτό Έδαφος / Κήπο
    if (plantingEnvironment == 'in_ground') {
      final isGrowingSeason = growthCycle == 'autumn_winter'
          ? (month >= 10 || month <= 4)
          : ((month >= 3 && month <= 5) || (month == 9 || month == 10));

      if (!isGrowingSeason) {
        return FertilizerDecision(
          status: FertilizerStatus.blockedSeasonalGarden,
          shouldFertilize: false,
          isSeasonallyActive: false,
          wateringsRemaining: 0,
          dilutionRate: 0.0,
          recommendedNpkType: 'none',
          userMessage: switch (lang) {
            'el' => 'Στο έδαφος δεν συνιστάται λίπανση αυτή την εποχή.',
            'fr' => 'La fertilisation en pleine terre est hors saison.',
            'de' => 'Düngung im Freiland ist außerhalb der Saison.',
            'it' => 'La concimazione in piena terra è fuori stagione.',
            'es' => 'El abonado en suelo está fuera de temporada.',
            _ => 'In-ground fertilizing is off-season right now.',
          },
        );
      }

      const gardenMinDays = 45;
      final daysSinceGardenFeed = lastFertilized != null
          ? today.difference(_dateOnly(lastFertilized)).inDays
          : 999;

      if (daysSinceGardenFeed < gardenMinDays) {
        final nextGardenDate = _dateOnly(lastFertilized!)
            .add(const Duration(days: gardenMinDays));
        final daysLeft = nextGardenDate.difference(today).inDays;
        return FertilizerDecision(
          status: FertilizerStatus.notNeededYet,
          shouldFertilize: false,
          isSeasonallyActive: true,
          wateringsRemaining: 1,
          dilutionRate: 0.0,
          recommendedNpkType: npk,
          estimatedNextDate: nextGardenDate,
          userMessage: switch (lang) {
            'el' =>
              'Επόμενη εποχική λίπανση εδάφους σε $daysLeft ημέρες ($npkText).',
            'fr' =>
              'Prochaine fertilisation au sol dans $daysLeft jours ($npkText).',
            'de' => 'Nächste Bodendüngung in $daysLeft Tagen ($npkText).',
            'it' =>
              'Prossima concimazione del terreno tra $daysLeft giorni ($npkText).',
            'es' => 'Próximo abonado en suelo en $daysLeft días ($npkText).',
            _ => 'Next in-ground soil feeding in $daysLeft days ($npkText).',
          },
        );
      }

      return FertilizerDecision(
        status: FertilizerStatus.windowOpenGarden,
        shouldFertilize: true,
        isSeasonallyActive: true,
        wateringsRemaining: 0,
        dilutionRate: 1.0,
        recommendedNpkType: npk,
        estimatedNextDate: today,
        userMessage: switch (lang) {
          'el' => 'Κατάλληλη εποχή για λίπανση εδάφους ($npkText).',
          'fr' => 'Période idéale pour fertiliser le sol ($npkText).',
          'de' => 'Ideales Zeitfenster für Bodendüngung ($npkText).',
          'it' => 'Periodo ideale per concimare il terreno ($npkText).',
          'es' => 'Momento óptimo para abonar el suelo ($npkText).',
          _ => 'Optimal window for soil feeding ($npkText).',
        },
      );
    }

    // 7. Ροή για Γλάστρα (CEC υποστρώματος + Ελάχιστες ημέρες + Ενυδάτωση)
    int baseRequired = 3;
    if (plantType == 'succulent_cactus' || soilType == 'bark_orchid') {
      baseRequired = 4;
    } else if (plantType == 'foliage_tropical' ||
        plantType == 'flowering_bulb' ||
        growthCycle == 'autumn_winter') {
      baseRequired = 2;
    }

    int soilMod = 0;
    bool isLowCec = false;
    if (soilType == 'inorganic_succulent' || soilType == 'sandy_coastal') {
      soilMod = -1;
      isLowCec = true;
    } else if (soilType == 'bark_orchid') {
      // Τα επίφυτα απαιτούν πολύ αραιή δόση και αρκετά ποτίσματα έκπλυσης
      soilMod = 0;
      isLowCec = true;
    } else if (soilType == 'peat_heavy' || soilType == 'clay_heavy') {
      soilMod = 1;
    }

    final isIndoorWinter =
        isIndoor && isWinter && growthCycle != 'autumn_winter';
    final winterMod = isIndoorWinter ? 2 : 0;

    final target = (baseRequired + soilMod + winterMod).clamp(1, 7);
    final remainingWaterings = (target - wateringsSinceLastFeed).clamp(
      0,
      target,
    );

    final minDays = soilType == 'bark_orchid'
        ? 21
        : (isIndoorWinter ? 28 : (isLowCec ? 10 : 14));
    final daysSinceLastFeed = lastFertilized != null
        ? today.difference(_dateOnly(lastFertilized)).inDays
        : 999;
    final hasEnoughDaysPassed = daysSinceLastFeed >= minDays;

    // Υπολογισμός εκτιμώμενης ημερομηνίας επόμενης λίπανσης
    final safeInterval = wateringIntervalDays.clamp(1, 45);
    final baseNextWater = nextWateringDate != null
        ? (_dateOnly(nextWateringDate).isBefore(today)
              ? today
              : _dateOnly(nextWateringDate))
        : today;

    final DateTime wateringsTargetDate;
    if (remainingWaterings <= 0) {
      wateringsTargetDate = isDehydrated ? baseNextWater : today;
    } else {
      wateringsTargetDate = baseNextWater.add(
        Duration(days: (remainingWaterings - 1) * safeInterval),
      );
    }

    DateTime minDaysTargetDate = today;
    if (lastFertilized != null) {
      final rawMin = _dateOnly(lastFertilized).add(Duration(days: minDays));
      if (rawMin.isAfter(today)) {
        minDaysTargetDate = rawMin;
      }
    }

    final estimatedDate = wateringsTargetDate.isAfter(minDaysTargetDate)
        ? wateringsTargetDate
        : minDaysTargetDate;

    double dilution;
    if (soilType == 'bark_orchid') {
      dilution = 0.25;
    } else if (isIndoorWinter) {
      dilution = 0.25;
    } else if (isLowCec) {
      dilution = 0.35;
    } else if (plantType == 'foliage_tropical') {
      dilution = 0.75;
    } else {
      dilution = 0.5;
    }

    if (remainingWaterings == 0 && hasEnoughDaysPassed) {
      // Ποτέ λίπανση σε αφυδατωμένο υπόστρωμα (shouldFertilize: false μέχρι να ποτιστεί)
      if (isDehydrated) {
        return FertilizerDecision(
          status: FertilizerStatus.blockedDehydrated,
          shouldFertilize: false,
          isSeasonallyActive: true,
          wateringsRemaining: 0,
          dilutionRate: dilution,
          recommendedNpkType: npk,
          estimatedNextDate: estimatedDate,
          userMessage: switch (lang) {
            'el' =>
              'Έτοιμο για λίπανση ($npkText, ${dilution}x) — ποτίστε πρώτα για προστασία των ριζών.',
            'fr' =>
              'Prêt pour l’engrais ($npkText, ${dilution}x) — arrosez d’abord pour protéger les racines.',
            'de' =>
              'Bereit zum Düngen ($npkText, ${dilution}x) — zuerst wässern, um Wurzeln zu schützen.',
            'it' =>
              'Pronto per il concime ($npkText, ${dilution}x) — irriga prima per proteggere le radici.',
            'es' =>
              'Listo para abonar ($npkText, ${dilution}x) — riega primero para proteger las raíces.',
            _ =>
              'Ready for feeding ($npkText, ${dilution}x) — water first to protect dry roots.',
          },
        );
      }

      return FertilizerDecision(
        status: FertilizerStatus.recommended,
        shouldFertilize: true,
        isSeasonallyActive: true,
        wateringsRemaining: 0,
        dilutionRate: dilution,
        recommendedNpkType: npk,
        estimatedNextDate: today,
        userMessage: switch (lang) {
          'el' =>
            'Ώρα για λίπανση! Χρησιμοποιήστε λίπασμα $npkText σε αραίωση ${dilution}x.',
          'fr' =>
            'Il est temps de fertiliser ! Utilisez un engrais $npkText dilué à ${dilution}x.',
          'de' =>
            'Zeit zum Düngen! Verwenden Sie Dünger ($npkText) in ${dilution}x Verdünnung.',
          'it' =>
            'È ora di concimare! Usa un concime $npkText diluito a ${dilution}x.',
          'es' =>
            '¡Hora de abonar! Usa fertilizante $npkText diluido a ${dilution}x.',
          _ =>
            'Time to fertilize! Use $npkText fertilizer at ${dilution}x dilution.',
        },
      );
    } else {
      final daysLeft = (minDays - daysSinceLastFeed).clamp(0, minDays);
      return FertilizerDecision(
        status: FertilizerStatus.notNeededYet,
        shouldFertilize: false,
        isSeasonallyActive: true,
        wateringsRemaining: remainingWaterings > 0 ? remainingWaterings : 1,
        dilutionRate: 0.0,
        recommendedNpkType: npk,
        estimatedNextDate: estimatedDate,
        userMessage: remainingWaterings > 0
            ? switch (lang) {
                'el' =>
                  'Επόμενη λίπανση σε $remainingWaterings ${remainingWaterings == 1 ? "πότισμα" : "ποτίσματα"} ($npkText).',
                'fr' =>
                  'Prochaine fertilisation dans $remainingWaterings ${remainingWaterings == 1 ? "arrosage" : "arrosages"} ($npkText).',
                'de' =>
                  'Nächste Düngung in $remainingWaterings ${remainingWaterings == 1 ? "Bewässerung" : "Bewässerungen"} ($npkText).',
                'it' =>
                  'Prossima concimazione tra $remainingWaterings ${remainingWaterings == 1 ? "annaffiatura" : "annaffiature"} ($npkText).',
                'es' =>
                  'Próximo abonado en $remainingWaterings ${remainingWaterings == 1 ? "riego" : "riegos"} ($npkText).',
                _ =>
                  'Next feeding in $remainingWaterings ${remainingWaterings == 1 ? "watering" : "waterings"} ($npkText).',
              }
            : switch (lang) {
                'el' =>
                  'Αναμονή $daysLeft ημερών για αποφυγή συσσώρευσης αλάτων.',
                'fr' =>
                  'Attendez encore $daysLeft jours pour éviter l’excès de sels.',
                'de' =>
                  'Noch $daysLeft Tage warten, um Salzablagerungen zu vermeiden.',
                'it' =>
                  'Attendi ancora $daysLeft giorni per evitare accumulo di sali.',
                'es' =>
                  'Espera $daysLeft días más para evitar acumulación de sales.',
                _ => 'Wait $daysLeft more days to prevent salt buildup.',
              },
      );
    }
  }
}

class SmartWateringEngine {
  static const double intercept = 0.133298;

  static const Map<String, double> numMeans = {
    'base_interval': 7.879627,
    'mean_et0': 3.779597,
    'pot_volume_liters': 6.110597,
    'root_depth_meters': 0.163805,
    'day_length_hours': 12.474214,
    'has_mulch': 0.192919,
    'heat_x_terracotta': 0.591562,
    'volume_x_peat': 1.512885,
    'succulent_x_shade': 0.061333,
    'ground_x_clay': 0.081405,
  };

  static const Map<String, double> numScales = {
    'base_interval': 3.246861,
    'mean_et0': 1.468088,
    'pot_volume_liters': 6.074466,
    'root_depth_meters': 0.261210,
    'day_length_hours': 1.640749,
    'has_mulch': 0.394590,
    'heat_x_terracotta': 1.490862,
    'volume_x_peat': 4.016940,
    'succulent_x_shade': 0.239939,
    'ground_x_clay': 0.273456,
  };

  static const Map<String, double> weights = {
    'base_interval': -0.052725,
    'mean_et0': -0.028391,
    'pot_volume_liters': -0.013669,
    'root_depth_meters': -0.033927,
    'day_length_hours': 0.013079,
    'has_mulch': -0.006742,
    'heat_x_terracotta': -0.214026,
    'volume_x_peat': 0.710479,
    'succulent_x_shade': 0.429113,
    'ground_x_clay': 0.013516,
    'plant_type_foliage_tropical': 0.012333,
    'plant_type_standard_houseplant': 0.027913,
    'plant_type_succulent_cactus': 0.041890,
    'plant_type_woody_bonsai': 0.001719,
    'planting_environment_pot': -0.024158,
    'pot_type_glazed_ceramic': -0.020689,
    'pot_type_none_ground': 0.155332,
    'pot_type_plastic': -0.028256,
    'pot_type_terracotta': 0.352714,
    'soil_type_balanced_potting': 0.182614,
    'soil_type_bark_orchid': 0.190078,
    'soil_type_clay_heavy': 0.014374,
    'soil_type_inorganic_succulent': 0.187331,
    'soil_type_peat_heavy': -0.584182,
    'soil_type_rocky_chalky': 0.040661,
    'soil_type_sandy_coastal': -0.027102,
    'location_type_indoor_low_light': 0.000852,
    'location_type_outdoor_shade': -0.019043,
    'location_type_outdoor_sun': 0.012564,
  };

  static double predictResidual({
    required double baseInterval,
    required double meanEt0,
    required double potVolumeLiters,
    required double rootDepthMeters,
    required double dayLengthHours,
    required bool hasMulch,
    required String plantingEnvironment,
    required String plantType,
    required String potType,
    required String soilType,
    required String locationType,
  }) {
    double delta = intercept;

    final isPot = plantingEnvironment == 'pot';
    final heatXTerracotta = (isPot && potType == 'terracotta') ? meanEt0 : 0.0;
    final volumeXPeat = (isPot && soilType == 'peat_heavy')
        ? potVolumeLiters
        : 0.0;
    final isShady =
        locationType == 'outdoor_shade' || locationType == 'indoor_low_light';
    final succulentXShade = (plantType == 'succulent_cactus' && isShady)
        ? 1.0
        : 0.0;
    final groundXClay = (!isPot && soilType == 'clay_heavy') ? 1.0 : 0.0;

    final rawNums = <String, double>{
      'base_interval': baseInterval,
      'mean_et0': meanEt0,
      'pot_volume_liters': isPot ? potVolumeLiters : 0.0,
      'root_depth_meters': isPot ? 0.0 : rootDepthMeters,
      'day_length_hours': dayLengthHours,
      'has_mulch': hasMulch ? 1.0 : 0.0,
      'heat_x_terracotta': heatXTerracotta,
      'volume_x_peat': volumeXPeat,
      'succulent_x_shade': succulentXShade,
      'ground_x_clay': groundXClay,
    };

    rawNums.forEach((key, val) {
      final mean = numMeans[key] ?? 0.0;
      final scale = numScales[key] ?? 1.0;
      delta += ((val - mean) / scale) * (weights[key] ?? 0.0);
    });

    delta += weights['plant_type_$plantType'] ?? 0.0;
    delta += weights['planting_environment_$plantingEnvironment'] ?? 0.0;
    delta += weights['pot_type_$potType'] ?? 0.0;
    delta += weights['soil_type_$soilType'] ?? 0.0;
    delta += weights['location_type_$locationType'] ?? 0.0;

    return delta;
  }

  static int calculateNextIntervalDays({
    required double baseInterval,
    required String plantType,
    String plantingEnvironment = 'pot', // 'pot' ή 'in_ground'
    String potType = 'plastic',
    String soilType = 'balanced_potting',
    String locationType = 'outdoor_sun',
    required double meanEt0,
    double potVolumeLiters = 4.0,
    double rootDepthMeters = 0.40,
    double dayLengthHours = 12.0,
    bool hasMulch = false,
    bool isDormant = false,
  }) {
    if (isDormant) {
      final mult = plantingEnvironment == 'in_ground' ? 4.5 : 3.8;
      return (baseInterval * mult).round().clamp(1, 45);
    }

    // 1. Συντελεστής Καλλιέργειας (Crop Coefficient - Kc)
    double kc = 0.90;
    if (plantType == 'succulent_cactus') {
      kc = 0.35;
    } else if (plantType == 'foliage_tropical') {
      kc = 1.05;
    } else if (plantType == 'flowering_bulb') {
      kc = 0.85;
    } else if (plantType == 'woody_bonsai') {
      kc = 0.75;
    }

    // 2. Τοποθεσία
    double cLoc = 1.0;
    if (locationType == 'outdoor_sun') {
      cLoc = 0.65;
    } else if (locationType == 'outdoor_shade') {
      cLoc = 1.10;
    } else if (locationType == 'indoor_low_light') {
      cLoc = 1.50;
    }

    final effectiveEt0 = math.max(meanEt0, 0.7);
    double baseline;

    if (plantingEnvironment == 'in_ground') {
      // --- FAO-56 Υδρολογικός Υπολογισμός Εδάφους ---
      double taw = 150.0;
      if (soilType == 'sandy_coastal') {
        taw = 80.0;
      } else if (soilType == 'rocky_chalky') {
        taw = 95.0;
      } else if (soilType == 'clay_heavy') {
        taw = 190.0;
      }

      double p = 0.45;
      if (plantType == 'succulent_cactus') {
        p = 0.70;
      } else if (plantType == 'foliage_tropical') {
        p = 0.35;
      } else if (plantType == 'woody_bonsai') {
        p = 0.55;
      }

      final zr = rootDepthMeters > 0.0 ? rootDepthMeters : 0.40;
      final raw = p * taw * zr;
      final mulchFactor = hasMulch ? 0.70 : 1.0;
      final etc = kc * effectiveEt0 * mulchFactor;
      final photoperiodFactor = math
          .pow(dayLengthHours / 12.0, 0.35)
          .toDouble();

      baseline = ((raw / math.max(etc, 0.2)) * cLoc / photoperiodFactor).clamp(
        1.0,
        45.0,
      );
    } else {
      // --- Υδραυλικός Υπολογισμός Γλάστρας / Δοχείου ---
      double cPot = 1.0;
      if (potType == 'terracotta') {
        cPot = 0.72;
      } else if (potType == 'glazed_ceramic') {
        cPot = 1.08;
      } else if (potType == 'fabric') {
        cPot = 0.60;
      }

      double cSoil = 1.0;
      if (soilType == 'inorganic_succulent') {
        cSoil = 0.65;
      } else if (soilType == 'bark_orchid') {
        cSoil = 0.72;
      } else if (soilType == 'peat_heavy') {
        cSoil = 1.35;
      }

      final etc = kc * effectiveEt0;
      final cWeather = 3.0 / etc;
      final photoperiodFactor = math.sqrt(dayLengthHours / 12.0);
      final volumeFactor = math
          .pow(math.max(potVolumeLiters, 0.5) / 4.0, 0.28)
          .toDouble();

      baseline =
          (baseInterval *
                  cPot *
                  cSoil *
                  cLoc *
                  (cWeather / photoperiodFactor) *
                  volumeFactor)
              .clamp(1.0, 45.0);
    }

    // 3. ML Residual Correction
    final residual = predictResidual(
      baseInterval: baseInterval,
      meanEt0: effectiveEt0,
      potVolumeLiters: potVolumeLiters,
      rootDepthMeters: rootDepthMeters,
      dayLengthHours: dayLengthHours,
      hasMulch: hasMulch,
      plantingEnvironment: plantingEnvironment,
      plantType: plantType,
      potType: potType,
      soilType: soilType,
      locationType: locationType,
    );

    return (baseline + residual).round().clamp(1, 45);
  }

  /// Επεξηγηματικό Modal Sheet («Πώς λειτουργεί;»)
  static void showInfoSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(ctx).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.auto_awesome,
                      color: Theme.of(ctx).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.smartInfoTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoPoint(
                ctx,
                icon: Icons.wb_sunny_outlined,
                title: l10n.smartInfoSeasonTitle,
                body: l10n.smartInfoSeasonBody,
              ),
              const SizedBox(height: 14),
              _buildInfoPoint(
                ctx,
                icon: Icons.yard_outlined,
                title: l10n.smartInfoPotTitle,
                body: l10n.smartInfoPotBody,
              ),
              const SizedBox(height: 14),
              _buildInfoPoint(
                ctx,
                icon: Icons.science_outlined,
                title: l10n.smartInfoFertTitle,
                body: l10n.smartInfoFertBody,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.green.shade900.withValues(alpha: 0.25)
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 20,
                      color: isDark
                          ? Colors.green.shade300
                          : Colors.green.shade800,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.smartInfoFooter,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark
                              ? Colors.green.shade200
                              : Colors.green.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.smartInfoGotIt),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildInfoPoint(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
