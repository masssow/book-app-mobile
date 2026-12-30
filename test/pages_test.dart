import 'dart:io';

import 'package:ax_reader/controllers/learning_controller.dart';
import 'package:ax_reader/controllers/locale_controller.dart';
import 'package:ax_reader/controllers/settings_controller.dart';
import 'package:ax_reader/pages/chapter_list_page.dart';
import 'package:ax_reader/pages/home_page.dart';
import 'package:ax_reader/pages/learning_page.dart';
import 'package:ax_reader/pages/nafila_detail_page.dart';
import 'package:ax_reader/utils/route_observer.dart';
import 'package:ax_reader/widgets/nafila_card_widget.dart';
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
        child: MaterialApp(
          navigatorObservers: [routeObserver],
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Ma Pratique ne déborde pas sur un écran de 360 px', (
    tester,
  ) async {
    await learning.addInvocation('a', 'Bismilahi', sourceFile: '11.nodd');
    await pumpPage(tester, const LearningPage());

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(find.byIcon(Icons.delete_outline)).right,
      lessThan(360),
    );
  });

  testWidgets('la carte nafila garde sa taille réelle sur petit écran', (
    tester,
  ) async {
    await pumpPage(tester, const NafilaDetailPage(index: 0));

    expect(
      tester.getSize(find.byType(NafilaCardWidget).first),
      const Size(NafilaCardWidget.cardWidth, NafilaCardWidget.cardHeight),
    );
  });

  testWidgets('la liste se rafraîchit après « Suivant » puis retour', (
    tester,
  ) async {
    await pumpPage(tester, const ChapterListPage());
    await tester.tap(find.text('Préface'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
  });

  testWidgets('« Continuer » reprend le dernier chapitre ouvert', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'has_requested_review': true,
      'last_read_file': '1.preface',
      'last_read_title': 'Préface',
      'last_read_index': 1,
    });
    await pumpPage(tester, const HomePage());
    await tester.tap(find.text('Continuer la lecture'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuer la lecture'));
    await tester.pumpAndSettle();

    expect(find.text('Chapitre 3 / 32'), findsOneWidget);
  });

  test('le manifeste déclare les récepteurs de notifications', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('.ScheduledNotificationReceiver"'));
    expect(manifest, contains('.ScheduledNotificationBootReceiver"'));
  });
}
