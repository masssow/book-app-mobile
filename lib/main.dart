import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'controllers/learning_controller.dart';
import 'controllers/locale_controller.dart';
import 'controllers/settings_controller.dart';
import 'pages/home_page.dart';
import 'pages/nafila_detail_page.dart';
import 'pages/onboarding_page.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_motion.dart';
import 'theme/app_theme.dart';
import 'utils/route_observer.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Ne bloque pas le premier affichage : Firebase et les notifications
      // s'initialisent en arrière-plan pendant que l'UI est déjà visible.
      unawaited(_initBackgroundServices());

      // Lus avant le premier affichage, sinon l'app s'ouvrirait un instant
      // dans le mauvais thème ou la mauvaise langue.
      final settings = SettingsController();
      final locale = LocaleController();
      await Future.wait([settings.load(), locale.load()]);

      runApp(MuslimBookApp(settings: settings, locale: locale));
    },
    (error, stack) {
      // Crashlytics n'existe pas sur le web.
      if (kIsWeb) {
        log('Erreur non interceptée', error: error, stackTrace: stack);
        return;
      }
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

Future<void> _initBackgroundServices() async {
  // Ni Crashlytics ni rappels programmés dans la version web (iPhone).
  if (kIsWeb) return;

  try {
    await Firebase.initializeApp();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  } catch (e) {
    // Pas de Firebase configuré (ex. build iOS sans config) : on continue sans crash reporting.
    log('Firebase init failed: $e');
  }

  await NotificationService.init();
  NotificationService.onNotificationTap = _openNafila;

  // App fermée : le tap sur la notification l'a lancée, sans passer par
  // onNotificationTap.
  final launchIndex = await NotificationService.getLaunchNightIndex();
  if (launchIndex != null) _openNafila(launchIndex);

  // À chaque ouverture de l'app, on reprogramme les notifications restantes
  // si besoin.
  unawaited(NotificationService.rescheduleFromStorage());
}

void _openNafila(int nightIndex) {
  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => NafilaDetailPage(index: nightIndex)),
  );
}

class MuslimBookApp extends StatelessWidget {
  final SettingsController settings;
  final LocaleController locale;

  const MuslimBookApp({
    super.key,
    required this.settings,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LearningController()..load()),
        ChangeNotifierProvider.value(value: locale),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: Consumer2<SettingsController, LocaleController>(
        builder:
            (context, settings, locale, home) => MaterialApp(
              navigatorKey: navigatorKey,
              navigatorObservers: [routeObserver],
              title: 'Khouratoul Ayni',
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              themeAnimationDuration: AppMotion.medium,
              locale: Locale(locale.languageCode),
              supportedLocales: const [Locale('fr'), Locale('es')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              // Pour les écrans sans AppBar.
              builder:
                  (context, child) => AnnotatedRegion(
                    value: AppTheme.overlayStyle(Theme.of(context).brightness),
                    child: child!,
                  ),
              home: home,
            ),
        child: FutureBuilder<bool>(
          future: StorageService.getHasSeenOnboarding(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              // Même fond que l'écran de lancement : pas de clignotement.
              return const Scaffold();
            }
            return snapshot.data! ? const HomePage() : const OnboardingPage();
          },
        ),
      ),
    );
  }
}
