// lib/screens/plant_detail_screen.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../main.dart';
import '../models/plant.dart';
import '../services/smart_watering_engine.dart';
import '../utils/image_helper.dart';
import '../widgets/add_plant_sheet.dart';

class PlantDetailScreen extends ConsumerWidget {
  final String plantId;

  const PlantDetailScreen({super.key, required this.plantId});

  void _openEditModal(BuildContext context, WidgetRef ref, Plant plant) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;
    final l10n = AppLocalizations.of(context)!;

    void handleUpdate(Plant updated) {
      ref.read(plantListProvider.notifier).updatePlant(updated);
      showAppSnackBar('${updated.name}: ${l10n.updatePlant}');
    }

    if (isDesktop) {
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: AddPlantSheet(initialPlant: plant, onSave: handleUpdate),
          ),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) =>
          AddPlantSheet(initialPlant: plant, onSave: handleUpdate),
    );
  }

  void _waterPlant(
    BuildContext context,
    WidgetRef ref,
    Plant plant,
    AppLocalizations l10n,
  ) {
    ref.read(plantListProvider.notifier).waterPlant(plant.id);
    showAppSnackBar(
      l10n.plantWatered(plant.localizedName(context)),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: l10n.undo,
        textColor: Colors.yellowAccent,
        onPressed: () {
          ref.read(plantListProvider.notifier).undoWatering(plant.id);
        },
      ),
    );
  }

  void _fertilizePlant(
    BuildContext context,
    WidgetRef ref,
    Plant plant,
    AppLocalizations l10n,
  ) {
    ref.read(plantListProvider.notifier).fertilizePlant(plant.id);
    showAppSnackBar(
      l10n.detailFertilizerRecorded(plant.localizedName(context)),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plants = ref.watch(plantListProvider);
    final plantIndex = plants.indexWhere((p) => p.id == plantId);

    if (plantIndex == -1) {
      return const SizedBox.shrink();
    }

    final plant = plants[plantIndex];
    final needsWater = plant.needsWater;
    final imageProvider = ImageHelper.getImageProvider(plant.imageUrl);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          plant.localizedName(context),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.editPlant,
            onPressed: () => _openEditModal(context, ref, plant),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: l10n.deletePlant,
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.deletePlant),
                  content: Text(
                    l10n.confirmDelete(plant.localizedName(context)),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        final idToDelete = plant.id;
                        final deletedName = plant.localizedName(context);
                        Navigator.of(ctx).pop();
                        Navigator.of(context).pop();
                        ref
                            .read(plantListProvider.notifier)
                            .deletePlant(idToDelete);
                        showAppSnackBar('${l10n.deletePlant}: $deletedName');
                      },
                      child: Text(l10n.delete),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: isDesktop
          ? Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: _buildHeroImage(
                                plant: plant,
                                imageProvider: imageProvider,
                                isDark: isDark,
                                height: 340,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildStatusBanner(
                              plant: plant,
                              needsWater: needsWater,
                              isDark: isDark,
                              l10n: l10n,
                            ),
                            const SizedBox(height: 16),
                            _buildSmartEngineSection(
                              context,
                              ref,
                              plant,
                              isDark,
                              l10n,
                              langCode,
                            ),
                            const SizedBox(height: 16),
                            _buildWaterButton(context, ref, plant, l10n),
                          ],
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeaderTitle(context, plant, isDark),
                            const SizedBox(height: 24),
                            _buildCareInfoCard(context, plant, isDark, l10n),
                            const SizedBox(height: 24),
                            _buildHistoryCard(context, plant, isDark, l10n),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeroImage(
                    plant: plant,
                    imageProvider: imageProvider,
                    isDark: isDark,
                    height: 280,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderTitle(context, plant, isDark),
                        const SizedBox(height: 24),
                        _buildStatusBanner(
                          plant: plant,
                          needsWater: needsWater,
                          isDark: isDark,
                          l10n: l10n,
                        ),
                        const SizedBox(height: 16),
                        _buildSmartEngineSection(
                          context,
                          ref,
                          plant,
                          isDark,
                          l10n,
                          langCode,
                        ),
                        const SizedBox(height: 24),
                        _buildCareInfoSection(context, plant, l10n),
                        const SizedBox(height: 24),
                        _buildHistorySection(context, plant, isDark, l10n),
                        const SizedBox(height: 24),
                        _buildWaterButton(context, ref, plant, l10n),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSmartEngineSection(
    BuildContext context,
    WidgetRef ref,
    Plant plant,
    bool isDark,
    AppLocalizations l10n,
    String langCode,
  ) {
    // 1. Αν είναι σε χειροκίνητη λειτουργία -> Contextual Πρόταση Ενεργοποίησης
    if (!plant.isSmartMode) {
      final suggestedDays = plant.smartCalculatedInterval;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E2421)
              : Colors.teal.shade50.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.teal.shade800 : Colors.teal.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.detailSmartCareTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.help_outline, size: 18),
                  tooltip: l10n.detailHowItWorks,
                  onPressed: () => SmartWateringEngine.showInfoSheet(context),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.detailSmartSuggestion(
                suggestedDays,
                plant.wateringIntervalDays,
              ),
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () {
                  ref
                      .read(plantListProvider.notifier)
                      .toggleSmartMode(plant.id, true);
                },
                icon: const Icon(Icons.bolt, size: 16),
                label: Text(
                  l10n.detailEnableSmartMode,
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // 2. Αν είναι ενεργό το Smart Mode -> Κάρτα Λίπανσης & Πληροφορίες Μοντέλου
    final fert = plant.evaluateFertilizer(languageCode: langCode);
    final highlightFert = fert.shouldFertilize;
    final nextFertDate = fert.estimatedNextDate;
    final npkBadge =
        (fert.isSeasonallyActive && fert.recommendedNpkType != 'none')
        ? '${SmartFertilizerEngine.npkLabel(fert.recommendedNpkType, langCode)}${fert.dilutionRate > 0 ? ' • ${fert.dilutionRate}x' : ''}'
        : null;

    String? scheduledLine;
    if (fert.isSeasonallyActive &&
        !fert.shouldFertilize &&
        nextFertDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(
        nextFertDate.year,
        nextFertDate.month,
        nextFertDate.day,
      );
      final daysLeft = target.difference(today).inDays.clamp(0, 365);
      final dateStr =
          '${target.day.toString().padLeft(2, '0')}/${target.month.toString().padLeft(2, '0')}/${target.year}';
      scheduledLine = switch (langCode) {
        'el' =>
          'Προγραμματισμένη λίπανση: $dateStr (${daysLeft == 0 ? 'σήμερα' : (daysLeft == 1 ? 'σε 1 ημέρα' : 'σε $daysLeft ημέρες')})',
        'fr' =>
          'Fertilisation prévue : $dateStr (${daysLeft == 0 ? 'aujourd’hui' : 'dans $daysLeft j.'})',
        'de' =>
          'Geplante Düngung: $dateStr (${daysLeft == 0 ? 'heute' : (daysLeft == 1 ? 'in 1 Tag' : 'in $daysLeft Tagen')})',
        'it' =>
          'Concimazione prevista: $dateStr (${daysLeft == 0 ? 'oggi' : (daysLeft == 1 ? 'tra 1 giorno' : 'tra $daysLeft giorni')})',
        'es' =>
          'Abonado previsto: $dateStr (${daysLeft == 0 ? 'hoy' : (daysLeft == 1 ? 'en 1 día' : 'en $daysLeft días')})',
        _ =>
          'Scheduled feeding: $dateStr (${daysLeft == 0 ? 'today' : (daysLeft == 1 ? 'in 1 day' : 'in $daysLeft days')})',
      };
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlightFert
            ? (isDark
                  ? Colors.amber.shade900.withValues(alpha: 0.28)
                  : Colors.amber.shade50)
            : (isDark
                  ? const Color(0xFF1E2421)
                  : Colors.blueGrey.shade50.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlightFert
              ? (isDark ? Colors.amber.shade700 : Colors.amber.shade300)
              : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.science_outlined,
                size: 19,
                color: highlightFert
                    ? (isDark ? Colors.amber.shade300 : Colors.amber.shade800)
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.detailFertilizerAdvisorTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.help_outline, size: 18),
                onPressed: () => SmartWateringEngine.showInfoSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            fert.userMessage,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
            ),
          ),
          if (scheduledLine != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.event_available_outlined,
                  size: 15,
                  color: isDark
                      ? Colors.deepPurple.shade200
                      : Colors.deepPurple.shade700,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    scheduledLine,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.deepPurple.shade200
                          : Colors.deepPurple.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (npkBadge != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (highlightFert ? Colors.amber : Colors.teal).withValues(
                  alpha: isDark ? 0.22 : 0.12,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                npkBadge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: highlightFert
                      ? (isDark ? Colors.amber.shade200 : Colors.amber.shade900)
                      : (isDark ? Colors.teal.shade200 : Colors.teal.shade900),
                ),
              ),
            ),
          ],
          if (fert.shouldFertilize) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => _fertilizePlant(context, ref, plant, l10n),
                icon: const Icon(Icons.check_circle_outline, size: 16),
                label: Text(
                  l10n.detailMarkFertilized,
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeroImage({
    required Plant plant,
    required ImageProvider? imageProvider,
    required bool isDark,
    required double height,
  }) {
    return Hero(
      tag: 'plant_image_${plant.id}',
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2421) : Colors.green.shade50,
          image: imageProvider != null
              ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
              : null,
        ),
        child: imageProvider == null
            ? Icon(
                Icons.local_florist,
                size: 90,
                color: isDark ? Colors.green.shade300 : Colors.green.shade400,
              )
            : null,
      ),
    );
  }

  Widget _buildHeaderTitle(BuildContext context, Plant plant, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          plant.localizedName(context),
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (plant.species.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            plant.species,
            style: TextStyle(
              fontSize: 16,
              fontStyle: FontStyle.italic,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusBanner({
    required Plant plant,
    required bool needsWater,
    required bool isDark,
    required AppLocalizations l10n,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: needsWater
            ? (isDark
                  ? Colors.orange.shade900.withValues(alpha: 0.28)
                  : Colors.orange.shade50)
            : (isDark
                  ? Colors.green.shade900.withValues(alpha: 0.28)
                  : Colors.green.shade50),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: needsWater
              ? (isDark ? Colors.orange.shade700 : Colors.orange.shade200)
              : (isDark ? Colors.green.shade700 : Colors.green.shade200),
        ),
      ),
      child: Row(
        children: [
          Icon(
            needsWater ? Icons.warning_rounded : Icons.check_circle_rounded,
            size: 32,
            color: needsWater
                ? (isDark ? Colors.orange.shade300 : Colors.orange.shade800)
                : (isDark ? Colors.green.shade300 : Colors.green.shade700),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  needsWater
                      ? l10n.detailStatusNeedsWater
                      : l10n.detailStatusGood,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: needsWater
                        ? (isDark
                              ? Colors.orange.shade200
                              : Colors.orange.shade900)
                        : (isDark
                              ? Colors.green.shade200
                              : Colors.green.shade900),
                  ),
                ),
                Text(
                  needsWater
                      ? l10n.detailStatusOverdue
                      : l10n.detailStatusNextIn(plant.daysUntilWatering),
                  style: TextStyle(
                    fontSize: 13,
                    color: needsWater
                        ? (isDark
                              ? Colors.orange.shade300
                              : Colors.orange.shade800)
                        : (isDark
                              ? Colors.green.shade300
                              : Colors.green.shade800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareInfoCard(
    BuildContext context,
    Plant plant,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _buildCareInfoSection(context, plant, l10n),
      ),
    );
  }

  Widget _buildCareInfoSection(
    BuildContext context,
    Plant plant,
    AppLocalizations l10n,
  ) {
    final langCode = Localizations.localeOf(context).languageCode;
    final frequencyText = plant.isSmartMode
        ? l10n.detailFrequencySmart(
            plant.effectiveWateringInterval,
            plant.wateringIntervalDays,
          )
        : l10n.detailFrequencyManual(plant.wateringIntervalDays);

    final lastFertilizedLabel = switch (langCode) {
      'el' => 'Τελευταία λίπανση',
      'fr' => 'Dernière fertilisation',
      'de' => 'Letzte Düngung',
      'it' => 'Ultima concimazione',
      'es' => 'Último abonado',
      _ => 'Last fertilized',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.detailCareInfoTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            child: Icon(plant.isSmartMode ? Icons.auto_awesome : Icons.repeat),
          ),
          title: Text(l10n.detailFrequency),
          subtitle: Text(frequencyText),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
            child: Icon(Icons.calendar_today_outlined),
          ),
          title: Text(l10n.detailLastWatered),
          subtitle: Text(
            '${plant.lastWatered.day.toString().padLeft(2, '0')}/${plant.lastWatered.month.toString().padLeft(2, '0')}/${plant.lastWatered.year}',
          ),
        ),
        if (plant.lastFertilized != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(child: Icon(Icons.science_outlined)),
            title: Text(lastFertilizedLabel),
            subtitle: Text(
              '${plant.lastFertilized!.day.toString().padLeft(2, '0')}/${plant.lastFertilized!.month.toString().padLeft(2, '0')}/${plant.lastFertilized!.year}',
            ),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(child: Icon(plant.location.icon)),
          title: Text(l10n.detailLocation),
          subtitle: Text(plant.location.localizedLabel(context)),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(
    BuildContext context,
    Plant plant,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _buildHistorySection(context, plant, isDark, l10n),
      ),
    );
  }

  Widget _buildHistorySection(
    BuildContext context,
    Plant plant,
    bool isDark,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.detailHistoryTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (plant.wateringHistory.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              l10n.detailNoHistory,
              style: TextStyle(
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: plant.wateringHistory.length > 5
                ? 5
                : plant.wateringHistory.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final date = plant.wateringHistory[index];
              final formattedDate =
                  '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.water_drop,
                  color: Colors.blueAccent,
                  size: 20,
                ),
                title: Text(formattedDate),
                subtitle: Text(
                  l10n.detailRecordNumber(plant.wateringHistory.length - index),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildWaterButton(
    BuildContext context,
    WidgetRef ref,
    Plant plant,
    AppLocalizations l10n,
  ) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
      onPressed: () => _waterPlant(context, ref, plant, l10n),
      icon: const Icon(Icons.water_drop),
      label: Text(l10n.detailMarkWateredToday),
    );
  }
}
