// lib/widgets/weather_forecast_card.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/plant_controller.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/weather_service.dart';

class WeatherForecastCard extends ConsumerWidget {
  const WeatherForecastCard({super.key});

  IconData _iconForWmoCode(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.wb_cloudy_rounded;
    if (code <= 48) return Icons.foggy;
    if (code <= 67) return Icons.water_drop_rounded;
    if (code <= 77) return Icons.ac_unit_rounded;
    if (code <= 82) return Icons.grain_rounded;
    return Icons.thunderstorm_rounded;
  }

  Color _colorForWmoCode(int code, bool isDark) {
    if (code == 0) return Colors.amber.shade600;
    if (code <= 3) return isDark ? Colors.blueGrey.shade300 : Colors.blueGrey;
    if (code <= 82) return Colors.blue.shade500;
    return Icons.thunderstorm_rounded == _iconForWmoCode(code)
        ? Colors.deepPurple.shade400
        : Colors.blue.shade500;
  }

  String _dayShortName(DateTime date, AppLocalizations l10n, String langCode) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month) {
      return l10n.calendarToday;
    }
    final formatted = DateFormat.E(langCode).format(date);
    return formatted.isNotEmpty
        ? formatted[0].toUpperCase() + formatted.substring(1)
        : formatted;
  }

  void _openCityPicker(BuildContext context, WidgetRef ref, String langCode) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _CityPickerSheet(
        languageCode: langCode,
        onSelected: (loc) {
          ref.read(weatherProvider.notifier).changeLocation(loc);
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weatherAsync = ref.watch(weatherProvider);
    final plants = ref.watch(plantListProvider);
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return weatherAsync.when(
      loading: () => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (weather) {
        if (weather == null) return const SizedBox.shrink();

        final hasRainSoon = weather.upcomingRainMm >= 5.0;

        // Έλεγχος ακραίων θερμοκρασιών στις επόμενες 48 ώρες
        final next48h = weather.forecast6Days.take(2).toList();
        final minTemp48h = next48h.isEmpty
            ? weather.currentTemp
            : next48h.map((d) => d.tempMin).reduce((a, b) => a < b ? a : b);
        final maxTemp48h = next48h.isEmpty
            ? weather.currentTemp
            : next48h.map((d) => d.tempMax).reduce((a, b) => a > b ? a : b);

        final hasFrostRisk = minTemp48h <= 2.0;
        final hasHeatwaveRisk = maxTemp48h >= 35.0;

        final vulnerableOutdoorCount = plants
            .where(
              (p) =>
                  p.isOutdoorLocation &&
                  (p.plantType == 'foliage_tropical' ||
                      p.plantType == 'succulent_cactus'),
            )
            .length;

        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 14),
          color: isDark
              ? const Color(0xFF1A2226)
              : Colors.lightBlue.shade50.withValues(alpha: 0.55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isDark ? Colors.blueGrey.shade800 : Colors.blue.shade100,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header: Πόλη + Τρέχουσα Θερμοκρασία + Refresh
                Row(
                  children: [
                    Icon(
                      _iconForWmoCode(weather.currentWeatherCode),
                      size: 34,
                      color: _colorForWmoCode(
                        weather.currentWeatherCode,
                        isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () =>
                                _openCityPicker(context, ref, langCode),
                            borderRadius: BorderRadius.circular(8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    weather.location.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.edit_location_alt_outlined,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.weatherMetricsLine(
                              weather.currentHumidity,
                              weather.currentWindKmh.round(),
                              weather.meanEt0.toStringAsFixed(1),
                            ),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${weather.currentTemp.round()}°C',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.refresh, size: 19),
                      tooltip: l10n.weatherRefresh,
                      onPressed: () =>
                          ref.read(weatherProvider.notifier).refresh(),
                    ),
                  ],
                ),

                // 2A. Alert Παγετού (<= 2°C)
                if (hasFrostRisk) ...[
                  const SizedBox(height: 10),
                  _WeatherAlertBanner(
                    icon: Icons.ac_unit_rounded,
                    color: Colors.cyan,
                    isDark: isDark,
                    text: vulnerableOutdoorCount > 0
                        ? l10n.weatherFrostAlertSensitive(
                            minTemp48h.round(),
                            vulnerableOutdoorCount,
                          )
                        : l10n.weatherFrostAlertGeneral(minTemp48h.round()),
                  ),
                ],

                // 2B. Alert Καύσωνα (>= 35°C)
                if (hasHeatwaveRisk) ...[
                  const SizedBox(height: 10),
                  _WeatherAlertBanner(
                    icon: Icons.local_fire_department_rounded,
                    color: Colors.deepOrange,
                    isDark: isDark,
                    text: l10n.weatherHeatwaveAlert(maxTemp48h.round()),
                  ),
                ],

                // 2C. Ειδοποίηση Βροχόπτωσης (>= 5mm)
                if (hasRainSoon) ...[
                  const SizedBox(height: 10),
                  _WeatherAlertBanner(
                    icon: Icons.umbrella_rounded,
                    color: Colors.blue,
                    isDark: isDark,
                    text: l10n.weatherRainAlert(
                      weather.upcomingRainMm.toStringAsFixed(1),
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // 3. 6ήμερη Πρόγνωση
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: weather.forecast6Days.map((day) {
                    return Expanded(
                      child: Column(
                        children: [
                          Text(
                            _dayShortName(day.date, l10n, langCode),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Icon(
                            _iconForWmoCode(day.weatherCode),
                            size: 20,
                            color: _colorForWmoCode(day.weatherCode, isDark),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${day.tempMax.round()}°',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            '${day.tempMin.round()}°',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade600,
                            ),
                          ),
                          if (day.precipitationMm >= 1.0)
                            Text(
                              '${day.precipitationMm.round()}mm',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          else
                            const SizedBox(height: 14),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WeatherAlertBanner extends StatelessWidget {
  final IconData icon;
  final MaterialColor color;
  final bool isDark;
  final String text;

  const _WeatherAlertBanner({
    required this.icon,
    required this.color,
    required this.isDark,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? color.shade900.withValues(alpha: 0.35)
            : color.shade100.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isDark ? color.shade300 : color.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _CityPickerSheet extends StatefulWidget {
  final String languageCode;
  final ValueChanged<SavedLocation> onSelected;

  const _CityPickerSheet({
    required this.languageCode,
    required this.onSelected,
  });

  @override
  State<_CityPickerSheet> createState() => _CityPickerSheetState();
}

class _CityPickerSheetState extends State<_CityPickerSheet> {
  final _searchCtrl = TextEditingController();
  List<SavedLocation> _results = [];
  bool _loading = false;
  Timer? _debounce;

  void _onSearch(String val) {
    _debounce?.cancel();
    if (val.trim().length < 2) {
      setState(() => _results = []);
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final matches = await WeatherService.searchCities(
        val,
        languageCode: widget.languageCode,
      );
      if (!mounted) return;
      setState(() {
        _results = matches;
        _loading = false;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final presets = WeatherService.presetCitiesFor(widget.languageCode);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.weatherSelectLocation,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: l10n.weatherSearchCityHint,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_results.isNotEmpty)
            ..._results.map(
              (city) => ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(city.name),
                onTap: () => widget.onSelected(city),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: presets.map((city) {
                return ActionChip(
                  avatar: const Icon(Icons.location_city, size: 16),
                  label: Text(city.name),
                  onPressed: () => widget.onSelected(city),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
