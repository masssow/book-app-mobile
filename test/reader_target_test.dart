import 'package:ax_reader/controllers/learning_controller.dart';
import 'package:ax_reader/controllers/locale_controller.dart';
import 'package:ax_reader/controllers/settings_controller.dart';
import 'package:ax_reader/data/chapters.dart';
import 'package:ax_reader/data/invocations.dart';
import 'package:ax_reader/pages/learning_page.dart';
import 'package:ax_reader/reader/reader_page.dart';
import 'package:ax_reader/widgets/soft_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LearningController learning;
  late LocaleController locale;

  setUp(() {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({'has_requested_review': true});
    learning = LearningController();
    locale = LocaleController();
  });

  /// Les chapitres de plus de 50 Ko sont lus dans un isolate, que
  /// pumpAndSettle n'attend pas.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 100; i++) {
      if (find.byType(CircularProgressIndicator).evaluate().isEmpty) break;
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: learning),
          ChangeNotifierProvider.value(value: locale),
          ChangeNotifierProvider(create: (_) => SettingsController()),
        ],
        child: MaterialApp(key: UniqueKey(), home: page),
      ),
    );
    await settle(tester);
  }

  double scrollOffset(WidgetTester tester) =>
      tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(ReaderPage),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;

  Future<void> openFromLearning(WidgetTester tester) async {
    await pumpPage(tester, const LearningPage());
    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await settle(tester);
    final top = tester.getTopLeft(find.byType(ArrivalHighlight)).dy;
    expect(top, inInclusiveRange(60, 680), reason: 'passage visible');
  }

  // Enregistre plusieurs passages en les touchant, comme un lecteur, et
  // vérifie que Ma Pratique ramène exactement à l'endroit touché.
  for (final file in [
    '12.priereRituelle',
    '11.nodd',
    '13.cinqPrieres',
    '19.leMort',
    '29.conseilPractiques',
  ]) {
    testWidgets('retour au passage exact ($file)', (tester) async {
      final index = chapterList.indexWhere((c) => c['file'] == file);
      final reader = ReaderPage(
        file: file,
        title: 'x',
        chapters: chapterList,
        index: index,
      );
      final gold = find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byWidgetPredicate(
          (w) => w is GestureDetector && w.child is Text,
        ),
      );
      await pumpPage(tester, reader);
      final count = gold.evaluate().length;
      expect(count, greaterThan(0));

      for (final n in {0, count ~/ 2, count - 1}) {
        learning = LearningController();
        await pumpPage(tester, reader);
        await tester.ensureVisible(gold.at(n));
        await tester.pumpAndSettle();
        await tester.tap(gold.at(n));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.bookmark_add_outlined));
        await tester.pumpAndSettle();
        expect(learning.items.length, 1);

        await openFromLearning(tester);
        expect(
          find.descendant(
            of: find.byType(ArrivalHighlight),
            matching: find.byWidget(gold.evaluate().elementAt(n).widget),
          ),
          findsOneWidget,
          reason: 'passage $n / $count',
        );
      }
    });
  }

  testWidgets('une entrée ancienne, sans position, retrouve son passage', (
    tester,
  ) async {
    final index = chapterList.indexWhere(
      (c) => c['file'] == '12.priereRituelle',
    );
    await pumpPage(
      tester,
      ReaderPage(
        file: '12.priereRituelle',
        title: 'x',
        chapters: chapterList,
        index: index,
      ),
    );
    final gold = find.byWidgetPredicate(
      (w) => w is GestureDetector && w.child is Text,
    );
    await tester.ensureVisible(gold.last);
    await tester.pumpAndSettle();
    await tester.tap(gold.last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark_add_outlined));
    await tester.pumpAndSettle();
    final MapEntry(key: id, value: item) = learning.items.entries.single;

    learning = LearningController();
    await learning.addInvocation(
      id,
      item.text,
      html: item.html,
      sourceFile: item.sourceFile,
    );
    await openFromLearning(tester);
  });

  for (final position in [null, 3]) {
    testWidgets('enregistrée en français, retrouvée en espagnol ($position)', (
      tester,
    ) async {
      await learning.addInvocation(
        'identifiant-d-une-autre-version',
        position == null
            ? '«Bismilahi allahouma iniya a honsoubika minal khouboussi wal khabâ issi.»'
            : 'texte français',
        sourceFile: '5.ablutions',
        sourcePosition: position,
      );
      await locale.setLanguage('es');
      await openFromLearning(tester);
      expect(scrollOffset(tester), greaterThan(0));
    });
  }

  testWidgets('toucher le texte enregistré ouvre aussi le passage', (
    tester,
  ) async {
    const text =
        '«Bismilahi allahouma iniya a honsoubika minal khouboussi wal khabâ issi.»';
    await learning.addInvocation(
      'a',
      text,
      html: '<b>$text</b>',
      sourceFile: '5.ablutions',
    );
    await pumpPage(tester, const LearningPage());
    await tester.tap(find.byType(Html));
    await settle(tester);
    expect(find.byType(ArrivalHighlight), findsOneWidget);
  });

  testWidgets('une invocation repliée du chapitre 32 est dépliée et visible', (
    tester,
  ) async {
    final parent = invocationList.indexWhere((e) => e.children.length > 3);
    await learning.addInvocation(
      '31.invocations-card-$parent-3',
      'Invocation',
      sourceFile: '31.invocations',
    );
    await openFromLearning(tester);
    expect(scrollOffset(tester), greaterThan(0));
  });
}
