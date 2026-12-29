import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/learning_controller.dart';
import 'controllers/locale_controller.dart';
import 'pages/home_page.dart';
import 'pages/nafila_detail_page.dart';
import 'pages/onboarding_page.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// Point d'entrée Dart headless déclenché par `BootReceiver` (Android) au
/// redémarrage du téléphone, pour reprogrammer les notifications de nafilas
/// si une date de Ramadan est enregistrée.
@pragma('vm:entry-point')
void rescheduleReminders() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await NotificationService.rescheduleFromStorage();
}

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      // Ne bloque pas le premier affichage : Firebase et les notifications
      // s'initialisent en arrière-plan pendant que l'UI est déjà visible.
      unawaited(_initBackgroundServices());

      runApp(const MuslimBookApp());
    },
    (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

Future<void> _initBackgroundServices() async {
  try {
    await Firebase.initializeApp();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  } catch (e) {
    // Pas de Firebase configuré (ex. build iOS sans config) : on continue sans crash reporting.
    log('Firebase init failed: $e');
  }

  await NotificationService.init();
  NotificationService.onNotificationTap = (nightIndex) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => NafilaDetailPage(index: nightIndex)),
    );
  };
  // Couvre le cas d'un redémarrage du téléphone : à chaque ouverture de
  // l'app, on reprogramme les notifications restantes si besoin.
  unawaited(NotificationService.rescheduleFromStorage());
}

class MuslimBookApp extends StatelessWidget {
  const MuslimBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LearningController()..load()),
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Khouratoul Ayni',
        theme: AppTheme.theme,
        home: FutureBuilder<bool>(
          future: StorageService.getHasSeenOnboarding(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Scaffold(
                backgroundColor: AppTheme.background,
                body: Center(
                  child: CircularProgressIndicator(color: AppTheme.gold),
                ),
              );
            }
            return snapshot.data! ? const HomePage() : const OnboardingPage();
          },
        ),
      ),
    );
  }
}
