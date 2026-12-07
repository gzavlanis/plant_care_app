// lib/widgets/weather_forecast_card.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    return Colors.deepPurple.shade400;
  }

  String _dayShortName(DateTime date, bool isGreek) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month) {
      return isGreek ? 'Σήμερα' : 'Today';
    }
    const grDays = ['Δευ', 'Τρί', 'Τετ', 'Πέμ', 'Παρ', 'Σάβ', 'Κυρ'];
    const enDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return isGreek ? grDays[date.weekday - 1] : enDays[date.weekday - 1];
  }

  void _openCityPicker(BuildContext context, WidgetRef ref, bool isGreek) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _CityPickerSheet(
        isGreek: isGreek,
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
    final isGreek = Localizations.localeOf(context).languageCode == 'el';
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
                            onTap: () => _openCityPicker(context, ref, isGreek),
                            borderRadius: BorderRadius.circular(8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  weather.location.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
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
                            isGreek
                                ? 'Υγρασία ${weather.currentHumidity}% • Άνεμος ${weather.currentWindKmh.round()} km/h • ET₀ ${weather.meanEt0.toStringAsFixed(1)} mm'
                                : 'Humidity ${weather.currentHumidity}% • Wind ${weather.currentWindKmh.round()} km/h • ET₀ ${weather.meanEt0.toStringAsFixed(1)} mm',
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
                      tooltip: isGreek ? 'Ανανέωση' : 'Refresh',
                      onPressed: () =>
                          ref.read(weatherProvider.notifier).refresh(),
                    ),
                  ],
                ),

                // 2. Ειδοποίηση Βροχόπτωσης (αν αναμένεται >= 5mm)
                if (hasRainSoon) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.blue.shade900.withValues(alpha: 0.35)
                          : Colors.blue.shade100.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.umbrella_rounded,
                          size: 16,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isGreek
                                ? 'Αναμένεται βροχή (~${weather.upcomingRainMm.toStringAsFixed(1)} mm) — έλεγξε τα εξωτερικά φυτά πριν ποτίσεις.'
                                : 'Rain expected (~${weather.upcomingRainMm.toStringAsFixed(1)} mm) — check outdoor plants before watering.',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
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
                            _dayShortName(day.date, isGreek),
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

class _CityPickerSheet extends StatefulWidget {
  final bool isGreek;
  final ValueChanged<SavedLocation> onSelected;

  const _CityPickerSheet({required this.isGreek, required this.onSelected});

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
      final matches = await WeatherService.searchCities(val);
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
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.isGreek ? 'Επιλογή Τοποθεσίας' : 'Select Location',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: widget.isGreek
                  ? 'Αναζήτηση πόλης (π.χ. Ηλιούπολη, Ρέθυμνο)...'
                  : 'Search city (e.g. Athens, Rethymno)...',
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
              children: WeatherService.presetGreekCities.map((city) {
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
