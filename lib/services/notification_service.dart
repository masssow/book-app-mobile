import 'dart:developer';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/nafilas.dart';
import 'storage_service.dart';

/// Programme et reprogramme les notifications quotidiennes du nafila de
/// Ramadan. Les ids de notification vont de 2000 à 2000+n (un par nuit),
/// distincts de tout autre usage futur de flutter_local_notifications.
class NotificationService {
  static const _channelId = 'ramadan_nafilas';
  static const _channelName = 'Nafilas de Ramadan';
  static const _idBase = 2000;
  static const _hour = 20;
  static const _minute = 0;

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  /// Callback appelé quand l'utilisateur tape sur une notification, avec
  /// l'index (0-based) de la nuit dans [nafilaList]. Défini par l'UI
  /// (main.dart) pour naviguer vers le détail correspondant.
  static void Function(int nightIndex)? onNotificationTap;

  static Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      // DateTime.now().timeZoneName renvoie une abréviation (ex. "CEST"), pas
      // un identifiant IANA reconnu par le package timezone : on utilise
      // flutter_timezone qui interroge la plateforme pour le vrai nom
      // (ex. "Europe/Paris"). Sans ça, tz.local reste sur UTC en silence et
      // les notifications se programment à la mauvaise heure.
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (e) {
      log('NotificationService: échec de résolution du fuseau horaire, repli sur UTC : $e');
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        final index = int.tryParse(response.payload ?? '');
        if (index != null) {
          onNotificationTap?.call(index);
        }
      },
    );

    _initialized = true;
  }

  static Future<void> requestPermission() async {
    await init();
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Annule tout, puis reprogramme une notification par nuit restante à
  /// partir de [startDate] (date de début du Ramadan, jour de la "veille").
  /// Retourne le nombre de notifications programmées et la date du prochain
  /// rappel, pour permettre à l'appelant de signaler un échec (ex. 0 malgré
  /// une date valide dans le futur) ou d'informer l'utilisateur que le
  /// rappel du soir même a été sauté car 20h est déjà passé.
  static Future<ScheduleResult> scheduleRamadanNotifications(
    DateTime startDate,
  ) async {
    await init();
    await cancelAll();

    final now = DateTime.now();
    var scheduledCount = 0;
    DateTime? nextFireDate;

    for (var i = 0; i < nafilaList.length; i++) {
      // La nuit i a lieu le soir du jour (startDate + i).
      final day = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
      ).add(Duration(days: i));
      final fireDate = DateTime(day.year, day.month, day.day, _hour, _minute);

      if (fireDate.isBefore(now)) continue;

      final nafila = nafilaList[i];

      try {
        await _plugin.zonedSchedule(
          _idBase + i,
          nafila['night'],
          'Nafila du soir : touchez pour lire',
          tz.TZDateTime.from(fireDate, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: '$i',
        );
        scheduledCount++;
        nextFireDate ??= fireDate;
      } catch (e) {
        log('NotificationService.scheduleRamadanNotifications failed for night $i: $e');
      }
    }

    final pending = await _plugin.pendingNotificationRequests();
    log('NotificationService: $scheduledCount notification(s) programmée(s), ${pending.length} en attente côté système.');

    return ScheduleResult(count: scheduledCount, nextFireDate: nextFireDate);
  }

  static Future<void> cancelAll() async {
    for (var i = 0; i < nafilaList.length; i++) {
      await _plugin.cancel(_idBase + i);
    }
  }

  /// À appeler au démarrage de l'app (et au boot via [rescheduleReminders]
  /// dans main.dart) : si une date de Ramadan est enregistrée et que des
  /// nuits restent à venir, reprogramme les notifications.
  static Future<void> rescheduleFromStorage() async {
    final startDate = await StorageService.getRamadanStartDate();
    if (startDate == null) return;

    final lastNightDate = startDate.add(Duration(days: nafilaList.length - 1));
    if (DateTime.now().isAfter(lastNightDate.add(const Duration(days: 1)))) {
      // Ramadan (tel qu'enregistré) est terminé, rien à reprogrammer.
      return;
    }

    await scheduleRamadanNotifications(startDate);
  }
}

class ScheduleResult {
  final int count;
  final DateTime? nextFireDate;

  const ScheduleResult({required this.count, required this.nextFireDate});
}
