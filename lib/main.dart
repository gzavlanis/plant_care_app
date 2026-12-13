// lib/main.dart
import 'dart:io';

import 'package:country_flags/country_flags.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'controllers/auth_controller.dart';
import 'controllers/plant_controller.dart';
import 'controllers/preferences_controller.dart';
import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';
import 'models/plant.dart';
import 'screens/about_screen.dart';
import 'screens/account_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/plant_detail_screen.dart';
import 'screens/stats_screen.dart';
import 'services/notification_service.dart';
import 'services/weather_service.dart';
import 'utils/image_helper.dart';
import 'widgets/add_plant_sheet.dart';
import 'widgets/animated_intro_overlay.dart';
import 'widgets/quick_tour_sheet.dart';
import 'widgets/weather_forecast_card.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void showAppSnackBar(
  String message, {
  SnackBarAction? action,
  Duration? duration,
}) {
  final messenger = rootScaffoldMessengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: duration ?? const Duration(seconds: 3),
        action: action,
      ),
    );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Αρχικοποίηση Firebase & Guest-first Auth (με fallback για Linux Desktop)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await AuthService().ensureSignedIn();
  } catch (e) {
    debugPrint('Firebase init skipped on this platform: $e');
  }

  await NotificationService().init();
  runApp(const ProviderScope(child: PlantTrackerApp()));
}

class PlantTrackerApp extends ConsumerWidget {
  const PlantTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(userPreferencesProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      onGenerateTitle: (context) =>
          AppLocalizations.of(context)?.appTitle ?? 'Kipos Care',
      debugShowCheckedModeBanner: false,
      themeMode: prefs.themeMode,
      locale: locale,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.dark,
          surface: const Color(0xFF1E2421),
        ),
        scaffoldBackgroundColor: const Color(0xFF121614),
        useMaterial3: true,
      ),
      home: const AnimatedIntroOverlay(child: MainNavigationScreen()),
    );
  }
}

// Adaptive Navigation Shell: NavigationBar (Mobile) <-> NavigationRail (Desktop/Tablet)
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    PlantListScreen(),
    CalendarScreen(),
    StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 720;
        final isExtended = constraints.maxWidth >= 1200;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: (index) {
                    setState(() => _currentIndex = index);
                  },
                  extended: isExtended,
                  leading: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: isExtended ? 16 : 0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/app_logo.png',
                            width: 36,
                            height: 36,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 36,
                                  height: 36,
                                  color: const Color(0xFF2E7D32),
                                  child: const Icon(
                                    Icons.eco,
                                    size: 22,
                                    color: Colors.white,
                                  ),
                                ),
                          ),
                        ),
                        if (isExtended) ...[
                          const SizedBox(width: 12),
                          Text(
                            l10n.appTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.yard_outlined),
                      selectedIcon: const Icon(Icons.yard),
                      label: Text(l10n.navPlants),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.calendar_month_outlined),
                      selectedIcon: const Icon(Icons.calendar_month),
                      label: Text(l10n.navCalendar),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.bar_chart_outlined),
                      selectedIcon: const Icon(Icons.bar_chart),
                      label: Text(l10n.navStats),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(
                  child: IndexedStack(index: _currentIndex, children: _screens),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(index: _currentIndex, children: _screens),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.yard_outlined),
                selectedIcon: const Icon(Icons.yard),
                label: l10n.navPlants,
              ),
              NavigationDestination(
                icon: const Icon(Icons.calendar_month_outlined),
                selectedIcon: const Icon(Icons.calendar_month),
                label: l10n.navCalendar,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart),
                label: l10n.navStats,
              ),
            ],
          ),
        );
      },
    );
  }
}

class PlantListScreen extends ConsumerStatefulWidget {
  const PlantListScreen({super.key});

  @override
  ConsumerState<PlantListScreen> createState() => _PlantListScreenState();
}

