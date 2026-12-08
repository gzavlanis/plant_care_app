// lib/widgets/add_plant_sheet.dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/plant.dart';
import '../services/botanical_lookup_service.dart';
import '../services/smart_watering_engine.dart';
import '../services/weather_service.dart';
import '../utils/image_helper.dart';

class AddPlantSheet extends StatefulWidget {
  final Plant? initialPlant;
  final Function(Plant) onSave;

  const AddPlantSheet({super.key, this.initialPlant, required this.onSave});

  @override
  State<AddPlantSheet> createState() => _AddPlantSheetState();
}

class _AddPlantSheetState extends State<AddPlantSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _speciesController;
  late final TextEditingController _intervalController;

  late PlantLocation _selectedLocation;
  String? _currentImageSource;
  bool _isProcessingImage = false;
  final ImagePicker _picker = ImagePicker();

  // Smart Engine State
  late bool _isSmartMode;
  late String _plantType;
  late String _plantingEnvironment;
  late String _potType;
  late String _soilType;
  late double _potVolumeLiters;
  late double _rootDepthMeters;
  late bool _hasMulch;
  late bool _isSheltered;
  late bool _isDormant;

  List<String> _speciesSuggestions = [];
  bool _isSearchingSpecies = false;
  bool _ignoreSpeciesListener = false;
  Timer? _debounceTimer;

  bool get _isEditing => widget.initialPlant != null;

  bool get _isOutdoorSelected =>
      _selectedLocation == PlantLocation.balconySouth ||
      _selectedLocation == PlantLocation.balconyNorth ||
      _selectedLocation == PlantLocation.garden;

  @override
  void initState() {
    super.initState();
    final p = widget.initialPlant;
    _nameController = TextEditingController(text: p?.name ?? '');
    _speciesController = TextEditingController(text: p?.species ?? '');
    _intervalController = TextEditingController(
      text: p != null ? p.wateringIntervalDays.toString() : '7',
    );
    _selectedLocation = p?.location ?? PlantLocation.balconySouth;
    _currentImageSource = p?.imageUrl;

    _isSmartMode = p?.isSmartMode ?? false;
    _plantType = p?.plantType ?? 'standard_houseplant';
    _plantingEnvironment = p?.plantingEnvironment ?? 'pot';
    _potType = (p?.potType == 'none_ground' || p?.potType == null)
        ? 'plastic'
        : p!.potType;
    _soilType = p?.soilType ?? 'balanced_potting';
    _potVolumeLiters = p?.potVolumeLiters ?? 4.0;
    _rootDepthMeters = p?.rootDepthMeters ?? 0.40;
    _hasMulch = p?.hasMulch ?? false;
    _isSheltered = p?.isSheltered ?? false;
    _isDormant = p?.isDormant ?? false;

    _nameController.addListener(_onNameChanged);
    _speciesController.addListener(_onSpeciesChanged);
    _intervalController.addListener(() {
      if (mounted && _isSmartMode) setState(() {});
    });
  }

  int get _liveSmartPreviewDays {
    final base = int.tryParse(_intervalController.text.trim()) ?? 7;
    final liveWeather = WeatherService.latestSnapshot;
    final calculated = SmartWateringEngine.calculateNextIntervalDays(
      baseInterval: base > 0 ? base.toDouble() : 7.0,
      plantType: _plantType,
      plantingEnvironment: _plantingEnvironment,
      potType: _plantingEnvironment == 'in_ground' ? 'none_ground' : _potType,
      soilType: _soilType,
      locationType: _selectedLocation.smartLocationType,
      meanEt0: liveWeather?.meanEt0 ?? MediterraneanClimateHelper.currentEt0(),
      potVolumeLiters: _potVolumeLiters,
      rootDepthMeters: _rootDepthMeters,
      dayLengthHours:
          liveWeather?.todayDaylightHours ??
          MediterraneanClimateHelper.currentDayLength(),
      hasMulch: _hasMulch,
      isDormant: _isDormant,
    );

    int rainBonus = 0;
    if (_isOutdoorSelected && !_isSheltered) {
      final rainMm = liveWeather?.upcomingRainMm ?? 0.0;
      if (rainMm >= 12.0) {
        rainBonus = 2;
      } else if (rainMm >= 6.0) {
        rainBonus = 1;
      }
    }

    return (calculated + rainBonus).clamp(1, 45);
  }

  void _applySpeciesPreset(String species) {
    final preset = BotanicalLookupService.inferSmartDefaults(species);
    if (preset == null) return;
    setState(() {
      _plantType = preset.plantType;
      _soilType = preset.soilType;
      _isDormant = preset.isDormantNow;
      if (!_isEditing) {
        _intervalController.text = preset.suggestedBaseInterval.toString();
      }
    });
  }

  void _onNameChanged() {
    _debounceTimer?.cancel();
    final query = _nameController.text.trim();

    if (query.length < 3) {
      if (_speciesSuggestions.isNotEmpty || _isSearchingSpecies) {
        setState(() {
          _speciesSuggestions = [];
          _isSearchingSpecies = false;
        });
      }
      return;
    }

    final localMatches = BotanicalLookupService.searchLocal(query);
    if (localMatches.isNotEmpty) {
      setState(() {
        _speciesSuggestions = localMatches;
        _isSearchingSpecies = false;
      });
      return;
    }

    setState(() {
      _isSearchingSpecies = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 450), () async {
      final onlineMatches = await BotanicalLookupService.searchOnline(query);
      if (!mounted) return;
      if (_nameController.text.trim() == query) {
        setState(() {
          _speciesSuggestions = onlineMatches;
          _isSearchingSpecies = false;
        });
      }
    });
  }

  void _onSpeciesChanged() {
    if (_ignoreSpeciesListener) return;
    if (mounted) setState(() {});

    _debounceTimer?.cancel();
    final query = _speciesController.text.trim();

    if (query.length < 3) {
      if (_speciesSuggestions.isNotEmpty || _isSearchingSpecies) {
        setState(() {
          _speciesSuggestions = [];
          _isSearchingSpecies = false;
        });
      }
      return;
    }

    setState(() {
      _isSearchingSpecies = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 350), () async {
      final matches = await BotanicalLookupService.suggestScientificPrefix(
        query,
      );
      if (!mounted) return;
      if (_speciesController.text.trim() == query) {
        setState(() {
          _speciesSuggestions = matches;
          _isSearchingSpecies = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _speciesController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 72,
    );

    if (pickedFile == null) return;

    setState(() => _isProcessingImage = true);
    try {
      final dataUri = await ImageHelper.xFileToBase64DataUri(pickedFile);
      if (!mounted) return;
      if (dataUri != null) {
        setState(() {
          _currentImageSource = dataUri;
        });
      } else {
        setState(() {
          _currentImageSource = pickedFile.path;
        });
      }
    } finally {
      if (mounted) setState(() => _isProcessingImage = false);
    }
  }

  void _showImagePickerOptions() {
    final l10n = AppLocalizations.of(context)!;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;
    final hasImage = ImageHelper.hasValidImage(_currentImageSource);

    if (isDesktop && !hasImage) {
      _pickImage(ImageSource.gallery);
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            if (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: Text(l10n.accountTakePhoto),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.accountChooseGallery),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            if (hasImage)
              ListTile(
                leading: Icon(Icons.delete_outline, color: Colors.red.shade700),
                title: Text(
                  l10n.accountRemovePhoto,
                  style: TextStyle(color: Colors.red.shade700),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  setState(() {
                    _currentImageSource = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  void _submitData() {
    if (!_formKey.currentState!.validate()) return;

    final plantToSave = Plant(
      id:
          widget.initialPlant?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      species: _speciesController.text.trim(),
      wateringIntervalDays: int.parse(_intervalController.text.trim()),
      lastWatered: widget.initialPlant?.lastWatered ?? DateTime.now(),
      imageUrl: _currentImageSource,
      wateringHistory: widget.initialPlant?.wateringHistory ?? const [],
      location: _selectedLocation,
      isSmartMode: _isSmartMode,
      plantType: _plantType,
      plantingEnvironment: _plantingEnvironment,
      potType: _plantingEnvironment == 'in_ground' ? 'none_ground' : _potType,
      soilType: _soilType,
      potVolumeLiters: _potVolumeLiters,
      rootDepthMeters: _rootDepthMeters,
      hasMulch: _hasMulch,
      isSheltered: _isSheltered,
      isDormant: _isDormant,
      wateringsSinceLastFeed: widget.initialPlant?.wateringsSinceLastFeed ?? 0,
      lastFertilized: widget.initialPlant?.lastFertilized,
    );

    widget.onSave(plantToSave);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final l10n = AppLocalizations.of(context)!;
    final isGreek = Localizations.localeOf(context).languageCode == 'el';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageProvider = ImageHelper.getImageProvider(_currentImageSource);

    final visibleSuggestions = _speciesSuggestions
        .where((s) => s != _speciesController.text.trim())
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        top: 24,
        left: 20,
        right: 20,
        bottom: bottomInset + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? l10n.editPlant : l10n.addPlant,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: imageProvider,
                      child: _isProcessingImage
                          ? const CircularProgressIndicator(strokeWidth: 2)
                          : (imageProvider == null
                                ? Icon(
                                    Icons.spa_outlined,
                                    size: 40,
                                    color: Colors.grey.shade500,
                                  )
                                : null),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _isProcessingImage
                            ? null
                            : _showImagePickerOptions,
                        borderRadius: BorderRadius.circular(20),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary,
                          child: const Icon(
                            Icons.camera_alt,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: isGreek
                      ? 'Κοινό Όνομα (π.χ. Πόθος)'
                      : 'Common Name (e.g. Pothos)',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return isGreek
                        ? 'Παρακαλώ συμπληρώστε όνομα.'
                        : 'Please enter a name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _speciesController,
                decoration: InputDecoration(
                  labelText: isGreek
                      ? 'Είδος / Βοτανικό όνομα'
                      : 'Species / Botanical name',
                  prefixIcon: const Icon(Icons.local_florist_outlined),
                  suffixIcon: _isSearchingSpecies
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (visibleSuggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: visibleSuggestions.map((suggestion) {
                    return ActionChip(
                      avatar: Icon(
                        Icons.auto_awesome,
                        size: 15,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      label: Text(
                        suggestion,
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onPressed: () {
                        _ignoreSpeciesListener = true;
                        setState(() {
                          _speciesController.text = suggestion;
                          _speciesSuggestions = [];
                        });
                        _ignoreSpeciesListener = false;
                        _applySpeciesPreset(suggestion);
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _isSmartMode
                      ? (isGreek
                            ? 'Βασική συχνότητα αναφοράς (ημέρες)'
                            : 'Base reference interval (days)')
                      : (isGreek
                            ? 'Συχνότητα ποτίσματος (ημέρες)'
                            : 'Watering frequency (days)'),
                  prefixIcon: const Icon(Icons.water_drop_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return isGreek ? 'Συμπληρώστε ημέρες.' : 'Enter days.';
                  }
                  final number = int.tryParse(value);
                  if (number == null || number <= 0) {
                    return isGreek
                        ? 'Δώστε έγκυρο αριθμό (> 0).'
                        : 'Enter a valid number (> 0).';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                isGreek ? 'Τοποθεσία Φυτού' : 'Plant Location',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: PlantLocation.values.map((loc) {
                  final isSelected = _selectedLocation == loc;
                  return ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(
                      loc.icon,
                      size: 16,
                      color: isSelected
                          ? Colors.white
                          : Theme.of(context).colorScheme.primary,
                    ),
                    label: Text(loc.localizedLabel(context)),
                    selected: isSelected,
                    selectedColor: Theme.of(context).colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                      fontWeight: isSelected ? FontWeight.w600 : null,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedLocation = loc;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // --- Smart Care Engine Section ---
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2421)
                      : Colors.green.shade50.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isSmartMode
                        ? Theme.of(context).colorScheme.primary
                        : (isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade300),
                  ),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _isSmartMode,
                      onChanged: (val) {
                        setState(() => _isSmartMode = val);
                        if (val && _speciesController.text.trim().isNotEmpty) {
                          _applySpeciesPreset(_speciesController.text.trim());
                        }
                      },
                      secondary: Icon(
                        Icons.auto_awesome,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              isGreek
                                  ? 'Έξυπνη Φροντίδα (Smart Engine)'
                                  : 'Smart Care Engine',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(Icons.help_outline, size: 19),
                            tooltip: isGreek
                                ? 'Πώς λειτουργεί;'
                                : 'How does it work?',
                            onPressed: () =>
                                SmartWateringEngine.showInfoSheet(context),
                          ),
                        ],
                      ),
                      subtitle: Text(
                        isGreek
                            ? 'Προσαρμόζει δυναμικά τις ημέρες ποτίσματος ανά εποχή, γλάστρα & υπόστρωμα και υπολογίζει πότε χρειάζεται λίπανση.'
                            : 'Dynamically adjusts watering days by season, pot & soil, and tracks fertilizer needs.',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    if (_isSmartMode) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Live Preview Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.insights,
                                    size: 18,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isGreek
                                          ? 'Υπολογισμένο διάστημα τώρα: $_liveSmartPreviewDays ημέρες'
                                          : 'Calculated interval right now: $_liveSmartPreviewDays days',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // 1. Τύπος Φυτού
                            DropdownButtonFormField<String>(
                              value: _plantType,
                              decoration: InputDecoration(
                                labelText: isGreek
                                    ? 'Κατηγορία Φυτού'
                                    : 'Plant Category',
                                border: const OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'standard_houseplant',
                                  child: Text(
                                    isGreek
                                        ? 'Καλλωπιστικό / Μεσογειακό'
                                        : 'Standard / Mediterranean',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'foliage_tropical',
                                  child: Text(
                                    isGreek
                                        ? 'Τροπικό / Φυλλώδες'
                                        : 'Tropical / Foliage',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'succulent_cactus',
                                  child: Text(
                                    isGreek
                                        ? 'Παχύφυτο / Κάκτος'
                                        : 'Succulent / Cactus',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'flowering_bulb',
                                  child: Text(
                                    isGreek
                                        ? 'Βολβώδες / Ανθοφόρο'
                                        : 'Flowering Bulb',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'woody_bonsai',
                                  child: Text(
                                    isGreek
                                        ? 'Ξυλώδες / Κωνοφόρο / Bonsai'
                                        : 'Woody / Conifer / Bonsai',
                                  ),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _plantType = v);
                              },
                            ),
                            const SizedBox(height: 10),

                            // 2. Περιβάλλον Φύτευσης (Γλάστρα vs Έδαφος)
                            SegmentedButton<String>(
                              segments: [
                                ButtonSegment(
                                  value: 'pot',
                                  icon: const Icon(
                                    Icons.local_florist_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isGreek ? 'Σε Γλάστρα' : 'In Pot',
                                  ),
                                ),
                                ButtonSegment(
                                  value: 'in_ground',
                                  icon: const Icon(Icons.grass, size: 16),
                                  label: Text(
                                    isGreek ? 'Σε Έδαφος' : 'In Ground',
                                  ),
                                ),
                              ],
                              selected: {_plantingEnvironment},
                              onSelectionChanged: (set) {
                                setState(() {
                                  _plantingEnvironment = set.first;
                                });
                              },
                            ),
                            const SizedBox(height: 10),

                            // 3. Υλικό Γλάστρας (μόνο αν είναι σε γλάστρα)
                            if (_plantingEnvironment == 'pot') ...[
                              DropdownButtonFormField<String>(
                                value: _potType,
                                decoration: InputDecoration(
                                  labelText: isGreek
                                      ? 'Υλικό Γλάστρας'
                                      : 'Pot Material',
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 'plastic',
                                    child: Text(
                                      isGreek ? 'Πλαστική' : 'Plastic',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'terracotta',
                                    child: Text(
                                      isGreek
                                          ? 'Πήλινη (Terracotta)'
                                          : 'Terracotta (Clay)',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'glazed_ceramic',
                                    child: Text(
                                      isGreek
                                          ? 'Εφυαλωμένη Κεραμική'
                                          : 'Glazed Ceramic',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 'fabric',
                                    child: Text(
                                      isGreek
                                          ? 'Υφασμάτινη (Fabric)'
                                          : 'Fabric Pot',
                                    ),
                                  ),
                                ],
                                onChanged: (v) {
                                  if (v != null) setState(() => _potType = v);
                                },
                              ),
                              const SizedBox(height: 10),
                            ],

                            // 4. Τύπος Υποστρώματος / Εδάφους
                            DropdownButtonFormField<String>(
                              value: _soilType,
                              decoration: InputDecoration(
                                labelText: isGreek
                                    ? 'Υπόστρωμα / Χώμα'
                                    : 'Soil / Substrate',
                                border: const OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'balanced_potting',
                                  child: Text(
                                    isGreek
                                        ? 'Γενικής χρήσης (Ισορροπημένο)'
                                        : 'Balanced Potting Mix',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'inorganic_succulent',
                                  child: Text(
                                    isGreek
                                        ? 'Ανόργανο / Ελαφρόπετρα-Περλίτης'
                                        : 'Gritty / Inorganic Succulent',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'bark_orchid',
                                  child: Text(
                                    isGreek
                                        ? 'Φλοιός πεύκου (Ορχιδέες)'
                                        : 'Pine Bark (Orchids)',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'peat_heavy',
                                  child: Text(
                                    isGreek
                                        ? 'Πλούσιο σε τύρφη'
                                        : 'Peat-Heavy (Moisture retaining)',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'sandy_coastal',
                                  child: Text(
                                    isGreek
                                        ? 'Αμμώδες / Παράκτιο'
                                        : 'Sandy / Coastal',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'clay_heavy',
                                  child: Text(
                                    isGreek ? 'Αργιλώδες / Βαρύ' : 'Heavy Clay',
                                  ),
                                ),
                                DropdownMenuItem(
                                  value: 'rocky_chalky',
                                  child: Text(
                                    isGreek
                                        ? 'Πετρώδες / Ασβεστολιθικό'
                                        : 'Rocky / Chalky',
                                  ),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _soilType = v);
                              },
                            ),
                            const SizedBox(height: 8),

                            // 5. Όγκος γλάστρας ή Βάθος ρίζας
                            if (_plantingEnvironment == 'pot')
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      isGreek
                                          ? 'Όγκος γλάστρας: ${_potVolumeLiters.toStringAsFixed(1)} L'
                                          : 'Pot volume: ${_potVolumeLiters.toStringAsFixed(1)} L',
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Slider(
                                      value: _potVolumeLiters.clamp(0.5, 30.0),
                                      min: 0.5,
                                      max: 30.0,
                                      divisions: 59,
                                      onChanged: (v) =>
                                          setState(() => _potVolumeLiters = v),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          isGreek
                                              ? 'Βάθος ρίζας: ${(_rootDepthMeters * 100).round()} cm'
                                              : 'Root depth: ${(_rootDepthMeters * 100).round()} cm',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Slider(
                                          value: _rootDepthMeters.clamp(
                                            0.1,
                                            1.2,
                                          ),
                                          min: 0.1,
                                          max: 1.2,
                                          divisions: 22,
                                          onChanged: (v) => setState(
                                            () => _rootDepthMeters = v,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  CheckboxListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    value: _hasMulch,
                                    onChanged: (v) =>
                                        setState(() => _hasMulch = v ?? false),
                                    title: Text(
                                      isGreek
                                          ? 'Εδαφοκάλυψη (Mulch / Φλοιός)'
                                          : 'Surface Mulch applied',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),

                            // 6. Προστασία από βροχή (για μπαλκόνι ή κήπο)
                            if (_isOutdoorSelected)
                              CheckboxListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                value: _isSheltered,
                                onChanged: (v) =>
                                    setState(() => _isSheltered = v ?? false),
                                title: Text(
                                  isGreek
                                      ? 'Υπό στέγαστρο (προστατευμένο από βροχή)'
                                      : 'Under roof/awning (sheltered from rain)',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),

                            // 7. Κατάσταση Ληθάργου
                            CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: _isDormant,
                              onChanged: (v) =>
                                  setState(() => _isDormant = v ?? false),
                              title: Text(
                                isGreek
                                    ? 'Το φυτό βρίσκεται σε λήθαργο'
                                    : 'Plant is currently dormant',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isProcessingImage ? null : _submitData,
                icon: const Icon(Icons.check),
                label: Text(_isEditing ? l10n.updatePlant : l10n.savePlant),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
