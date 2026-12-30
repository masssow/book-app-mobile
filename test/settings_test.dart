import 'package:ax_reader/controllers/learning_controller.dart';
import 'package:ax_reader/controllers/locale_controller.dart';
import 'package:ax_reader/controllers/settings_controller.dart';
import 'package:ax_reader/main.dart';
import 'package:ax_reader/pages/settings_page.dart';
import 'package:ax_reader/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('les réglages sont conservés et la taille reste dans les bornes', () async {
    final settings = SettingsController();
    await settings.load();
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.textScale, 1);

    await settings.setThemeMode(ThemeMode.light);
    await settings.setTextScale(9);

    final reloaded = SettingsController();
    await reloaded.load();
    expect(reloaded.themeMode, ThemeMode.light);
    expect(reloaded.textScale, SettingsController.maxTextScale);
  });

  testWidgets('le thème et la langue changent sur le champ', (tester) async {
    SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});
    await tester.pumpWidget(
      MuslimBookApp(settings: SettingsController(), locale: LocaleController()),
    );
    await tester.pumpAndSettle();
    navigatorKey.currentState!.push(
      MaterialPageRoute(builder: (_) => const SettingsPage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clair'));
    await tester.pumpAndSettle();
    expect(
      tester.element(find.text('Réglages')).colors.background,
      AppColors.light.background,
    );

    await tester.ensureVisible(find.text('Español'));
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustes'), findsOneWidget);
  });

  testWidgets('les réglages tiennent sur petit écran en grand texte', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LearningController()),
          ChangeNotifierProvider(create: (_) => LocaleController()),
          ChangeNotifierProvider(create: (_) => SettingsController()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