class _PlantListScreenState extends ConsumerState<PlantListScreen> {
  late final AppLifecycleListener _lifecycleListener;

  static const _supportedLanguages = [
    (code: 'en', countryCode: 'GB', label: 'English'),
    (code: 'el', countryCode: 'GR', label: 'Ελληνικά'),
    (code: 'fr', countryCode: 'FR', label: 'Français'),
    (code: 'de', countryCode: 'DE', label: 'Deutsch'),
    (code: 'it', countryCode: 'IT', label: 'Italiano'),
    (code: 'es', countryCode: 'ES', label: 'Español'),
  ];

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        // Επανέλεγχος καιρού όταν η εφαρμογή επιστρέφει στο προσκήνιο
        ref.invalidate(weatherProvider);
      },
    );

    // Εμφάνιση Γρήγορου Οδηγού στην 1η εκκίνηση, αφού ολοκληρωθεί το Intro Overlay
    Future.delayed(const Duration(milliseconds: 3100), () {
      if (mounted) {
        QuickTourSheet.showIfFirstLaunch(context);
      }
    });
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _showLanguagePicker(BuildContext context, AppLocalizations l10n) {
    final currentCode = ref.read(localeProvider).languageCode;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    Widget buildList(BuildContext ctx) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: _supportedLanguages.map((lang) {
          final isSelected = lang.code == currentCode;
          return ListTile(
            leading: CountryFlag.fromCountryCode(
              lang.countryCode,
              theme: const ImageTheme(
                width: 26,
                height: 19,
                shape: RoundedRectangle(4),
              ),
            ),
            title: Text(
              lang.label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: isSelected
                ? Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary)
                : null,
            onTap: () {
              ref.read(localeProvider.notifier).setLocale(Locale(lang.code));
              Navigator.of(ctx).pop();
            },
          );
        }).toList(),
      );
    }

    if (isDesktop) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.languageTitle),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          content: SizedBox(width: 280, child: buildList(ctx)),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.languageTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              buildList(ctx),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _seedSamplePlants(AppLocalizations l10n) async {
    final now = DateTime.now();
    final notifier = ref.read(plantListProvider.notifier);

    final samples = [
      Plant(
        id: 'demo_pothos_${now.millisecondsSinceEpoch}',
        name: l10n.samplePothosName,
        species: 'Epipremnum aureum',
        wateringIntervalDays: 7,
        lastWatered: now.subtract(const Duration(days: 7)),
        location: PlantLocation.livingRoom,
        isSmartMode: true,
        plantType: 'foliage_tropical',
        potType: 'plastic',
        potVolumeLiters: 4.0,
        soilType: 'peat_heavy',
        wateringsSinceLastFeed: 3,
      ),
      Plant(
        id: 'demo_monstera_${now.millisecondsSinceEpoch + 1}',
        name: l10n.sampleMonsteraName,
        species: 'Monstera deliciosa',
        wateringIntervalDays: 8,
        lastWatered: now.subtract(const Duration(days: 3)),
        location: PlantLocation.livingRoom,
        isSmartMode: true,
        plantType: 'foliage_tropical',
        potType: 'terracotta',
        potVolumeLiters: 10.0,
        soilType: 'balanced_potting',
        wateringsSinceLastFeed: 1,
      ),
      Plant(
        id: 'demo_pancratium_${now.millisecondsSinceEpoch + 2}',
        name: l10n.sampleSeaDaffodilName,
        species: 'Pancratium maritimum',
        wateringIntervalDays: 10,
        lastWatered: now.subtract(const Duration(days: 5)),
        location: PlantLocation.balconySouth,
        isSmartMode: true,
        plantType: 'flowering_bulb',
        potType: 'terracotta',
        potVolumeLiters: 8.0,
        soilType: 'sandy_coastal',
        wateringsSinceLastFeed: 0,
      ),
    ];

    for (final p in samples) {
      await notifier.addPlant(p);
    }
  }

  void _openAddPlantModal(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;
    final l10n = AppLocalizations.of(context)!;

    void handleSave(Plant plant) {
      ref.read(plantListProvider.notifier).addPlant(plant);
      showAppSnackBar('${plant.name}: ${l10n.savePlant}');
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
            child: AddPlantSheet(onSave: handleSave),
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
      builder: (ctx) => AddPlantSheet(onSave: handleSave),
    );
  }

  void _waterWithSnackbar(
    BuildContext context,
    Plant plant,
    AppLocalizations l10n,
  ) {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      HapticFeedback.mediumImpact();
    }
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

  Future<void> _waterAllThirsty(
    BuildContext context,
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
  Widget build(BuildContext context) {
    ref.watch(weatherProvider);
    final allPlants = ref.watch(plantListProvider);
    final plants = ref.watch(filteredPlantsProvider);
    final activeFilter = ref.watch(plantFilterProvider);
    final activeSort = ref.watch(plantSortProvider);
    final currentLocale = ref.watch(localeProvider);
    final cardLayout = ref.watch(userPreferencesProvider).cardLayout;
    final isGridView = cardLayout == PlantCardLayout.grid;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;
    final thirstyPlants = plants.where((p) => p.needsWater).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            if (!isDesktop) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  width: 28,
                  height: 28,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 28,
                    height: 28,
                    color: const Color(0xFF2E7D32),
                    child: const Icon(Icons.eco, size: 18, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                l10n.myPlants,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          // 1. Εναλλαγή Προβολής (Λίστα / Κάρτες Πλέγματος) με αποθήκευση προτίμησης
          IconButton(
            icon: Icon(
              isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined,
            ),
            tooltip: isGridView ? l10n.listViewTooltip : l10n.gridViewTooltip,
            onPressed: () {
              ref
                  .read(userPreferencesProvider.notifier)
                  .setCardLayout(
                    isGridView ? PlantCardLayout.list : PlantCardLayout.grid,
                  );
            },
          ),

          // Σε Desktop/Tablet δείχνουμε απλωμένα Γλώσσα, Θέμα, Ταξινόμηση, Οδηγό & Πληροφορίες
          if (isDesktop) ...[
            Builder(
              builder: (context) {
                final currentLang = _supportedLanguages.firstWhere(
                  (l) => l.code == currentLocale.languageCode,
                  orElse: () => _supportedLanguages.first,
                );
                return TextButton.icon(
                  onPressed: () => _showLanguagePicker(context, l10n),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(52, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: CountryFlag.fromCountryCode(
                    currentLang.countryCode,
                    theme: const ImageTheme(
                      width: 20,
                      height: 15,
                      shape: RoundedRectangle(3),
                    ),
                  ),
                  label: Text(
                    currentLocale.languageCode.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
              tooltip: isDark ? l10n.lightModeTooltip : l10n.darkModeTooltip,
              onPressed: () {
                ref
                    .read(userPreferencesProvider.notifier)
                    .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
              },
            ),
            PopupMenuButton<PlantSort>(
              icon: const Icon(Icons.sort),
              tooltip: l10n.sortTooltip,
              onSelected: (sort) {
                ref.read(plantSortProvider.notifier).setSort(sort);
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: PlantSort.needsWaterFirst,
                  child: Row(
                    children: [
                      Icon(
                        Icons.water_drop,
                        size: 18,
                        color: activeSort == PlantSort.needsWaterFirst
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(l10n.sortNeedsWater),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: PlantSort.nameAsc,
                  child: Row(
                    children: [
                      Icon(
                        Icons.sort_by_alpha,
                        size: 18,
                        color: activeSort == PlantSort.nameAsc
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(l10n.sortName),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: PlantSort.recentlyWatered,
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        size: 18,
                        color: activeSort == PlantSort.recentlyWatered
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(l10n.sortRecent),
                    ],
                  ),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: l10n.tourTitle,
              onPressed: () => QuickTourSheet.show(context),
            ),
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: l10n.aboutTitle,
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const AboutScreen()));
              },
            ),
          ],

          // 2. Κουμπί Λογαριασμού / Cloud Sync
          Consumer(
            builder: (context, ref, _) {
              final user = ref.watch(authStateProvider).value;
              final profileData = ref.watch(userProfileProvider).value;
              final isLinked = user != null && !user.isAnonymous;

              final effectivePhoto =
                  (profileData?['photoData'] as String?) ?? user?.photoURL;
              final effectiveName =
                  (profileData?['displayName'] as String?) ??
                  user?.displayName ??
                  user?.email;

              final avatarProvider = isLinked
                  ? ImageHelper.getImageProvider(effectivePhoto)
                  : null;

              return IconButton(
                icon: avatarProvider != null
                    ? CircleAvatar(radius: 14, backgroundImage: avatarProvider)
                    : Icon(
                        isLinked
                            ? Icons.account_circle
                            : Icons.account_circle_outlined,
                        color: isLinked
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                tooltip: isLinked ? effectiveName : l10n.authTitle,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          isLinked ? const AccountScreen() : const AuthScreen(),
                    ),
                  );
                },
              );
            },
          ),

          // 3. Σε Κινητά: Overflow Menu (⋮) για Θέμα, Γλώσσα, Οδηγό & Πληροφορίες
          if (!isDesktop)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              tooltip: l10n.moreTooltip,
              onSelected: (value) {
                if (value == 'theme') {
                  ref
                      .read(userPreferencesProvider.notifier)
                      .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
                } else if (value == 'locale') {
                  _showLanguagePicker(context, l10n);
                } else if (value == 'tour') {
                  QuickTourSheet.show(context);
                } else if (value == 'about') {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'theme',
                  child: Row(
                    children: [
                      Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(isDark ? l10n.lightModeMenu : l10n.darkModeMenu),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'locale',
                  child: Row(
                    children: [
                      CountryFlag.fromCountryCode(
                        _supportedLanguages
                            .firstWhere(
                              (l) => l.code == currentLocale.languageCode,
                              orElse: () => _supportedLanguages.first,
                            )
                            .countryCode,
                        theme: const ImageTheme(
                          width: 20,
                          height: 15,
                          shape: RoundedRectangle(3),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${l10n.languageMenu} (${currentLocale.languageCode.toUpperCase()})',
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'tour',
                  child: Row(
                    children: [
                      const Icon(Icons.help_outline, size: 20),
                      const SizedBox(width: 10),
                      Text(l10n.tourTitle),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'about',
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, size: 20),
                      const SizedBox(width: 10),
                      Text(l10n.aboutTitle),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: CustomScrollView(
            slivers: [
              // 1. Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: SearchBar(
                    hintText: l10n.searchHint,
                    leading: const Icon(Icons.search),
                    elevation: const WidgetStatePropertyAll(0),
                    backgroundColor: WidgetStatePropertyAll(
                      Theme.of(context).colorScheme.surface,
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade300,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      ref.read(searchQueryProvider.notifier).setQuery(value);
                    },
                  ),
                ),
              ),

              // 2. Filter Chips + Sort (σε Mobile)
              SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 6.0,
                    ),
                    child: Row(
                      children: [
                        FilterChip(
                          label: Text(l10n.filterAll),
                          selected: activeFilter == PlantFilter.all,
                          onSelected: (_) {
                            ref
                                .read(plantFilterProvider.notifier)
                                .setFilter(PlantFilter.all);
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: Text(l10n.filterThirsty),
                          selected: activeFilter == PlantFilter.needsWater,
                          selectedColor: isDark
                              ? Colors.orange.shade900.withValues(alpha: 0.4)
                              : Colors.orange.shade100,
                          onSelected: (_) {
                            ref
                                .read(plantFilterProvider.notifier)
                                .setFilter(PlantFilter.needsWater);
                          },
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: Text(l10n.filterOk),
                          selected: activeFilter == PlantFilter.ok,
                          selectedColor: isDark
                              ? Colors.green.shade900.withValues(alpha: 0.4)
                              : Colors.green.shade100,
                          onSelected: (_) {
                            ref
                                .read(plantFilterProvider.notifier)
                                .setFilter(PlantFilter.ok);
                          },
                        ),
                        if (!isDesktop) ...[
                          const SizedBox(width: 8),
                          PopupMenuButton<PlantSort>(
                            onSelected: (sort) {
                              ref
                                  .read(plantSortProvider.notifier)
                                  .setSort(sort);
                            },
                            itemBuilder: (ctx) => [
                              PopupMenuItem(
                                value: PlantSort.needsWaterFirst,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.water_drop,
                                      size: 18,
                                      color:
                                          activeSort ==
                                              PlantSort.needsWaterFirst
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(l10n.sortNeedsWater),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: PlantSort.nameAsc,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.sort_by_alpha,
                                      size: 18,
                                      color: activeSort == PlantSort.nameAsc
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(l10n.sortName),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: PlantSort.recentlyWatered,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.history,
                                      size: 18,
                                      color:
                                          activeSort ==
                                              PlantSort.recentlyWatered
                                          ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                          : Colors.grey,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(l10n.sortRecent),
                                  ],
                                ),
                              ),
                            ],
                            child: Chip(
                              avatar: const Icon(Icons.sort, size: 16),
                              label: Text(
                                l10n.sortTooltip,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // 3. Κάρτα Καιρού & 6ήμερης Πρόγνωσης
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: WeatherForecastCard(),
                ),
              ),

              // 4. Banner «Πότισμα όλων»
              if (thirstyPlants.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.orange.shade900.withValues(alpha: 0.25)
                            : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? Colors.orange.shade700.withValues(alpha: 0.6)
                              : Colors.orange.shade200,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.water_drop,
                            size: 20,
                            color: isDark
                                ? Colors.orange.shade300
                                : Colors.orange.shade800,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.thirstyCountText(thirstyPlants.length),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.orange.shade200
                                    : Colors.orange.shade900,
                              ),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            onPressed: () =>
                                _waterAllThirsty(context, thirstyPlants, l10n),
                            icon: const Icon(Icons.done_all, size: 16),
                            label: Text(
                              l10n.waterAllBtn(thirstyPlants.length),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // 5. Λίστα, Πλέγμα ή Welcome Empty State
              if (plants.isEmpty && allPlants.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    child: _buildWelcomeEmptyState(context, isDark, l10n),
                  ),
                )
              else if (plants.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.yard_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noPlantsFound,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (isGridView)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 260,
                          mainAxisExtent: 265,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildPlantGridCard(context, plants[index], l10n),
                      childCount: plants.length,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildPlantCard(context, plants[index]),
                      childCount: plants.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddPlantModal(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.newPlant),
      ),
    );
  }

  /// Κάρτα Καλωσορίσματος & Γρήγορης Εκκίνησης όταν δεν υπάρχουν ακόμα φυτά
  Widget _buildWelcomeEmptyState(
    BuildContext context,
    bool isDark,
    AppLocalizations l10n,
  ) {
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.green.shade200,
        ),
      ),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.eco_rounded, size: 30, color: primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.welcomeTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.welcomeSubtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _WelcomeStepRow(number: '1', text: l10n.welcomeStep1),
            const SizedBox(height: 10),
            _WelcomeStepRow(number: '2', text: l10n.welcomeStep2),
            const SizedBox(height: 10),
            _WelcomeStepRow(number: '3', text: l10n.welcomeStep3),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _openAddPlantModal(context),
              icon: const Icon(Icons.add),
              label: Text(
                l10n.welcomeAddFirstBtn,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _seedSamplePlants(l10n),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: Text(l10n.welcomeTryDemoBtn),
            ),
          ],
        ),
      ),
    );
  }

  /// Κάθετη Κάρτα για το Πλέγμα (Grid View)
  Widget _buildPlantGridCard(
    BuildContext context,
    Plant plant,
    AppLocalizations l10n,
  ) {
    final needsWater = plant.needsWater;
    final imageProvider = ImageHelper.getImageProvider(plant.imageUrl);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final langCode = Localizations.localeOf(context).languageCode;
    final needsFeed =
        plant.isSmartMode &&
        plant.evaluateFertilizer(languageCode: langCode).shouldFertilize;

    final statusColor = needsWater
        ? (isDark ? Colors.orange.shade300 : Colors.orange.shade800)
        : (isDark ? Colors.green.shade300 : Colors.green.shade700);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: needsWater
              ? (isDark ? Colors.orange.shade700 : Colors.orange.shade300)
              : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
          width: needsWater ? 1.5 : 1.0,
        ),
      ),
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => PlantDetailScreen(plantId: plant.id),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Επάνω τμήμα: Φωτογραφία ή Εικονίδιο + Badge Τοποθεσίας
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'plant_image_${plant.id}',
                    child: imageProvider != null
                        ? Image(image: imageProvider, fit: BoxFit.cover)
                        : Container(
                            color: needsWater
                                ? (isDark
                                      ? Colors.orange.shade900.withValues(
                                          alpha: 0.25,
                                        )
                                      : Colors.orange.shade50)
                                : (isDark
                                      ? Colors.green.shade900.withValues(
                                          alpha: 0.25,
                                        )
                                      : Colors.green.shade50),
                            child: Center(
                              child: Icon(
                                Icons.local_florist,
                                size: 42,
                                color: statusColor,
                              ),
                            ),
                          ),
                  ),
                  // Badge χώρου πάνω αριστερά
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark ? Colors.black : Colors.white)
                            .withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            plant.location.icon,
                            size: 12,
                            color: isDark
                                ? Colors.grey.shade200
                                : Colors.grey.shade800,
                          ),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Text(
                              plant.location.localizedLabel(context),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? Colors.grey.shade200
                                    : Colors.grey.shade800,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (plant.isSmartMode)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (isDark ? Colors.black : Colors.white)
                              .withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 13,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            if (needsFeed) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.science_rounded,
                                size: 13,
                                color: Colors.amber.shade700,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Κάτω τμήμα: Πληροφορίες & Πότισμα
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.localizedName(context),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plant.species.isNotEmpty ? plant.species : '—',
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: isDark
                            ? Colors.grey.shade400
                            : Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: plant.hydrationLevel,
                        minHeight: 5,
                        backgroundColor: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          plant.hydrationLevel < 0.25
                              ? Colors.red.shade400
                              : plant.hydrationLevel < 0.55
                              ? Colors.orange.shade400
                              : Colors.green.shade500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            needsWater
                                ? l10n.needsWater
                                : l10n.nextWateringIn(plant.daysUntilWatering),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: IconButton.filledTonal(
                            padding: EdgeInsets.zero,
                            iconSize: 18,
                            onPressed: () =>
                                _waterWithSnackbar(context, plant, l10n),
                            icon: const Icon(Icons.water_drop_outlined),
                            tooltip: l10n.water,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Οριζόντια Κάρτα για την Προβολή Λίστας (List View)
  Widget _buildPlantCard(BuildContext context, Plant plant) {
    final needsWater = plant.needsWater;
    final imageProvider = ImageHelper.getImageProvider(plant.imageUrl);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final langCode = Localizations.localeOf(context).languageCode;
    final needsFeed =
        plant.isSmartMode &&
        plant.evaluateFertilizer(languageCode: langCode).shouldFertilize;

    return Dismissible(
      key: Key('dismissible_${plant.id}'),
      direction: DismissDirection.horizontal,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2E7D32),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            const Icon(Icons.water_drop, color: Colors.white, size: 28),
            const SizedBox(width: 8),
            Text(
              l10n.water,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              l10n.delete,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.delete_outline, color: Colors.white, size: 28),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          _waterWithSnackbar(context, plant, l10n);
          return false;
        }

        if (direction == DismissDirection.endToStart) {
          if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
            HapticFeedback.heavyImpact();
          }

          final bool? shouldDelete = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text(l10n.deletePlant),
              content: Text(l10n.confirmDelete(plant.localizedName(context))),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(l10n.delete),
                ),
              ],
            ),
          );

          if (shouldDelete == true) {
            final deletedName = plant.localizedName(context);
            ref.read(plantListProvider.notifier).deletePlant(plant.id);
            showAppSnackBar('${l10n.deletePlant}: $deletedName');
            return true;
          }
          return false;
        }

        return false;
      },
      child: Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: needsWater
                ? (isDark ? Colors.orange.shade700 : Colors.orange.shade300)
                : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
            width: needsWater ? 1.5 : 1.0,
          ),
        ),
        color: Theme.of(context).colorScheme.surface,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (ctx) => PlantDetailScreen(plantId: plant.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Hero(
                  tag: 'plant_image_${plant.id}',
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: needsWater
                        ? (isDark
                              ? Colors.orange.shade900.withValues(alpha: 0.3)
                              : Colors.orange.shade50)
                        : (isDark
                              ? Colors.green.shade900.withValues(alpha: 0.3)
                              : Colors.green.shade50),
                    backgroundImage: imageProvider,
                    child: imageProvider == null
                        ? Icon(
                            Icons.local_florist,
                            size: 30,
                            color: needsWater
                                ? (isDark
                                      ? Colors.orange.shade300
                                      : Colors.orange.shade800)
                                : (isDark
                                      ? Colors.green.shade300
                                      : Colors.green.shade700),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              plant.localizedName(context),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (needsFeed)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Tooltip(
                                message: l10n.fertilizerDueTooltip,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.amber.shade900.withValues(
                                            alpha: 0.4,
                                          )
                                        : Colors.amber.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.science_rounded,
                                        size: 13,
                                        color: isDark
                                            ? Colors.amber.shade300
                                            : Colors.amber.shade900,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'NPK',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.amber.shade200
                                              : Colors.amber.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (plant.isSmartMode)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              plant.species.isNotEmpty ? plant.species : '—',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  plant.location.icon,
                                  size: 13,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade700,
                                ),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 115,
                                  ),
                                  child: Text(
                                    plant.location.localizedLabel(context),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.grey.shade300
                                          : Colors.grey.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: plant.hydrationLevel,
                          minHeight: 6,
                          backgroundColor: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            plant.hydrationLevel < 0.25
                                ? Colors.red.shade400
                                : plant.hydrationLevel < 0.55
                                ? Colors.orange.shade400
                                : Colors.green.shade500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            needsWater
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_outline,
                            size: 16,
                            color: needsWater
                                ? (isDark
                                      ? Colors.orange.shade300
                                      : Colors.orange.shade800)
                                : (isDark
                                      ? Colors.green.shade300
                                      : Colors.green.shade700),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              needsWater
                                  ? l10n.needsWater
                                  : l10n.nextWateringIn(
                                      plant.daysUntilWatering,
                                    ),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: needsWater
                                    ? (isDark
                                          ? Colors.orange.shade300
                                          : Colors.orange.shade800)
                                    : (isDark
                                          ? Colors.green.shade300
                                          : Colors.green.shade700),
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
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => _waterWithSnackbar(context, plant, l10n),
                  icon: const Icon(Icons.water_drop_outlined),
                  tooltip: l10n.water,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeStepRow extends StatelessWidget {
  final String number;
  final String text;

  const _WelcomeStepRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: isDark ? 0.25 : 0.14),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              height: 1.35,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
            ),
          ),
        ),
      ],
    );
  }
}
