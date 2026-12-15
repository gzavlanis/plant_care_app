// lib/widgets/daily_care_summary_card.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../main.dart';
import '../models/plant.dart';
import '../screens/plant_detail_screen.dart';
import '../services/smart_watering_engine.dart';
import '../services/weather_service.dart';

class _SeasonalFertilizationEntry {
  final Plant plant;
  final FertilizerDecision decision;
  final DateTime nextDate;
  final int daysUntil;

  const _SeasonalFertilizationEntry({
    required this.plant,
    required this.decision,
    required this.nextDate,
    required this.daysUntil,
  });
}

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

  void _showSeasonalFertilizationSheet(
    BuildContext context,
    WidgetRef ref,
    List<_SeasonalFertilizationEntry> entries,
    _CareStrings strings,
    String lang,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.88,
          builder: (_, scrollController) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.deepPurple.withValues(
                        alpha: 0.14,
                      ),
                      child: Icon(
                        Icons.science_rounded,
                        color: Colors.deepPurple.shade400,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.seasonalSheetTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            strings.seasonalActiveSubtitle(entries.length),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final item = entries[index];
                    final isDueNow = item.decision.shouldFertilize;
                    final dateFormatted = DateFormat.MMMd(lang)
                        .format(item.nextDate);
                    final npkText = SmartFertilizerEngine.npkLabel(
                      item.decision.recommendedNpkType,
                      lang,
                    );
                    final whenText = isDueNow
                        ? strings.dueTodayLabel
                        : '${strings.inDays(item.daysUntil)} ($dateFormatted)';

                    return Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isDueNow
                              ? Colors.deepPurple.shade300
                              : (isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade300),
                        ),
                      ),
                      child: ListTile(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  PlantDetailScreen(plantId: item.plant.id),
                            ),
                          );
                        },
                        leading: CircleAvatar(
                          backgroundColor:
                              (isDueNow ? Colors.deepPurple : Colors.teal)
                                  .withValues(alpha: 0.14),
                          child: Icon(
                            Icons.science_rounded,
                            size: 20,
                            color: isDueNow
                                ? Colors.deepPurple.shade400
                                : Colors.teal.shade400,
                          ),
                        ),
                        title: Text(
                          item.plant.localizedName(context),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '$whenText • $npkText${item.decision.dilutionRate > 0 ? ' (${item.decision.dilutionRate}x)' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: isDueNow
                            ? FilledButton.tonal(
                                onPressed: () {
                                  ref
                                      .read(plantListProvider.notifier)
                                      .fertilizePlant(item.plant.id);
                                  Navigator.of(ctx).pop();
                                },
                                child: Text(strings.fertilizeBtn),
                              )
                            : const Icon(Icons.chevron_right, size: 20),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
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

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final thirstyPlants = allPlants.where((p) => p.needsWater).toList();

    // Όλα τα φυτά που λιπαίνονται ενεργά αυτή την εποχή, ταξινομημένα χρονικά
    final seasonalEntries = <_SeasonalFertilizationEntry>[];
    for (final plant in allPlants) {
      if (!plant.isSmartMode) continue;
      final decision = plant.evaluateFertilizer(languageCode: lang);
      if (decision.isSeasonallyActive && decision.estimatedNextDate != null) {
        final nextD = DateTime(
          decision.estimatedNextDate!.year,
          decision.estimatedNextDate!.month,
          decision.estimatedNextDate!.day,
        );
        final diff = nextD.difference(today).inDays;
        seasonalEntries.add(
          _SeasonalFertilizationEntry(
            plant: plant,
            decision: decision,
            nextDate: nextD,
            daysUntil: diff < 0 ? 0 : diff,
          ),
        );
      }
    }
    seasonalEntries.sort((a, b) {
      if (a.decision.shouldFertilize != b.decision.shouldFertilize) {
        return a.decision.shouldFertilize ? -1 : 1;
      }
      return a.daysUntil.compareTo(b.daysUntil);
    });

    final fertilizerDueEntries = seasonalEntries
        .where((e) => e.decision.shouldFertilize)
        .toList();
    final nextSeasonalEntry = seasonalEntries.isNotEmpty
        ? seasonalEntries.first
        : null;

    final rainDelayedCount = allPlants
        .where((p) => p.rainwaterOffsetDays > 0)
        .length;
    final smartCount = allPlants.where((p) => p.isSmartMode).length;

    // Επόμενο προγραμματισμένο φυτό ποτίσματος (όταν κανένα δεν διψάει σήμερα)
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
    final hasFertDue = fertilizerDueEntries.isNotEmpty;
    final hasSeasonalFert = seasonalEntries.isNotEmpty;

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

            // 3. Γραμμή Λίπανσης (Ενεργά εποχής + Επόμενη προγραμματισμένη)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: hasSeasonalFert
                  ? () => _showSeasonalFertilizationSheet(
                      context,
                      ref,
                      seasonalEntries,
                      strings,
                      lang,
                    )
                  : null,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: hasFertDue
                      ? (isDark
                            ? Colors.deepPurple.shade900.withValues(alpha: 0.26)
                            : Colors.deepPurple.shade50)
                      : hasSeasonalFert
                      ? (isDark
                            ? Colors.teal.shade900.withValues(alpha: 0.20)
                            : Colors.teal.shade50)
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
                      color: hasFertDue
                          ? (isDark
                                ? Colors.deepPurple.shade200
                                : Colors.deepPurple.shade700)
                          : hasSeasonalFert
                          ? (isDark
                                ? Colors.teal.shade300
                                : Colors.teal.shade800)
                          : Colors.grey.shade500,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasFertDue
                                ? strings.fertilizerDueCount(
                                    fertilizerDueEntries.length,
                                  )
                                : hasSeasonalFert
                                ? strings.seasonalActiveSummary(
                                    seasonalEntries.length,
                                  )
                                : strings.noFertilizerDue,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: hasSeasonalFert
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: hasFertDue
                                  ? (isDark
                                        ? Colors.deepPurple.shade200
                                        : Colors.deepPurple.shade900)
                                  : hasSeasonalFert
                                  ? (isDark
                                        ? Colors.teal.shade200
                                        : Colors.teal.shade900)
                                  : (isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade700),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (!hasFertDue && nextSeasonalEntry != null)
                            Text(
                              '${nextSeasonalEntry.plant.localizedName(context)} • ${strings.inDays(nextSeasonalEntry.daysUntil)}',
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
                    if (hasSeasonalFert)
                      Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: hasFertDue
                            ? (isDark
                                  ? Colors.deepPurple.shade200
                                  : Colors.deepPurple.shade700)
                            : (isDark
                                  ? Colors.teal.shade300
                                  : Colors.teal.shade800),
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
          ? '1 φυτό χρειάζεται λίπανση σήμερα'
          : '$count φυτά χρειάζονται λίπανση σήμερα',
    'fr' =>
      count == 1
          ? '1 plante a besoin d’engrais aujourd’hui'
          : '$count plantes ont besoin d’engrais aujourd’hui',
    'de' =>
      count == 1
          ? '1 Pflanze braucht heute Dünger'
          : '$count Pflanzen brauchen heute Dünger',
    'it' =>
      count == 1
          ? '1 pianta richiede concime oggi'
          : '$count piante richiedono concime oggi',
    'es' =>
      count == 1
          ? '1 planta necesita abono hoy'
          : '$count plantas necesitan abono hoy',
    _ =>
      count == 1
          ? '1 plant needs fertilizer today'
          : '$count plants need fertilizer today',
  };

  String seasonalActiveSummary(int count) => switch (lang) {
    'el' =>
      count == 1
          ? '1 ενεργό φυτό σε πρόγραμμα λίπανσης'
          : '$count ενεργά φυτά σε πρόγραμμα λίπανσης',
    'fr' =>
      count == 1
          ? '1 plante active en programme d’engrais'
          : '$count plantes actives en programme d’engrais',
    'de' =>
      count == 1
          ? '1 aktive Pflanze im Düngeplan'
          : '$count aktive Pflanzen im Düngeplan',
    'it' =>
      count == 1
          ? '1 pianta attiva nel piano concimi'
          : '$count piante attive nel piano concimi',
    'es' =>
      count == 1
          ? '1 planta activa en plan de abonado'
          : '$count plantas activas en plan de abonado',
    _ =>
      count == 1
          ? '1 active plant on feeding schedule'
          : '$count active plants on feeding schedule',
  };

  String get seasonalSheetTitle => switch (lang) {
    'el' => 'Πρόγραμμα Λίπανσης Εποχής',
    'fr' => 'Calendrier d’engrais de saison',
    'de' => 'Saisonaler Düngeplan',
    'it' => 'Piano concimazione stagionale',
    'es' => 'Plan de abonado de temporada',
    _ => 'Seasonal Feeding Schedule',
  };

  String seasonalActiveSubtitle(int count) => switch (lang) {
    'el' => '$count φυτά σε ενεργή περίοδο θρέψης',
    'fr' => '$count plantes en période active de nutrition',
    'de' => '$count Pflanzen in aktiver Nährstoffphase',
    'it' => '$count piante in fase attiva di nutrizione',
    'es' => '$count plantas en período activo de nutrición',
    _ => '$count plants in active feeding period',
  };

  String get dueTodayLabel => switch (lang) {
    'el' => 'Ώρα για λίπανση σήμερα',
    'fr' => 'À fertiliser aujourd’hui',
    'de' => 'Heute düngen',
    'it' => 'Da concimare oggi',
    'es' => 'Abonar hoy',
    _ => 'Due today',
  };

  String inDays(int days) => switch (lang) {
    'el' =>
      days == 0 ? 'Σήμερα' : (days == 1 ? 'Σε 1 ημέρα' : 'Σε $days ημέρες'),
    'fr' =>
      days == 0
          ? 'Aujourd’hui'
          : (days == 1 ? 'Dans 1 jour' : 'Dans $days jours'),
    'de' => days == 0 ? 'Heute' : (days == 1 ? 'In 1 Tag' : 'In $days Tagen'),
    'it' =>
      days == 0 ? 'Oggi' : (days == 1 ? 'Tra 1 giorno' : 'Tra $days giorni'),
    'es' => days == 0 ? 'Hoy' : (days == 1 ? 'En 1 día' : 'En $days días'),
    _ => days == 0 ? 'Today' : (days == 1 ? 'In 1 day' : 'In $days days'),
  };

  String get fertilizeBtn => switch (lang) {
    'el' => 'Λίπανση',
    'fr' => 'Fertiliser',
    'de' => 'Düngen',
    'it' => 'Concima',
    'es' => 'Abonar',
    _ => 'Fertilize',
  };

  String get noFertilizerDue => switch (lang) {
    'el' => 'Κανένα φυτό σε ενεργή λίπανση αυτή την εποχή',
    'fr' => 'Aucune plante en période d’engrais cette saison',
    'de' => 'Keine Pflanze in aktiver Düngephase',
    'it' => 'Nessuna pianta in fase attiva di concimazione',
    'es' => 'Ninguna planta en período activo de abonado',
    _ => 'No plants in active feeding season right now',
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
