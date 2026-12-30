import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _lastFileKey = 'last_read_file';
  static const _lastTitleKey = 'last_read_title';
  static const _lastIndexKey = 'last_read_index';
  static const _learningKey = 'learning'; // legacy: List<String>
  static const _learningV2Key = 'learning_v2'; // Map<id, {text, learned, count}>

  // -------- Last Read --------

  static Future<void> saveLastRead({
    required String file,
    required String title,
    required int index,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastFileKey, file);
      await prefs.setString(_lastTitleKey, title);
      await prefs.setInt(_lastIndexKey, index);
    } catch (e) {
      log('StorageService.saveLastRead failed: $e');
    }
  }

  static Future<LastRead?> getLastRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final file = prefs.getString(_lastFileKey);
      final title = prefs.getString(_lastTitleKey);
      final index = prefs.getInt(_lastIndexKey);

      if (file == null || title == null || index == null) return null;

      return LastRead(file: file, title: title, index: index);
    } catch (e) {
      log('StorageService.getLastRead failed: $e');
      return null;
    }
  }

  // -------- Learning (Ma Pratique) --------

  /// Charge les invocations suivies, avec migration automatique depuis
  /// l'ancien format (simple liste de textes).
  static Future<Map<String, LearningItem>> getLearningItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_learningV2Key);

      if (raw != null) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded.map(
          (id, value) => MapEntry(id, LearningItem.fromJson(value)),
        );
      }

      // Migration depuis l'ancien format List<String>.
      final legacy = prefs.getStringList(_learningKey) ?? [];
      final migrated = <String, LearningItem>{
        for (final text in legacy)
          text: LearningItem(text: text, learned: false, count: 0),
      };

      if (migrated.isNotEmpty) {
        await _saveLearningItems(migrated);
      }

      return migrated;
    } catch (e) {
      log('StorageService.getLearningItems failed: $e');
      return {};
    }
  }

  static Future<void> _saveLearningItems(Map<String, LearningItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        items.map((id, item) => MapEntry(id, item.toJson())),
      );
      await prefs.setString(_learningV2Key, encoded);
    } catch (e) {
      log('StorageService.saveLearningItems failed: $e');
    }
  }

  static Future<void> saveLearningItems(Map<String, LearningItem> items) =>
      _saveLearningItems(items);

  // -------- Ramadan (date de début pour les nafilas) --------

  static const _readChaptersKey = 'read_chapters';
  static const _fontScaleKey = 'reader_font_scale';

  static Future<void> markChapterRead(int index) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final read = prefs.getStringList(_readChaptersKey) ?? [];
      final indexStr = index.toString();
      if (!read.contains(indexStr)) {
        read.add(indexStr);
        await prefs.setStringList(_readChaptersKey, read);
      }
    } catch (e) {
      log('StorageService.markChapterRead failed: $e');
    }
  }

  static Future<Set<int>> getReadChapters() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final read = prefs.getStringList(_readChaptersKey) ?? [];
      return read.map(int.parse).toSet();
    } catch (e) {
      log('StorageService.getReadChapters failed: $e');
      return {};
    }
  }

  // -------- Reader font scale --------

  static Future<void> saveFontScale(double scale) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_fontScaleKey, scale);
    } catch (e) {
      log('StorageService.saveFontScale failed: $e');
    }
  }

  static Future<double> getFontScale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getDouble(_fontScaleKey) ?? 1.0;
    } catch (e) {
      log('StorageService.getFontScale failed: $e');
      return 1.0;
    }
  }

  // -------- Ramadan (date de début pour les nafilas) --------

  static const _ramadanStartKey = 'ramadan_start_date';

  static Future<void> saveRamadanStartDate(DateTime date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_ramadanStartKey, date.toIso8601String());
    } catch (e) {
      log('StorageService.saveRamadanStartDate failed: $e');
    }
  }

  static Future<DateTime?> getRamadanStartDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_ramadanStartKey);
      if (raw == null) return null;
      return DateTime.tryParse(raw);
    } catch (e) {
      log('StorageService.getRamadanStartDate failed: $e');
      return null;
    }
  }

  static Future<void> clearRamadanStartDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_ramadanStartKey);
    } catch (e) {
      log('StorageService.clearRamadanStartDate failed: $e');
    }
  }

  // -------- Thème --------

  static const _themeModeKey = 'theme_mode';

  static Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeModeKey, mode.name);
    } catch (e) {
      log('StorageService.saveThemeMode failed: $e');
    }
  }

  static Future<ThemeMode> getThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return ThemeMode.values.asNameMap()[prefs.getString(_themeModeKey)] ??
          ThemeMode.system;
    } catch (e) {
      log('StorageService.getThemeMode failed: $e');
      return ThemeMode.system;
    }
  }

  // -------- Langue (fr / es) --------

  static const _localeKey = 'app_locale';

  static Future<void> saveLocale(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, languageCode);
    } catch (e) {
      log('StorageService.saveLocale failed: $e');
    }
  }

  static Future<String> getLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_localeKey) ?? 'fr';
    } catch (e) {
      log('StorageService.getLocale failed: $e');
      return 'fr';
    }
  }

  // -------- Onboarding --------

  static const _hasSeenOnboardingKey = 'has_seen_onboarding';

  static Future<bool> getHasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_hasSeenOnboardingKey) ?? false;
    } catch (e) {
      log('StorageService.getHasSeenOnboarding failed: $e');
      return false;
    }
  }

  static Future<void> saveHasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hasSeenOnboardingKey, true);
    } catch (e) {
      log('StorageService.saveHasSeenOnboarding failed: $e');
    }
  }

  // -------- Mise à jour (in_app_update) --------

  static const _offeredUpdateKey = 'offered_update';

  static Future<void> saveOfferedUpdate(int versionCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_offeredUpdateKey, versionCode);
    } catch (e) {
      log('StorageService.saveOfferedUpdate failed: $e');
    }
  }

  static Future<int?> getOfferedUpdate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_offeredUpdateKey);
    } catch (e) {
      log('StorageService.getOfferedUpdate failed: $e');
      return null;
    }
  }

  // -------- Notation (in_app_review) --------

  static const _chaptersReadCountKey = 'chapters_read_count';
  static const _hasRequestedReviewKey = 'has_requested_review';

  static Future<int> incrementChaptersReadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = (prefs.getInt(_chaptersReadCountKey) ?? 0) + 1;
      await prefs.setInt(_chaptersReadCountKey, count);
      return count;
    } catch (e) {
      log('StorageService.incrementChaptersReadCount failed: $e');
      return 0;
    }
  }

  static Future<bool> getHasRequestedReview() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_hasRequestedReviewKey) ?? false;
    } catch (e) {
      log('StorageService.getHasRequestedReview failed: $e');
      return false;
    }
  }

  static Future<void> saveHasRequestedReview() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hasRequestedReviewKey, true);
    } catch (e) {
      log('StorageService.saveHasRequestedReview failed: $e');
    }
  }
}

