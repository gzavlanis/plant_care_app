// lib/widgets/daily_care_summary_card.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../main.dart';
import '../models/plant.dart';
import '../screens/plant_detail_screen.dart';
import '../services/weather_service.dart';

class DailyCareSummaryCard extends ConsumerWidget {
  const DailyCareSummaryCard({super.key});

  Future<void> _waterAll(
    BuildContext context,
    WidgetRef ref,
    List<Plant> thirstyPlants,
    AppLocalizations l10n,
  ) async {
    if (thirstyPlants.isEmpty) return;

    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      HapticFeedback.mediumImpact();
    }

    final ids = thirstyPlants.map((p) => p.id).toList();
    final snapshots = await ref
        .read(plantListProvider.notifier)
        .waterMultiplePlants(ids);

    if (!context.mounted || snapshots.isEmpty) return;

    showAppSnackBar(
      l10n.wateredMultipleSuccess(snapshots.length),
      duration: const Duration(seconds: 5),
      action: SnackBarAction(
        label: l10n.undo,
        textColor: Colors.yellowAccent,
        onPressed: () {
          ref.read(plantListProvider.notifier).restorePlantsBatch(snapshots);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider).value;
    final allPlants = ref.watch(plantListProvider);
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final strings = _CareStrings.of(lang);

    final thirstyPlants = allPlants.where((p) => p.needsWater).toList();
    final fertilizerDuePlants = allPlants
        .where(
          (p) =>
              p.isSmartMode &&
              p.evaluateFertilizer(languageCode: lang).shouldFertilize,
        )
        .toList();

    final rainDelayedCount = allPlants
        .where((p) => p.rainwaterOffsetDays > 0)
        .length;
    final smartCount = allPlants.where((p) => p.isSmartMode).length;

    // Επόμενο προγραμματισμένο φυτό (όταν κανένα δεν διψάει σήμερα)
    Plant? nextUpcomingPlant;
    if (thirstyPlants.isEmpty && allPlants.isNotEmpty) {
      final sortedByNext = [...allPlants]
        ..sort((a, b) => a.daysUntilWatering.compareTo(b.daysUntilWatering));
      nextUpcomingPlant = sortedByNext.first;
    }

    // Δυναμικό 1-line insight καιρού
    final IconData weatherInsightIcon;
    final Color weatherInsightColor;
    final String weatherInsightText;

    if (rainDelayedCount > 0) {
      weatherInsightIcon = Icons.umbrella_outlined;
      weatherInsightColor = Colors.lightBlue.shade600;
      weatherInsightText = strings.rainDelayInfo(rainDelayedCount);
    } else if ((weather?.meanEt0 ?? 0) >= 4.5) {
      weatherInsightIcon = Icons.wb_sunny_outlined;
      weatherInsightColor = Colors.amber.shade700;
      weatherInsightText = strings.highEvaporationInfo;
    } else {
      weatherInsightIcon = Icons.auto_awesome;
      weatherInsightColor = primary;
      weatherInsightText = strings.smartActiveInfo(
        smartCount,
        allPlants.length,
      );
    }

    final hasUrgentWater = thirstyPlants.isNotEmpty;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: hasUrgentWater
              ? (isDark ? Colors.orange.shade700 : Colors.orange.shade300)
              : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
          width: hasUrgentWater ? 1.4 : 1.0,
        ),
      ),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 1. Κεφαλίδα κάρτας
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: (hasUrgentWater ? Colors.orange : primary)
                        .withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.task_alt_rounded,
                    size: 18,
                    color: hasUrgentWater
                        ? (isDark
                              ? Colors.orange.shade300
                              : Colors.orange.shade800)
                        : primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    strings.plantsBadge(allPlants.length),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.grey.shade300
                          : Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 2. Γραμμή Ποτίσματος + Κουμπί «Πότισμα όλων»
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: hasUrgentWater
                  ? () => ref
                        .read(plantFilterProvider.notifier)
                        .setFilter(PlantFilter.needsWater)
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: hasUrgentWater
                      ? (isDark
                            ? Colors.orange.shade900.withValues(alpha: 0.24)
                            : Colors.orange.shade50)
                      : (isDark
                            ? Colors.green.shade900.withValues(alpha: 0.20)
                            : Colors.green.shade50),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasUrgentWater
                          ? Icons.water_drop
                          : Icons.check_circle_outline,
                      size: 18,
                      color: hasUrgentWater
                          ? (isDark
                                ? Colors.orange.shade300
                                : Colors.orange.shade800)
                          : (isDark
                                ? Colors.green.shade300
                                : Colors.green.shade700),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasUrgentWater
                                ? l10n.thirstyCountText(thirstyPlants.length)
                                : strings.allHydratedTitle,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: hasUrgentWater
                                  ? (isDark
                                        ? Colors.orange.shade200
                                        : Colors.orange.shade900)
                                  : (isDark
                                        ? Colors.green.shade200
                                        : Colors.green.shade900),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (!hasUrgentWater && nextUpcomingPlant != null)
                            Text(
                              '${nextUpcomingPlant.localizedName(context)} • ${l10n.nextWateringIn(nextUpcomingPlant.daysUntilWatering)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    if (hasUrgentWater) ...[
                      const SizedBox(width: 6),
                      FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () =>
                            _waterAll(context, ref, thirstyPlants, l10n),
                        icon: const Icon(Icons.done_all, size: 15),
                        label: Text(
                          l10n.waterAllBtn(thirstyPlants.length),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // 3. Γραμμή Λίπανσης (NPK)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: fertilizerDuePlants.isNotEmpty
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PlantDetailScreen(
                            plantId: fertilizerDuePlants.first.id,
                          ),
                        ),
                      );
                    }
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: fertilizerDuePlants.isNotEmpty
                      ? (isDark
                            ? Colors.amber.shade900.withValues(alpha: 0.22)
                            : Colors.amber.shade50)
                      : (isDark
                            ? Colors.grey.shade800.withValues(alpha: 0.45)
                            : Colors.grey.shade100),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.science_rounded,
                      size: 17,
                      color: fertilizerDuePlants.isNotEmpty
                          ? (isDark
                                ? Colors.amber.shade300
                                : Colors.amber.shade900)
                          : Colors.grey.shade500,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fertilizerDuePlants.isNotEmpty
                            ? strings.fertilizerDueCount(
                                fertilizerDuePlants.length,
                              )
                            : strings.noFertilizerDue,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: fertilizerDuePlants.isNotEmpty
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: fertilizerDuePlants.isNotEmpty
                              ? (isDark
                                    ? Colors.amber.shade200
                                    : Colors.amber.shade900)
                              : (isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (fertilizerDuePlants.isNotEmpty)
                      Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: isDark
                            ? Colors.amber.shade300
                            : Colors.amber.shade900,
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            // 4. Έξυπνη προσαρμογή καιρού (1-line insight)
            Row(
              children: [
                Icon(weatherInsightIcon, size: 15, color: weatherInsightColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    weatherInsightText,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CareStrings {
  final String lang;
  const _CareStrings(this.lang);

  factory _CareStrings.of(String lang) => _CareStrings(lang);

  String get title => switch (lang) {
    'el' => 'Σημερινή Φροντίδα',
    'fr' => 'Soins du jour',
    'de' => 'Heutige Pflege',
    'it' => 'Cura di oggi',
    'es' => 'Cuidado de hoy',
    _ => 'Today’s Care',
  };

  String plantsBadge(int count) => switch (lang) {
    'el' => '$count φυτά',
    'fr' => '$count plantes',
    'de' => '$count Pflanzen',
    'it' => '$count piante',
    'es' => '$count plantas',
    _ => '$count plants',
  };

  String get allHydratedTitle => switch (lang) {
    'el' => 'Όλα τα φυτά είναι ποτισμένα',
    'fr' => 'Toutes les plantes sont arrosées',
    'de' => 'Alle Pflanzen sind gegossen',
    'it' => 'Tutte le piante sono irrigate',
    'es' => 'Todas las plantas están regadas',
    _ => 'All plants are watered',
  };

  String fertilizerDueCount(int count) => switch (lang) {
    'el' =>
      count == 1
          ? '1 φυτό χρειάζεται λίπανση (NPK)'
          : '$count φυτά χρειάζονται λίπανση (NPK)',
    'fr' =>
      count == 1
          ? '1 plante a besoin d’engrais (NPK)'
          : '$count plantes ont besoin d’engrais (NPK)',
    'de' =>
      count == 1
          ? '1 Pflanze braucht Dünger (NPK)'
          : '$count Pflanzen brauchen Dünger (NPK)',
    'it' =>
      count == 1
          ? '1 pianta richiede concime (NPK)'
          : '$count piante richiedono concime (NPK)',
    'es' =>
      count == 1
          ? '1 planta necesita fertilizante (NPK)'
          : '$count plantas necesitan fertilizante (NPK)',
    _ =>
      count == 1
          ? '1 plant needs fertilizer (NPK)'
          : '$count plants need fertilizer (NPK)',
  };

  String get noFertilizerDue => switch (lang) {
    'el' => 'Δεν απαιτείται λίπανση σήμερα',
    'fr' => 'Aucun engrais requis aujourd’hui',
    'de' => 'Heute keine Düngung nötig',
    'it' => 'Nessun concime richiesto oggi',
    'es' => 'No se requiere fertilizante hoy',
    _ => 'No fertilizer due today',
  };

  String rainDelayInfo(int count) => switch (lang) {
    'el' => 'Βροχή στο 48ωρο • παράταση ποτίσματος σε $count εξωτερικά',
    'fr' => 'Pluie prévue • arrosage reporté pour $count extérieures',
    'de' => 'Regen erwartet • Gießen verschoben für $count Außenpflanzen',
    'it' => 'Pioggia in arrivo • rinvio irrigazione per $count esterne',
    'es' => 'Lluvia prevista • riego pospuesto en $count exteriores',
    _ => 'Rain forecast • watering extended for $count outdoor',
  };

  String get highEvaporationInfo => switch (lang) {
    'el' => 'Αυξημένη εξάτμιση (ET₀) • ταχύτερο στέγνωμα γλαστρών',
    'fr' => 'Forte évaporation (ET₀) • séchage rapide des pots',
    'de' => 'Hohe Verdunstung (ET₀) • Töpfe trocknen schneller',
    'it' => 'Alta evaporazione (ET₀) • vasi si asciugano prima',
    'es' => 'Alta evaporación (ET₀) • macetas se secan más rápido',
    _ => 'High evaporation (ET₀) • pots dry out faster',
  };

  String smartActiveInfo(int smart, int total) => switch (lang) {
    'el' => 'Έξυπνο μοντέλο ενεργό σε $smart από $total φυτά',
    'fr' => 'Modèle intelligent actif sur $smart/$total plantes',
    'de' => 'Smart-Modell aktiv für $smart von $total Pflanzen',
    'it' => 'Modello smart attivo su $smart di $total piante',
    'es' => 'Modelo inteligente activo en $smart de $total plantas',
    _ => 'Smart engine active on $smart of $total plants',
  };
}
