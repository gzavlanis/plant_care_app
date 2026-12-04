// lib/screens/stats_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/plant.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plants = ref.watch(plantListProvider);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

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

    final avgInterval =
    (plants.fold<int>(0, (sum, p) => sum + p.wateringIntervalDays) /
        totalPlants)
        .toStringAsFixed(1);
    final daysSuffix = locale.languageCode == 'el' ? 'ημ.' : 'd';

    final locationCounts = <PlantLocation, int>{};
    for (final loc in PlantLocation.values) {
      locationCounts[loc] = plants.where((p) => p.location == loc).length;
    }

    final maxLocationCount = locationCounts.values.fold<int>(
      0,
          (max, c) => c > max ? c : max,
    );

    final hydrationCard = _buildHydrationChartCard(
      context,
      l10n: l10n,
      isDark: isDark,
      hydratedCount: hydratedCount,
      thirstyCount: thirstyCount,
    );

    final locationCard = _buildLocationChartCard(
      context,
      l10n: l10n,
      isDark: isDark,
      locationCounts: locationCounts,
      maxY: (maxLocationCount + 1).toDouble(),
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
                // 1. Metrics Cards Row
                Row(
                  children: [
                    _buildMetricCard(
                      context,
                      title: l10n.statsTotal,
                      value: '$totalPlants',
                      icon: Icons.local_florist,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 12),
                    _buildMetricCard(
                      context,
                      title: l10n.statsThirsty,
                      value: '$thirstyCount',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    _buildMetricCard(
                      context,
                      title: l10n.statsAvgInterval,
                      value: '$avgInterval $daysSuffix',
                      icon: Icons.repeat,
                      color: Colors.blue,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 2. Charts: Δίπλα-δίπλα σε Desktop, Κάθετα σε Mobile
                if (isDesktop)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: hydrationCard),
                        const SizedBox(width: 20),
                        Expanded(child: locationCard),
                      ],
                    ),
                  )
                else ...[
                  hydrationCard,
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
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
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

  Widget _buildLocationChartCard(
      BuildContext context, {
        required AppLocalizations l10n,
        required bool isDark,
        required Map<PlantLocation, int> locationCounts,
        required double maxY,
      }) {
    final locationLegend = PlantLocation.values
        .map((loc) => loc.localizedLabel(context))
        .join(' • ');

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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.plantsByLocation,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY < 2 ? 2 : maxY,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final loc = PlantLocation.values[group.x];
                        return BarTooltipItem(
                          '${loc.localizedLabel(context)}\n${rod.toY.toInt()}',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 &&
                              index < PlantLocation.values.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Icon(
                                PlantLocation.values[index].icon,
                                size: 18,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade700,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: PlantLocation.values.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final loc = entry.value;
                    final count = locationCounts[loc] ?? 0;
                    return BarChartGroupData(
                      x: idx,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          color: Theme.of(context).colorScheme.primary,
                          width: 20,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                locationLegend,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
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
    return Expanded(
      child: Container(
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