class LastRead {
  final String file;
  final String title;
  final int index;

  const LastRead({
    required this.file,
    required this.title,
    required this.index,
  });
}

class LearningItem {
  final String text;
  final bool learned;
  final int count;
  /// Fragment HTML d'origine du passage tapé (balises <b>/<b class="rouge">
  /// internes), pour reproduire dans "Ma Pratique" exactement le même
  /// rendu (doré/rouge) que dans le chapitre plutôt qu'un texte aplati d'une
  /// seule couleur. Absent pour les entrées enregistrées avant cet ajout.
  final String? html;
  /// Fichier du chapitre d'origine (ex. '11.nodd'), pour permettre de
  /// rouvrir ce chapitre depuis Ma Pratique. Absent pour les entrées
  /// enregistrées avant cet ajout.
  final String? sourceFile;
  /// Rang du passage touché parmi les passages (<b> et <span>) du chapitre :
  /// distingue deux passages au texte identique quand on y revient. Absent
  /// pour les cartes du chapitre 31 et les entrées antérieures à cet ajout.
  final int? sourcePosition;
  /// Titre du livre le plus proche au-dessus du passage, pour le reconnaître
  /// dans la liste. Absent pour les entrées antérieures à cet ajout.
  final String? title;

  const LearningItem({
    required this.text,
    required this.learned,
    required this.count,
    this.html,
    this.sourceFile,
    this.sourcePosition,
    this.title,
  });

  LearningItem copyWith({bool? learned, int? count}) {
    return LearningItem(
      text: text,
      learned: learned ?? this.learned,
      count: count ?? this.count,
      html: html,
      sourceFile: sourceFile,
      sourcePosition: sourcePosition,
      title: title,
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'learned': learned,
        'count': count,
        if (html != null) 'html': html,
        if (sourceFile != null) 'sourceFile': sourceFile,
        if (sourcePosition != null) 'sourcePosition': sourcePosition,
        if (title != null) 'title': title,
      };

  factory LearningItem.fromJson(Map<String, dynamic> json) {
    return LearningItem(
      text: json['text'] as String? ?? '',
      learned: json['learned'] as bool? ?? false,
      count: json['count'] as int? ?? 0,
      html: json['html'] as String?,
      sourceFile: json['sourceFile'] as String?,
      sourcePosition: json['sourcePosition'] as int?,
      title: json['title'] as String?,
    );
  }
}
