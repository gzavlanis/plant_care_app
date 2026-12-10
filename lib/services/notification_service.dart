// lib/services/notification_service.dart
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool get _supportsScheduledNotifications {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
  }

  Future<void> init() async {
    // 1. Αρχικοποίηση timezones & ορισμός τοπικής ζώνης ώρας
    tz.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (e) {
      debugPrint('Timezone fallback to UTC: $e');
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      linux: LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      ),
    );

    await _notificationsPlugin.initialize(settings: initSettings);

    // 2. Αίτημα άδειας για Android 13+
    if (!kIsWeb && Platform.isAndroid) {
      final androidImplementation = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
        await androidImplementation.requestExactAlarmsPermission();
      }
    }
  }

  ({
    String immediateChannelName,
    String immediateChannelDesc,
    String scheduledChannelName,
    String scheduledChannelDesc,
    String title,
    String Function(String plantName) body,
  })
  _stringsFor(String languageCode) {
    return switch (languageCode) {
      'el' => (
        immediateChannelName: 'Υπενθυμίσεις Ποτίσματος',
        immediateChannelDesc:
            'Ειδοποιήσεις όταν κάποιο φυτό χρειάζεται πότισμα',
        scheduledChannelName: 'Προγραμματισμένα Ποτίσματα',
        scheduledChannelDesc:
            'Αυτόματες υπενθυμίσεις βάσει συχνότητας ποτίσματος',
        title: 'Ώρα για Πότισμα! 💧',
        body: (name) => 'Το φυτό "$name" χρειάζεται νερό σήμερα.',
      ),
      'fr' => (
        immediateChannelName: 'Rappels d’arrosage',
        immediateChannelDesc: 'Notifications lorsqu’une plante a besoin d’eau',
        scheduledChannelName: 'Arrosages programmés',
        scheduledChannelDesc:
            'Rappels automatiques selon le calendrier d’arrosage',
        title: 'Heure d’arroser ! 💧',
        body: (name) => 'Votre plante « $name » a besoin d’eau aujourd’hui.',
      ),
      'de' => (
        immediateChannelName: 'Gießerinnerungen',
        immediateChannelDesc:
            'Benachrichtigungen, wenn eine Pflanze Wasser braucht',
        scheduledChannelName: 'Geplante Bewässerungen',
        scheduledChannelDesc: 'Automatische Erinnerungen nach Bewässerungsplan',
        title: 'Zeit zum Gießen! 💧',
        body: (name) => 'Deine Pflanze „$name“ braucht heute Wasser.',
      ),
      'it' => (
        immediateChannelName: 'Promemoria irrigazione',
        immediateChannelDesc: 'Notifiche quando una pianta ha bisogno di acqua',
        scheduledChannelName: 'Irrigazioni programmate',
        scheduledChannelDesc:
            'Promemoria automatici in base al programma di irrigazione',
        title: 'Ora di annaffiare! 💧',
        body: (name) => 'La tua pianta "$name" ha bisogno di acqua oggi.',
      ),
      'es' => (
        immediateChannelName: 'Recordatorios de riego',
        immediateChannelDesc: 'Notificaciones cuando una planta necesita agua',
        scheduledChannelName: 'Riegos programados',
        scheduledChannelDesc:
            'Recordatorios automáticos según el calendario de riego',
        title: '¡Hora de regar! 💧',
        body: (name) => 'Tu planta "$name" necesita agua hoy.',
      ),
      _ => (
        immediateChannelName: 'Watering Reminders',
        immediateChannelDesc: 'Notifications when a plant needs watering',
        scheduledChannelName: 'Scheduled Waterings',
        scheduledChannelDesc: 'Automatic reminders based on watering schedule',
        title: 'Time to Water! 💧',
        body: (name) => 'Your plant "$name" needs water today.',
      ),
    };
  }

  // Άμεση ειδοποίηση (π.χ. δοκιμή)
  Future<void> showWateringNotification({
    required int id,
    required String plantName,
    required String message,
    String languageCode = 'en',
  }) async {
    final s = _stringsFor(languageCode);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'plant_watering_channel',
          s.immediateChannelName,
          channelDescription: s.immediateChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    const LinuxNotificationDetails linuxDetails = LinuxNotificationDetails();

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      linux: linuxDetails,
    );

    try {
      await _notificationsPlugin.show(
        id: id,
        title: s.title,
        body: '$plantName: $message',
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Notification show skipped: $e');
    }
  }

  // Προγραμματισμένη ειδοποίηση σε συγκεκριμένη μελλοντική ημερομηνία/ώρα
  Future<void> schedulePlantWatering({
    required int notificationId,
    required String plantName,
    required DateTime scheduledDate,
    String languageCode = 'en',
  }) async {
    // Το zonedSchedule δεν υποστηρίζεται σε Linux / Windows / Web
    if (!_supportsScheduledNotifications) return;

    // Αν η ημερομηνία έχει ήδη παρέλθει, δεν προγραμματίζουμε
    if (scheduledDate.isBefore(DateTime.now())) return;

    final s = _stringsFor(languageCode);
    final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    );

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'plant_scheduled_channel',
          s.scheduledChannelName,
          channelDescription: s.scheduledChannelDesc,
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    try {
      await _notificationsPlugin.zonedSchedule(
        id: notificationId,
        title: s.title,
        body: s.body(plantName),
        scheduledDate: tzScheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Exact alarm unavailable, falling back to inexact: $e');
      try {
        await _notificationsPlugin.zonedSchedule(
          id: notificationId,
          title: s.title,
          body: s.body(plantName),
          scheduledDate: tzScheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e2) {
        debugPrint('Notification schedule skipped: $e2');
      }
    }
  }

  // Ακύρωση προγραμματισμένης ειδοποίησης (π.χ. σε διαγραφή ή πότισμα)
  Future<void> cancelNotification(int id) async {
    try {
      await _notificationsPlugin.cancel(id: id);
    } catch (e) {
      debugPrint('Notification cancel skipped: $e');
    }
  }
}
