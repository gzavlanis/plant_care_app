// lib/screens/calendar_screen.dart
import 'dart:io';

import 'package:development/utils/image_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/plant.dart';
import '../services/smart_watering_engine.dart';
import '../services/weather_service.dart';
import 'plant_detail_screen.dart';

enum _EventType {
  watered,
  due,
  upcoming,
  fertilized,
  fertilizerDue,
  fertilizerUpcoming,
}

class _CalendarEvent {
  final Plant plant;
  final _EventType type;
  final FertilizerDecision? fertilizerDecision;

  const _CalendarEvent({
    required this.plant,
    required this.type,
    this.fertilizerDecision,
  });
}

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  PlantLocation? _locationFilter; // null = Όλα

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Υπολογίζει όλα τα γεγονότα (ποτίσματα + λιπάνσεις) για τον επιλεγμένο μήνα
  Map<DateTime, List<_CalendarEvent>> _buildMonthEvents(
    List<Plant> plants,
    String languageCode,
  ) {
    final map = <DateTime, List<_CalendarEvent>>{};
    final now = DateTime.now();
    final today = _dateOnly(now);
    final monthStart = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final monthEnd = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0);

    void addEvent(DateTime day, _CalendarEvent event) {
      if (day.isBefore(monthStart) || day.isAfter(monthEnd)) return;
      final list = map.putIfAbsent(day, () => []);
      if (!list.any(
        (e) => e.plant.id == event.plant.id && e.type == event.type,
      )) {
        list.add(event);
      }
    }

    for (final plant in plants) {
      if (_locationFilter != null && plant.location != _locationFilter) {
        continue;
      }

      // 1. Ολοκληρωμένα ποτίσματα (από το ιστορικό + το lastWatered)
      final completedDates = <DateTime>{
        _dateOnly(plant.lastWatered),
        ...plant.wateringHistory.map(_dateOnly),
      };

      for (final d in completedDates) {
        addEvent(d, _CalendarEvent(plant: plant, type: _EventType.watered));
      }

      // 2. Επόμενο / Εκκρεμές πότισμα (με βάση το ενεργό interval: Smart ή Manual)
      final interval = plant.effectiveWateringInterval;
      final rawNext = _dateOnly(
        plant.lastWatered.add(Duration(days: interval)),
      );

      DateTime cursor;
      if (plant.needsWater ||
          rawNext.isBefore(today) ||
          rawNext.isAtSameMomentAs(today)) {
        addEvent(today, _CalendarEvent(plant: plant, type: _EventType.due));
        cursor = today.add(Duration(days: interval));
      } else {
        cursor = rawNext;
      }

      // 3. Προβολή μελλοντικών ποτισμάτων μέχρι το τέλος του επιλεγμένου μήνα
      while (!cursor.isAfter(monthEnd)) {
        if (!cursor.isBefore(monthStart) && !completedDates.contains(cursor)) {
          addEvent(
            cursor,
            _CalendarEvent(plant: plant, type: _EventType.upcoming),
          );
        }
        cursor = cursor.add(Duration(days: interval));
      }

      // 4. Ιστορικό & Προγραμματισμένες Λιπάνσεις (για φυτά σε Smart Mode)
      if (plant.lastFertilized != null) {
        addEvent(
          _dateOnly(plant.lastFertilized!),
          _CalendarEvent(plant: plant, type: _EventType.fertilized),
        );
      }

      if (plant.isSmartMode) {
        final decision = plant.evaluateFertilizer(languageCode: languageCode);
        if (decision.isSeasonallyActive && decision.estimatedNextDate != null) {
          final nextFert = _dateOnly(decision.estimatedNextDate!);
          if (decision.shouldFertilize ||
              nextFert.isBefore(today) ||
              nextFert.isAtSameMomentAs(today)) {
            addEvent(
              today,
              _CalendarEvent(
                plant: plant,
                type: _EventType.fertilizerDue,
                fertilizerDecision: decision,
              ),
            );
          } else {
            addEvent(
              nextFert,
              _CalendarEvent(
                plant: plant,
                type: _EventType.fertilizerUpcoming,
                fertilizerDecision: decision,
              ),
            );
          }
        }
      }
    }

    return map;
  }

  Color _dotColor(_EventType type) {
    switch (type) {
      case _EventType.watered:
        return Colors.green.shade500;
      case _EventType.due:
        return Colors.orange.shade600;
      case _EventType.upcoming:
        return Colors.lightBlue.shade500;
      case _EventType.fertilized:
        return Colors.teal.shade500;
      case _EventType.fertilizerDue:
        return Colors.deepPurple.shade500;
      case _EventType.fertilizerUpcoming:
        return Colors.purple.shade300;
    }
  }

  String _fertilizerDueLabel(String lang) => switch (lang) {
    'el' => 'Ώρα για λίπανση',
    'fr' => 'Engrais requis',
    'de' => 'Düngung fällig',
    'it' => 'Concime richiesto',
    'es' => 'Abonado pendiente',
    _ => 'Fertilizer due',
  };

  String _fertilizerUpcomingLabel(String lang) => switch (lang) {
    'el' => 'Προγρ. λίπανση',
    'fr' => 'Engrais prévu',
    'de' => 'Geplante Düngung',
    'it' => 'Concime previsto',
    'es' => 'Abonado previsto',
    _ => 'Scheduled feeding',
  };

  String _fertilizedLabel(String lang) => switch (lang) {
    'el' => 'Λιπάνθηκε',
    'fr' => 'Fertilisé',
    'de' => 'Gedüngt',
    'it' => 'Concimato',
    'es' => 'Abonado',
    _ => 'Fertilized',
  };

  String _fertilizerLegendLabel(String lang) => switch (lang) {
    'el' => 'Λίπανση',
    'fr' => 'Engrais',
    'de' => 'Düngung',
    'it' => 'Concime',
    'es' => 'Abono',
    _ => 'Fertilizer',
  };

  @override
  Widget build(BuildContext context) {
    ref.watch(weatherProvider);
    final plants = ref.watch(plantListProvider);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    final eventsMap = _buildMonthEvents(plants, locale.languageCode);
    final selectedEvents = eventsMap[_selectedDate] ?? [];

    final now = DateTime.now();
    final today = _dateOnly(now);

    final firstDayOfMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;
    final leadingEmptyCells = firstDayOfMonth.weekday - 1;
    final totalCells = leadingEmptyCells + daysInMonth;

    final monthTitle = DateFormat.yMMMM(locale.languageCode)
        .format(_focusedMonth);
    final capitalizedMonthTitle =
        monthTitle[0].toUpperCase() + monthTitle.substring(1);

    final selectedDateFormatted = DateFormat.yMMMEd(locale.languageCode)
        .format(_selectedDate);
    final capitalizedSelectedDate =
        selectedDateFormatted[0].toUpperCase() +
        selectedDateFormatted.substring(1);

    final weekdayLabels = List.generate(7, (i) {
      final d = DateTime(2024, 1, 1 + i);
      return DateFormat.E(locale.languageCode).format(d);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.calendarTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: !isDesktop,
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _focusedMonth = DateTime(today.year, today.month, 1);
                _selectedDate = today;
              });
            },
            child: Text(l10n.calendarToday),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Φίλτρο Χώρου (Chips)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text(l10n.filterAll),
                      selected: _locationFilter == null,
                      onSelected: (_) => setState(() => _locationFilter = null),
                    ),
                    const SizedBox(width: 6),
                    ...PlantLocation.values.map((loc) {
                      final selected = _locationFilter == loc;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          showCheckmark: false,
                          avatar: Icon(loc.icon, size: 15),
                          label: Text(loc.localizedLabel(context)),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _locationFilter = selected ? null : loc;
                            });
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // 2. Adaptive Body: 2 στήλες σε Desktop, κάθετη διάταξη σε Mobile
              Expanded(
                child: isDesktop
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Card(
                                elevation: 0,
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isDark
                                        ? Colors.grey.shade800
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: _buildCalendarPanel(
                                    capitalizedMonthTitle:
                                        capitalizedMonthTitle,
                                    weekdayLabels: weekdayLabels,
                                    totalCells: totalCells,
                                    leadingEmptyCells: leadingEmptyCells,
                                    today: today,
                                    eventsMap: eventsMap,
                                    isDark: isDark,
                                    colorScheme: colorScheme,
                                    l10n: l10n,
                                    lang: locale.languageCode,
                                    childAspectRatio: 1.15,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 5,
                              child: Card(
                                elevation: 0,
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isDark
                                        ? Colors.grey.shade800
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        18,
                                        20,
                                        12,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.event_note_outlined,
                                            size: 20,
                                            color: colorScheme.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              capitalizedSelectedDate,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(height: 1),
                                    Expanded(
                                      child: _buildEventsList(
                                        selectedEvents: selectedEvents,
                                        isDark: isDark,
                                        l10n: l10n,
                                        lang: locale.languageCode,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          _buildCalendarPanel(
                            capitalizedMonthTitle: capitalizedMonthTitle,
                            weekdayLabels: weekdayLabels,
                            totalCells: totalCells,
                            leadingEmptyCells: leadingEmptyCells,
                            today: today,
                            eventsMap: eventsMap,
                            isDark: isDark,
                            colorScheme: colorScheme,
                            l10n: l10n,
                            lang: locale.languageCode,
                            childAspectRatio: 0.95,
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: _buildEventsList(
                              selectedEvents: selectedEvents,
                              isDark: isDark,
                              l10n: l10n,
                              lang: locale.languageCode,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarPanel({
    required String capitalizedMonthTitle,
    required List<String> weekdayLabels,
    required int totalCells,
    required int leadingEmptyCells,
    required DateTime today,
    required Map<DateTime, List<_CalendarEvent>> eventsMap,
    required bool isDark,
    required ColorScheme colorScheme,
    required AppLocalizations l10n,
    required String lang,
    required double childAspectRatio,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month - 1,
                      1,
                    );
                  });
                },
              ),
              Text(
                capitalizedMonthTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _focusedMonth = DateTime(
                      _focusedMonth.year,
                      _focusedMonth.month + 1,
                      1,
                    );
                  });
                },
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: weekdayLabels
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 6),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              if (index < leadingEmptyCells) {
                return const SizedBox.shrink();
              }

              final dayNumber = index - leadingEmptyCells + 1;
              final cellDate = DateTime(
                _focusedMonth.year,
                _focusedMonth.month,
                dayNumber,
              );
              final isToday = cellDate.isAtSameMomentAs(today);
              final isSelected = cellDate.isAtSameMomentAs(_selectedDate);
              final dayEvents = eventsMap[cellDate] ?? [];

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    _selectedDate = cellDate;
                  });
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary.withValues(alpha: 0.16)
                        : isToday
                        ? (isDark
                              ? Colors.grey.shade800.withValues(alpha: 0.5)
                              : Colors.grey.shade200)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.primary
                          : isToday
                          ? colorScheme.primary.withValues(alpha: 0.5)
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isToday || isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected ? colorScheme.primary : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (dayEvents.isNotEmpty)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ...dayEvents
                                .take(3)
                                .map(
                                  (e) => Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _dotColor(e.type),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            if (dayEvents.length > 3)
                              Text(
                                '+',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                          ],
                        )
                      else
                        const SizedBox(height: 6),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Υπόμνημα (Legend)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              _buildLegendItem(Colors.green.shade500, l10n.calendarWatered),
              _buildLegendItem(Colors.orange.shade600, l10n.calendarDue),
              _buildLegendItem(
                Colors.lightBlue.shade500,
                l10n.calendarUpcoming,
              ),
              _buildLegendItem(
                Colors.deepPurple.shade500,
                _fertilizerLegendLabel(lang),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEventsList({
    required List<_CalendarEvent> selectedEvents,
    required bool isDark,
    required AppLocalizations l10n,
    required String lang,
  }) {
    if (selectedEvents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.calendarNoEvents,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: selectedEvents.length,
      itemBuilder: (context, index) {
        final event = selectedEvents[index];
        final plant = event.plant;
        final imageProvider = ImageHelper.getImageProvider(plant.imageUrl);
        final dotColor = _dotColor(event.type);

        final String statusLabel = switch (event.type) {
          _EventType.watered => l10n.calendarWatered,
          _EventType.due => l10n.calendarDue,
          _EventType.upcoming => l10n.calendarUpcoming,
          _EventType.fertilized => _fertilizedLabel(lang),
          _EventType.fertilizerDue => _fertilizerDueLabel(lang),
          _EventType.fertilizerUpcoming => _fertilizerUpcomingLabel(lang),
        };

        final isFertilizerEvent =
            event.type == _EventType.fertilizerDue ||
            event.type == _EventType.fertilizerUpcoming ||
            event.type == _EventType.fertilized;

        final npkInfo =
            (isFertilizerEvent &&
                event.fertilizerDecision != null &&
                event.fertilizerDecision!.recommendedNpkType != 'none')
            ? ' • ${SmartFertilizerEngine.npkLabel(event.fertilizerDecision!.recommendedNpkType, lang)}'
            : '';

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
            ),
          ),
          child: ListTile(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PlantDetailScreen(plantId: plant.id),
                ),
              );
            },
            leading: CircleAvatar(
              backgroundColor: dotColor.withValues(alpha: 0.15),
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? Icon(
                      isFertilizerEvent
                          ? Icons.science_rounded
                          : Icons.local_florist,
                      color: dotColor,
                    )
                  : null,
            ),
            title: Text(
              plant.localizedName(context),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$statusLabel$npkInfo • ${plant.location.localizedLabel(context)}',
                    style: const TextStyle(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            trailing: event.type == _EventType.due
                ? IconButton.filledTonal(
                    icon: const Icon(Icons.water_drop),
                    tooltip: l10n.water,
                    onPressed: () {
                      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                        HapticFeedback.mediumImpact();
                      }
                      ref.read(plantListProvider.notifier).waterPlant(plant.id);
                    },
                  )
                : event.type == _EventType.fertilizerDue
                ? IconButton.filledTonal(
                    icon: const Icon(Icons.science_rounded),
                    tooltip: _fertilizerDueLabel(lang),
                    onPressed: () {
                      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                        HapticFeedback.mediumImpact();
                      }
                      ref
                          .read(plantListProvider.notifier)
                          .fertilizePlant(plant.id);
                    },
                  )
                : const Icon(Icons.chevron_right, size: 20),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
