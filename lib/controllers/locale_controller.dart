import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Langue courante de l'app ('fr' ou 'es'), persistée et partagée via
/// Provider (même pattern que LearningController).
class LocaleController extends ChangeNotifier {
  /// L'espagnol attend la relecture du traducteur : sélectionnable seulement
  /// dans les versions de test. Passer à `true` pour le publier.
  static const bool spanishAvailable = kDebugMode;

  String _languageCode = 'fr';

  String get languageCode => _languageCode;
  bool get isSpanish => _languageCode == 'es';

  Future<void> load() async {
    final saved = await StorageService.getLocale();
    _languageCode = spanishAvailable ? saved : 'fr';
    notifyListeners();
  }

  Future<void> setLanguage(String languageCode) async {
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    notifyListeners();
    await StorageService.saveLocale(languageCode);
  }
}
