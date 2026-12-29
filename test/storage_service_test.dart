import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ax_reader/services/storage_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LastRead', () {
    test('returns null when nothing saved', () async {
      expect(await StorageService.getLastRead(), isNull);
    });

    test('round-trips saved values', () async {
      await StorageService.saveLastRead(file: '5.ablutions', title: 'Les ablutions', index: 5);

      final result = await StorageService.getLastRead();

      expect(result, isNotNull);
      expect(result!.file, '5.ablutions');
      expect(result.title, 'Les ablutions');
      expect(result.index, 5);
    });
  });

  group('Learning', () {
    test('returns empty map when nothing saved', () async {
      expect(await StorageService.getLearningItems(), isEmpty);
    });

    test('migrates legacy List<String> format', () async {
      SharedPreferences.setMockInitialValues({
        'learning': ['Bismilahi Rahmani Rahimi'],
      });

      final items = await StorageService.getLearningItems();

      expect(items.containsKey('Bismilahi Rahmani Rahimi'), isTrue);
      expect(items['Bismilahi Rahmani Rahimi']!.learned, isFalse);
      expect(items['Bismilahi Rahmani Rahimi']!.count, 0);
    });

    test('round-trips learning items with learned flag and count', () async {
      final items = {
        'inv-1': const LearningItem(text: 'Soubhana lahi', learned: true, count: 3),
      };

      await StorageService.saveLearningItems(items);
      final reloaded = await StorageService.getLearningItems();

      expect(reloaded['inv-1']!.text, 'Soubhana lahi');
      expect(reloaded['inv-1']!.learned, isTrue);
      expect(reloaded['inv-1']!.count, 3);
    });
  });
}
