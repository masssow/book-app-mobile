// lib/theme/app_theme.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_motion.dart';

/// Couleurs de marque, identiques en thème clair et sombre (cartes de
/// l'accueil, boutons dorés, images partagées), et construction du thème.
///
/// Tout ce qui doit changer avec le thème passe par [AppColors], accessible
/// avec `context.colors`. Aucune couleur ne devrait être écrite dans une page.
class AppTheme {
  static const Color night = Color(0xFF0D1F1C);
  static const Color forest = Color(0xFF16332D);
  static const Color emerald = Color(0xFF245E4F);

  static const Color gold = Color(0xFFE6C66A);
  static const Color darkGold = Color.fromRGBO(185, 151, 91, 1);
  static const Color lightGold = Color(0xFFF5DF9B);

  // Fonds des messages (SnackBar), avec texte blanc.
  static const Color success = Color(0xFF2E7D5B);
  static const Color error = Color(0xFFB3403A);

  static const String titleFont = 'Marcellus';

  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);
  static final ThemeData light = _build(Brightness.light, AppColors.light);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: brightness,
    ).copyWith(
      primary: colors.gold,
      onPrimary: brightness == Brightness.dark ? Colors.black : Colors.white,
      secondaryContainer: gold,
      onSecondaryContainer: night,
      surface: colors.background,
      onSurface: colors.text,
      surfaceContainerHigh: colors.dialog,
    );

    return ThemeData(
      colorScheme: scheme,
      extensions: [colors],
      scaffoldBackgroundColor: colors.background,
      dividerTheme: DividerThemeData(color: colors.divider),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SoftPageTransitionsBuilder(),
          // iOS garde sa transition native, liée au geste de retour.
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colors.title,
        elevation: 0,
        systemOverlayStyle: overlayStyle(brightness),
        iconTheme: IconThemeData(color: colors.title),
        titleTextStyle: TextStyle(
          color: colors.title,
          fontFamily: titleFont,
          fontSize: 22,
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: colors.text, fontSize: 18),
        bodyMedium: TextStyle(color: colors.textSecondary),
        titleLarge: TextStyle(
          color: colors.title,
          fontFamily: titleFont,
          fontSize: 22,
        ),
      ),
    );
  }

  /// Icônes de la barre d'état lisibles sur le fond du thème.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) =>
      (brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          );
}

/// Couleurs qui dépendent du thème.
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color card;
  final Color dialog;
  final Color divider;

  /// Texte et icônes dorés, assombris en thème clair pour rester lisibles.
  final Color gold;
  final Color title;
  final Color text;
  final Color textSecondary;
  final Color textFaint;

  // Texte du livre : h1, h2 et passages <b class="rouge">.
  final Color heading;
  final Color subheading;
  final Color rouge;

  const AppColors({
    required this.background,
    required this.card,
    required this.dialog,
    required this.divider,
    required this.gold,
    required this.title,
    required this.text,
    required this.textSecondary,
    required this.textFaint,
    required this.heading,
    required this.subheading,
    required this.rouge,
  });

  static const dark = AppColors(
    background: AppTheme.night,
    card: Color(0x0FFFFFFF),
    dialog: AppTheme.forest,
    divider: Colors.white12,
    gold: AppTheme.gold,
    title: AppTheme.darkGold,
    text: Colors.white,
    textSecondary: Colors.white70,
    textFaint: Colors.white38,
    heading: Color(0xFFA3E0C5),
    subheading: Color(0xFF6FC3A0),
    rouge: Color(0xFFF08A7B),
  );

  static const light = AppColors(
    background: Color(0xFFFAF5EA),
    card: Colors.white,
    dialog: Colors.white,
    divider: Color(0x1F16332D),
    gold: Color(0xFF835C0C),
    title: Color(0xFF75561C),
    text: Color(0xFF1B2B27),
    textSecondary: Color(0xFF51605B),
    textFaint: Color(0xFF8B958F),
    heading: Color(0xFF17523F),
    subheading: Color(0xFF1F6B52),
    rouge: Color(0xFFB0392B),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      card: mix(card, other.card),
      dialog: mix(dialog, other.dialog),
      divider: mix(divider, other.divider),
      gold: mix(gold, other.gold),
      title: mix(title, other.title),
      text: mix(text, other.text),
      textSecondary: mix(textSecondary, other.textSecondary),
      textFaint: mix(textFaint, other.textFaint),
      heading: mix(heading, other.heading),
      subheading: mix(subheading, other.subheading),
      rouge: mix(rouge, other.rouge),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;
}
