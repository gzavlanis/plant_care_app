// lib/screens/about_screen.dart
import 'package:material_ui/material_ui.dart';

import '../services/smart_watering_engine.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isGreek = Localizations.localeOf(context).languageCode == 'el';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isGreek ? 'Σχετικά με την εφαρμογή' : 'About App',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              // 1. Header Card με Logo & Έκδοση
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 26,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.22),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/images/app_logo.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: const Color(0xFF2E7D32),
                              child: const Icon(
                                Icons.eco_rounded,
                                size: 44,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Plant Tracker',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Smart Botanical Care • v1.1.0',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isGreek
                            ? 'Έξυπνη διαχείριση ποτίσματος, λίπανσης και μικροκλίματος για φυτά εσωτερικού χώρου, μπαλκονιού και κήπου.'
                            : 'Smart watering, fertilizing, and microclimate management for indoor, balcony, and garden plants.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.4,
                          color: isDark
                              ? Colors.grey.shade300
                              : Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 2. Βασικά Χαρακτηριστικά
              Text(
                isGreek ? 'Βασικές Δυνατότητες' : 'Key Features',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _FeatureTile(
                icon: Icons.auto_awesome,
                color: Colors.green,
                title: isGreek
                    ? 'Smart Watering Engine'
                    : 'Smart Watering Engine',
                subtitle: isGreek
                    ? 'Υπολογίζει τις ημέρες ποτίσματος βάσει εξατμισοδιαπνοής (ET₀), διάρκειας ημέρας, υλικού/όγκου γλάστρας, υποστρώματος και εποχικού ληθάργου.'
                    : 'Calculates watering intervals using evapotranspiration (ET₀), daylight hours, pot material/volume, substrate, and seasonal dormancy.',
              ),
              _FeatureTile(
                icon: Icons.umbrella_rounded,
                color: Colors.blue,
                title: isGreek
                    ? 'Live Καιρός & Πίστωση Βροχής'
                    : 'Live Weather & Rainwater Offset',
                subtitle: isGreek
                    ? 'Προσαρμόζει αυτόματα το πρόγραμμα για ακάλυπτα εξωτερικά φυτά όταν προβλέπεται βροχή και προειδοποιεί για παγετό ή καύσωνα.'
                    : 'Automatically offsets intervals for unsheltered outdoor plants on forecasted rain and alerts for frost or heatwaves.',
              ),
              _FeatureTile(
                icon: Icons.science_rounded,
                color: Colors.amber.shade700,
                title: isGreek
                    ? 'Έξυπνος Οδηγός Λίπανσης (NPK)'
                    : 'Smart Fertilizer Engine (NPK)',
                subtitle: isGreek
                    ? 'Ειδοποιεί πότε απαιτείται λίπανση ανά κατηγορία φυτού και παγώνει τη λίπανση σε λήθαργο ή ακραία ζέστη.'
                    : 'Tracks feeding cycles per plant category and pauses fertilizing during dormancy or extreme heat.',
              ),
              _FeatureTile(
                icon: Icons.tune_rounded,
                color: Colors.teal,
                title: isGreek
                    ? 'Αυτο-βαθμονόμηση & Βοτανική Βάση'
                    : 'Adaptive Calibration & Botanical Lookup',
                subtitle: isGreek
                    ? 'Βελτιώνει σταδιακά τη βασική συχνότητα από το ιστορικό ποτισμάτων σου και προσυμπληρώνει παραμέτρους ανά επιστημονικό είδος.'
                    : 'Refines base intervals from your watering history and auto-fills presets from botanical species.',
              ),
              _FeatureTile(
                icon: Icons.cloud_sync_outlined,
                color: Colors.indigo,
                title: isGreek
                    ? 'Υβριδικός Συγχρονισμός (Offline + Cloud)'
                    : 'Hybrid Sync (Offline + Cloud)',
                subtitle: isGreek
                    ? 'Άμεση τοπική αποθήκευση χωρίς καθυστέρηση και προαιρετικός συγχρονισμός σε πολλές συσκευές μέσω λογαριασμού.'
                    : 'Instant offline-first local cache with optional multi-device cloud synchronization.',
              ),
              const SizedBox(height: 16),

              // 3. Χρήσιμες Ενέργειες (Οδηγός Smart Engine & Άδειες)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.menu_book_outlined, color: primary),
                      title: Text(
                        isGreek
                            ? 'Πώς λειτουργεί το Smart Engine'
                            : 'How Smart Engine Works',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => SmartWateringEngine.showInfoSheet(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(
                        isGreek
                            ? 'Άδειες Ανοιχτού Κώδικα'
                            : 'Open Source Licenses',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'Plant Tracker',
                        applicationVersion: '1.1.0',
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
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _FeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
