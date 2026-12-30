import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// État partagé de la section "Ma Pratique" : invocations suivies,
/// leur statut appris/non-appris, et leur compteur de récitations.
class LearningController extends ChangeNotifier {
  Map<String, LearningItem> _items = {};
  bool _loaded = false;

  Map<String, LearningItem> get items => Map.unmodifiable(_items);
  bool get isLoaded => _loaded;

  Future<void> load() async {
    _items = await StorageService.getLearningItems();
    _loaded = true;
    notifyListeners();
  }

  bool isTracked(String id) => _items.containsKey(id);

  Future<void> addInvocation(
    String id,
    String text, {
    String? html,
    String? sourceFile,
    int? sourcePosition,
    String? title,
  }) async {
    if (text.trim().isEmpty || _items.containsKey(id)) return;
    _items[id] = LearningItem(
      text: text,
      learned: false,
      count: 0,
      html: html,
      sourceFile: sourceFile,
      sourcePosition: sourcePosition,
      title: title,
    );
    await _persist();
  }

  Future<void> removeInvocation(String id) async {
    if (_items.remove(id) != null) {
      await _persist();
    }
  }

  Future<void> toggleLearned(String id) async {
    final item = _items[id];
    if (item == null) return;
    _items[id] = item.copyWith(learned: !item.learned);
    await _persist();
  }

  Future<void> incrementCount(String id) async {
    final item = _items[id];
    if (item == null) return;
    _items[id] = item.copyWith(count: item.count + 1);
    await _persist();
  }

  Future<void> resetCount(String id) async {
    final item = _items[id];
    if (item == null) return;
    _items[id] = item.copyWith(count: 0);
    await _persist();
  }

  Future<void> _persist() async {
    notifyListeners();
    await StorageService.saveLearningItems(_items);
  }
}
