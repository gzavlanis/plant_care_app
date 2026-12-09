// lib/widgets/quick_tour_sheet.dart
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/generated/app_localizations.dart';

class QuickTourSheet extends StatefulWidget {
  const QuickTourSheet({super.key});

  static const String _prefsKey = 'has_seen_quick_tour_v1';

  /// Εμφανίζει τον οδηγό μόνο στην πρώτη εκκίνηση της εφαρμογής
  static Future<void> showIfFirstLaunch(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(_prefsKey) ?? false;
    if (seen || !context.mounted) return;

    await prefs.setBool(_prefsKey, true);
    if (!context.mounted) return;
    await show(context);
  }

  /// Ανοίγει τον οδηγό χειροκίνητα (π.χ. από το μενού)
  static Future<void> show(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 720;

    if (isDesktop) {
      return showDialog(
        context: context,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: const QuickTourSheet(),
          ),
        ),
      );
    }

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => const QuickTourSheet(),
    );
  }

  @override
  State<QuickTourSheet> createState() => _QuickTourSheetState();
}

class _QuickTourSheetState extends State<QuickTourSheet> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    final steps = [
      (
        icon: Icons.add_circle_outline_rounded,
        color: Colors.green,
        title: l10n.tourStep1Title,
        desc: l10n.tourStep1Desc,
      ),
      (
        icon: Icons.water_drop_rounded,
        color: Colors.blue,
        title: l10n.tourStep2Title,
        desc: l10n.tourStep2Desc,
      ),
      (
        icon: Icons.auto_awesome,
        color: Colors.amber.shade700,
        title: l10n.tourStep3Title,
        desc: l10n.tourStep3Desc,
      ),
      (
        icon: Icons.cloud_sync_outlined,
        color: Colors.indigo,
        title: l10n.tourStep4Title,
        desc: l10n.tourStep4Desc,
      ),
    ];

    final current = steps[_step];
    final isLast = _step == steps.length - 1;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  l10n.tourTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_step + 1} / ${steps.length}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey(_step),
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: current.color.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(current.icon, size: 34, color: current.color),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    current.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.desc,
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
            const SizedBox(height: 20),
            // Dots indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                steps.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _step ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _step
                        ? primary
                        : (isDark
                              ? Colors.grey.shade700
                              : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (_step > 0)
                  TextButton(
                    onPressed: () => setState(() => _step--),
                    child: Text(l10n.tourBack),
                  )
                else
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.tourSkip),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    if (isLast) {
                      Navigator.of(context).pop();
                    } else {
                      setState(() => _step++);
                    }
                  },
                  child: Text(isLast ? l10n.tourStart : l10n.tourNext),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
