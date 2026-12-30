import 'package:ax_reader/controllers/learning_controller.dart';
import 'package:ax_reader/controllers/locale_controller.dart';
import 'package:ax_reader/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const channel = MethodChannel('de.ffuf.in_app_update/methods');
  final calls = <String>[];

  void mockPlay({
    int availability = 2,
    int status = 0,
    int version = 25,
    bool accepts = true,
  }) {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'startFlexibleUpdate' && !accepts) {
        throw PlatformException(code: 'USER_DENIED_UPDATE');
      }
      if (call.method != 'checkForUpdate') return null;
      return {
        'updateAvailability': availability,
        'immediateAllowed': true,
        'flexibleAllowed': true,
        'availableVersionCode': version,
        'installStatus': status,
        'packageName': 'com.khouratoul.app',
        'updatePriority': 0,
      };
    });
  }

  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        key: UniqueKey(),
        providers: [
          ChangeNotifierProvider(create: (_) => LearningController()),
          ChangeNotifierProvider(create: (_) => LocaleController()),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  final ready = find.text('La nouvelle version est prête.');

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('mise à jour acceptée : prête, puis installée', (tester) async {
    mockPlay();
    await openHome(tester);
    expect(ready, findsOneWidget);
    await tester.tap(find.text('Installer'));
    await tester.pumpAndSettle();
    expect(calls.last, 'completeFlexibleUpdate');
  });

  testWidgets('refusée : reproposée seulement pour la version suivante', (
    tester,
  ) async {
    mockPlay(accepts: false);
    await openHome(tester);
    expect(ready, findsNothing);
    expect(calls, ['checkForUpdate', 'startFlexibleUpdate']);

    mockPlay();
    await openHome(tester);
    expect(calls, ['checkForUpdate']);

    mockPlay(version: 26);
    await openHome(tester);
    expect(calls, ['checkForUpdate', 'startFlexibleUpdate']);
  });

  testWidgets('déjà téléchargée : on propose de l\'installer', (tester) async {
    mockPlay(availability: 3, status: 11);
    await openHome(tester);
    expect(calls, ['checkForUpdate']);
    expect(ready, findsOneWidget);
  });

  testWidgets('aucune mise à jour : rien ne s\'affiche', (tester) async {
    mockPlay(availability: 1);
    await openHome(tester);
    expect(calls, ['checkForUpdate']);
    expect(ready, findsNothing);
  });
}
