// lib/screens/plant_detail_screen.dart
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/plant.dart';
import '../widgets/add_plant_sheet.dart';

class PlantDetailScreen extends ConsumerWidget {
  final String plantId;

  const PlantDetailScreen({super.key, required this.plantId});

  void _openEditModal(BuildContext context, WidgetRef ref, Plant plant) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    if (isDesktop) {
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: AddPlantSheet(
              initialPlant: plant,
              onSave: (updated) {
                ref.read(plantListProvider.notifier).updatePlant(updated);
              },
            ),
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
      builder: (ctx) => AddPlantSheet(
        initialPlant: plant,
        onSave: (updated) {
          ref.read(plantListProvider.notifier).updatePlant(updated);
        },
      ),
    );
  }

  void _waterPlant(
    BuildContext context,
    WidgetRef ref,
    Plant plant,
    AppLocalizations l10n,
  ) {
    ref.read(plantListProvider.notifier).waterPlant(plant.id);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.plantWatered(plant.localizedName(context))),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: l10n.undo,
          textColor: Colors.yellowAccent,
          onPressed: () {
            ref.read(plantListProvider.notifier).undoWatering(plant.id);
          },
        ),
      ),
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
    final hasImage =
        plant.imageUrl != null && File(plant.imageUrl!).existsSync();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          plant.localizedName(context),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Κουμπί Επεξεργασίας
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: l10n.editPlant,
            onPressed: () => _openEditModal(context, ref, plant),
          ),
          // Κουμπί Διαγραφής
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
                        Navigator.of(ctx).pop();
                        Navigator.of(context).pop();
                        ref
                            .read(plantListProvider.notifier)
                            .deletePlant(idToDelete);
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
                      // Αριστερή στήλη: Φωτογραφία, Κατάσταση Ενυδάτωσης & Κουμπί Ποτίσματος
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: _buildHeroImage(
                                plant: plant,
                                hasImage: hasImage,
                                isDark: isDark,
                                height: 340,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildStatusBanner(
                              plant: plant,
                              needsWater: needsWater,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 16),
                            _buildWaterButton(context, ref, plant, l10n),
                          ],
                        ),
                      ),
                      const SizedBox(width: 28),
                      // Δεξιά στήλη: Τίτλος, Στοιχεία Φροντίδας & Ιστορικό Ποτισμάτων
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeaderTitle(context, plant, isDark),
                            const SizedBox(height: 24),
                            _buildCareInfoCard(context, plant, isDark),
                            const SizedBox(height: 24),
                            _buildHistoryCard(context, plant, isDark),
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
                    hasImage: hasImage,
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
                        ),
                        const SizedBox(height: 24),
                        _buildCareInfoSection(context, plant),
                        const SizedBox(height: 24),
                        _buildHistorySection(context, plant, isDark),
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

  Widget _buildHeroImage({
    required Plant plant,
    required bool hasImage,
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
          image: hasImage
              ? DecorationImage(
                  image: FileImage(File(plant.imageUrl!)),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: !hasImage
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
                      ? 'Χρειάζεται άμεσα πότισμα'
                      : 'Εντάξει με το νερό',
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
                      ? 'Έχει περάσει η προθεσμία ποτίσματος.'
                      : 'Επόμενο πότισμα σε ${plant.daysUntilWatering} ημέρες.',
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

  Widget _buildCareInfoCard(BuildContext context, Plant plant, bool isDark) {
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
        child: _buildCareInfoSection(context, plant),
      ),
    );
  }

  Widget _buildCareInfoSection(BuildContext context, Plant plant) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Πληροφορίες Φροντίδας',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(child: Icon(Icons.repeat)),
          title: const Text('Συχνότητα'),
          subtitle: Text('Κάθε ${plant.wateringIntervalDays} ημέρες'),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(
            child: Icon(Icons.calendar_today_outlined),
          ),
          title: const Text('Τελευταίο Πότισμα'),
          subtitle: Text(
            '${plant.lastWatered.day.toString().padLeft(2, '0')}/${plant.lastWatered.month.toString().padLeft(2, '0')}/${plant.lastWatered.year}',
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(child: Icon(plant.location.icon)),
          title: const Text('Τοποθεσία'),
          subtitle: Text(plant.location.localizedLabel(context)),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(BuildContext context, Plant plant, bool isDark) {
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
        child: _buildHistorySection(context, plant, isDark),
      ),
    );
  }

  Widget _buildHistorySection(BuildContext context, Plant plant, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ιστορικό Ποτισμάτων',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (plant.wateringHistory.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              'Δεν υπάρχουν παλαιότερες καταγραφές.',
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
            separatorBuilder: (_, __) => const Divider(height: 1),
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
                  'Καταγραφή #${plant.wateringHistory.length - index}',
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
      label: const Text('Σημείωση ως Ποτισμένο Σήμερα'),
    );
  }
}
