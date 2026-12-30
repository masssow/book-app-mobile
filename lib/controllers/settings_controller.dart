import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Réglages d'affichage (thème et taille du texte de lecture), persistés et
/// partagés via Provider (même pattern que LocaleController).
class SettingsController extends ChangeNotifier {
  static const double minTextScale = 0.85;
  static const double maxTextScale = 1.5;

  ThemeMode _themeMode = ThemeMode.system;
  double _textScale = 1;

  ThemeMode get themeMode => _themeMode;
  double get textScale => _textScale;

  Future<void> load() async {
    _themeMode = await StorageService.getThemeMode();
    _textScale = _clamp(await StorageService.getFontScale());
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await StorageService.saveThemeMode(mode);
  }

  Future<void> setTextScale(double scale) async {
    final value = _clamp(scale);
    if (_textScale == value) return;
    _textScale = value;
    notifyListeners();
    await StorageService.saveFontScale(value);
  }

  // Arrondi : évite 1.2000000000000002 après plusieurs pas de 0,1.
  double _clamp(double scale) =>
      (scale.clamp(minTextScale, maxTextScale) * 100).round() / 100;
}
