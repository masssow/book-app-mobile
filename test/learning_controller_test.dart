import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ax_reader/controllers/learning_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('addInvocation then toggleLearned and incrementCount', () async {
    final controller = LearningController();
    await controller.load();

    await controller.addInvocation('inv-1', 'Bismilahi Rahmani Rahimi');
    expect(controller.items['inv-1']!.learned, isFalse);
    expect(controller.items['inv-1']!.count, 0);

    await controller.toggleLearned('inv-1');
    expect(controller.items['inv-1']!.learned, isTrue);

    await controller.incrementCount('inv-1');
    await controller.incrementCount('inv-1');
    expect(controller.items['inv-1']!.count, 2);

    await controller.resetCount('inv-1');
    expect(controller.items['inv-1']!.count, 0);

    await controller.removeInvocation('inv-1');
    expect(controller.items.containsKey('inv-1'), isFalse);
  });

  test('addInvocation ignores duplicate ids', () async {
    final controller = LearningController();
    await controller.load();

    await controller.addInvocation('inv-1', 'Texte A');
    await controller.addInvocation('inv-1', 'Texte B');

    expect(controller.items.length, 1);
    expect(controller.items['inv-1']!.text, 'Texte A');
  });
}
