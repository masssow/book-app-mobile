import 'package:ax_reader/controllers/learning_controller.dart';
import 'package:ax_reader/controllers/locale_controller.dart';
import 'package:ax_reader/controllers/settings_controller.dart';
import 'package:ax_reader/data/chapters.dart';
import 'package:ax_reader/data/nafilas.dart';
import 'package:ax_reader/pages/home_page.dart';
import 'package:ax_reader/pages/learning_page.dart';
import 'package:ax_reader/reader/reader_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LearningController learning;

  setUp(() {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'has_requested_review': true});
    learning = LearningController();
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: learning),
          ChangeNotifierProvider(create: (_) => LocaleController()),
          ChangeNotifierProvider(create: (_) => SettingsController()),
        ],
        child: MaterialApp(key: UniqueKey(), home: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Passage touché -> titre attendu dans Ma Pratique.
  const cases = {
    ('5.ablutions', 'honsoubika'): '«LE SIWOU» (LAVAGE DE PARTIES INTIMES)',
    ('11.nodd', 'nawmi'): 'Comment appeler à la prière ?',
    ('30.nafilasRamadan', 'ahtaïnakal'): 'Dans la nuit du 1ère au 2ème',
  };
  for (final MapEntry(key: (file, words), value: title) in cases.entries) {
    testWidgets('le titre le plus proche est enregistré ($file)', (
      tester,
    ) async {
      await pumpPage(
        tester,
        ReaderPage(
          file: file,
          title: 'x',
          chapters: chapterList,
          index: chapterList.indexWhere((c) => c['file'] == file),
        ),
      );
      final passage = find.textContaining(words).first;
      await tester.ensureVisible(passage);
      await tester.pumpAndSettle();
      await tester.tap(passage);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.bookmark_add_outlined));
      await tester.pumpAndSettle();
      expect(learning.items.values.single.title, title);

      // Conservé après redémarrage, et affiché dans la liste.
      learning = LearningController();
      await learning.load();
      await pumpPage(tester, const LearningPage());
      expect(find.text(title), findsOneWidget);
    });
  }

  testWidgets('l\'accueil montre les deux derniers titres, sans doublon', (
    tester,
  ) async {
    await learning.addInvocation('a', 'A', title: 'Premier');
    await learning.addInvocation('b', 'B', sourceFile: '5.ablutions');
    await learning.addInvocation('c', 'C', title: 'Dernier');
    await learning.addInvocation('d', 'D', title: 'Dernier');
    await pumpPage(tester, const HomePage());

    expect(find.text('• Dernier'), findsOneWidget);
    // Entrée ancienne, sans titre : celui de son chapitre.
    expect(find.text('• Les ablutions'), findsOneWidget);
    expect(find.text('• Premier'), findsNothing);
  });

  testWidgets('le crédit de traduction suit la langue', (tester) async {
    final locale = LocaleController();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: learning),
          ChangeNotifierProvider.value(value: locale),
          ChangeNotifierProvider(create: (_) => SettingsController()),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('TRADUIT DU WOLOFAL'), findsOneWidget);

    await locale.setLanguage('es');
    await tester.pumpAndSettle();
    expect(find.textContaining('NOUROUL HOUDA'), findsOneWidget);
    expect(find.textContaining('WOLOFAL'), findsNothing);
  });

  for (final (daysAgo, expected) in [
    (0, nafilaList.first['night']!),
    (12, nafilaList[12]['night']!),
    (29, nafilaList.last['night']!),
    (30, 'Une prière pour chaque nuit, avec un rappel le soir'),
    (-5, 'Premier jour de Ramadan réglé au'),
  ]) {
    testWidgets('l\'accueil montre la nuit courante (début + $daysAgo j)', (
      tester,
    ) async {
      final now = DateTime.now();
      SharedPreferences.setMockInitialValues({
        'ramadan_start_date':
            DateTime(now.year, now.month, now.day - daysAgo).toIso8601String(),
      });
      await pumpPage(tester, const HomePage());
      expect(find.textContaining(expected), findsOneWidget);
    });
  }
}
