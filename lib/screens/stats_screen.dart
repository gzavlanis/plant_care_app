// lib/screens/stats_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/plant.dart';
import '../services/weather_service.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(weatherProvider);
    final plants = ref.watch(plantListProvider);
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;
    final strings = _StatsFertStrings.of(lang);

    if (plants.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            l10n.statsTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: !isDesktop,
        ),
        body: Center(
          child: Text(
            l10n.noPlantsFound,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    final totalPlants = plants.length;
    final thirstyCount = plants.where((p) => p.needsWater).length;
    final hydratedCount = totalPlants - thirstyCount;

    // Στατιστικά Λίπανσης Εποχής
    int fertDueCount = 0;
    int fertScheduledCount = 0;
    int fertRestingCount = 0;

    for (final plant in plants) {
      if (!plant.isSmartMode) {
        fertRestingCount++;
        continue;
      }
      final decision = plant.evaluateFertilizer(languageCode: lang);
      if (decision.shouldFertilize) {
        fertDueCount++;
      } else if (decision.isSeasonallyActive) {
        fertScheduledCount++;
      } else {
        fertRestingCount++;
      }
    }

    final fertActiveTotal = fertDueCount + fertScheduledCount;

    final avgInterval =
        (plants.fold<int>(0, (sum, p) => sum + p.effectiveWateringInterval) /
                totalPlants)
            .toStringAsFixed(1);
    final daysSuffix = l10n.statsDaysShort;

    final locationCounts = <PlantLocation, int>{};
    for (final loc in PlantLocation.values) {
      locationCounts[loc] = plants.where((p) => p.location == loc).length;
    }

    final hydrationCard = _buildHydrationChartCard(
      context,
      l10n: l10n,
      isDark: isDark,
      hydratedCount: hydratedCount,
      thirstyCount: thirstyCount,
    );

    final fertilizationCard = _buildFertilizationChartCard(
      context,
      strings: strings,
      isDark: isDark,
      dueCount: fertDueCount,
      scheduledCount: fertScheduledCount,
      restingCount: fertRestingCount,
    );

    final locationCard = _buildLocationChartCard(
      context,
      l10n: l10n,
      isDark: isDark,
      locationCounts: locationCounts,
      totalPlants: totalPlants,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.statsTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: !isDesktop,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Metrics Cards (4 κάρτες: 4 σε 1 σειρά σε Desktop, 2x2 σε Mobile)
                if (isDesktop)
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: l10n.statsTotal,
                          value: '$totalPlants',
                          icon: Icons.local_florist,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: l10n.statsThirsty,
                          value: '$thirstyCount',
                          icon: Icons.warning_amber_rounded,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: l10n.statsAvgInterval,
                          value: '$avgInterval $daysSuffix',
                          icon: Icons.repeat,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: strings.metricTitle,
                          value: '$fertActiveTotal/$totalPlants',
                          icon: Icons.science_rounded,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ],
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: l10n.statsTotal,
                          value: '$totalPlants',
                          icon: Icons.local_florist,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: l10n.statsThirsty,
                          value: '$thirstyCount',
                          icon: Icons.warning_amber_rounded,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: l10n.statsAvgInterval,
                          value: '$avgInterval $daysSuffix',
                          icon: Icons.repeat,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricCard(
                          context,
                          title: strings.metricTitle,
                          value: '$fertActiveTotal/$totalPlants',
                          icon: Icons.science_rounded,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),

                // 2. Charts: Πότισμα + Λίπανση δίπλα-δίπλα σε Desktop, και Τοποθεσία από κάτω
                if (isDesktop) ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: hydrationCard),
                        const SizedBox(width: 20),
                        Expanded(child: fertilizationCard),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  locationCard,
                ] else ...[
                  hydrationCard,
                  const SizedBox(height: 16),
                  fertilizationCard,
                  const SizedBox(height: 16),
                  locationCard,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHydrationChartCard(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool isDark,
    required int hydratedCount,
    required int thirstyCount,
  }) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.hydrationState,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 45,
                  sections: [
                    PieChartSectionData(
                      value: hydratedCount.toDouble(),
                      title: hydratedCount > 0 ? '$hydratedCount 🌿' : '',
                      color: const Color(0xFF2E7D32),
                      radius: 42,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    PieChartSectionData(
                      value: thirstyCount.toDouble(),
                      title: thirstyCount > 0 ? '$thirstyCount 💧' : '',
                      color: Colors.orange.shade700,
                      radius: 42,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildLegendItem(const Color(0xFF2E7D32), l10n.filterOk),
                _buildLegendItem(Colors.orange.shade700, l10n.needsWater),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFertilizationChartCard(
    BuildContext context, {
    required _StatsFertStrings strings,
    required bool isDark,
    required int dueCount,
    required int scheduledCount,
    required int restingCount,
  }) {
    final restingColor = isDark ? Colors.grey.shade600 : Colors.grey.shade400;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              strings.chartTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 4,
                  centerSpaceRadius: 45,
                  sections: [
                    PieChartSectionData(
                      value: dueCount.toDouble(),
                      title: dueCount > 0 ? '$dueCount 🧪' : '',
                      color: Colors.deepPurple.shade500,
                      radius: 42,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    PieChartSectionData(
                      value: scheduledCount.toDouble(),
                      title: scheduledCount > 0 ? '$scheduledCount 🌱' : '',
                      color: Colors.teal.shade600,
                      radius: 42,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    PieChartSectionData(
                      value: restingCount.toDouble(),
                      title: restingCount > 0 ? '$restingCount 💤' : '',
                      color: restingColor,
                      radius: 42,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 8,
              children: [
                _buildLegendItem(Colors.deepPurple.shade500, strings.dueLegend),
                _buildLegendItem(Colors.teal.shade600, strings.scheduledLegend),
                _buildLegendItem(restingColor, strings.restingLegend),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationChartCard(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool isDark,
    required Map<PlantLocation, int> locationCounts,
    required int totalPlants,
  }) {
    final primary = Theme.of(context).colorScheme.primary;

    // Ταξινόμηση χώρων κατά πλήθος (πρώτα όσα έχουν φυτά)
    final sortedLocations = [...PlantLocation.values]
      ..sort((a, b) {
        final countA = locationCounts[a] ?? 0;
        final countB = locationCounts[b] ?? 0;
        return countB.compareTo(countA);
      });

    final maxCount = sortedLocations.isNotEmpty
        ? (locationCounts[sortedLocations.first] ?? 1).clamp(1, 9999)
        : 1;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.plantsByLocation,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...sortedLocations.map((loc) {
              final count = locationCounts[loc] ?? 0;
              final ratio = count / maxCount;
              final percentage = totalPlants > 0
                  ? ((count / totalPlants) * 100).round()
                  : 0;
              final hasPlants = count > 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          loc.icon,
                          size: 17,
                          color: hasPlants ? primary : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            loc.localizedLabel(context),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: hasPlants
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: hasPlants ? null : Colors.grey.shade500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasPlants ? '$count ($percentage%)' : '0',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: hasPlants ? primary : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          hasPlants ? primary : Colors.transparent,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _StatsFertStrings {
  final String lang;
  const _StatsFertStrings(this.lang);

  factory _StatsFertStrings.of(String lang) => _StatsFertStrings(lang);

  String get metricTitle => switch (lang) {
    'el' => 'Ενεργά Λίπανσης',
    'fr' => 'Engrais actif',
    'de' => 'Aktive Düngung',
    'it' => 'Concime attivo',
    'es' => 'Abono activo',
    _ => 'Active Feeding',
  };

  String get chartTitle => switch (lang) {
    'el' => 'Κατάσταση Λίπανσης Εποχής',
    'fr' => 'État de fertilisation',
    'de' => 'Saisonaler Dünge-Status',
    'it' => 'Stato concimazione',
    'es' => 'Estado de abonado',
    _ => 'Seasonal Fertilization State',
  };

  String get dueLegend => switch (lang) {
    'el' => 'Ώρα για λίπανση',
    'fr' => 'À fertiliser',
    'de' => 'Düngung fällig',
    'it' => 'Da concimare',
    'es' => 'Abonar hoy',
    _ => 'Due now',
  };

  String get scheduledLegend => switch (lang) {
    'el' => 'Σε πρόγραμμα',
    'fr' => 'Planifiées',
    'de' => 'Geplant',
    'it' => 'Programmate',
    'es' => 'Programadas',
    _ => 'Scheduled',
  };

  String get restingLegend => switch (lang) {
    'el' => 'Ανάπαυση / Εκτός',
    'fr' => 'Repos / Hors saison',
    'de' => 'Ruhephase',
    'it' => 'Riposo / Fuori',
    'es' => 'Reposo / Fuera',
    _ => 'Resting / Off',
  };
}
