// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

/// Couleurs, police et thème de l'app. Aucune couleur ne devrait être écrite
/// en dur ailleurs : ajouter ici un nom plutôt qu'une valeur dans une page.
class AppTheme {
  static const Color background = Color(0xFF0D1F1C);
  // Cartes et dialogues, un cran au-dessus du fond.
  static const Color surface = Color(0xFF16332D);
  static const Color surfaceBorder = Color(0xFF2B5148);
  // Halo derrière le portrait de l'accueil.
  static const Color emerald = Color(0xFF2A6B59);

  static const Color gold = Color(0xFFE6C66A);
  static const Color darkGold = Color.fromRGBO(185, 151, 91, 1);
  // Plus foncé que darkGold : utilisé pour le texte sur fond clair (drawer),
  // où darkGold seul manque de contraste.
  static const Color drawerText = Color(0xFF7A5A28);
  // Ivoire "papier ancien" plutôt que blanc pur, pour rester dans l'esprit
  // manuscrit du reste de l'app malgré le fond clair du drawer.
  static const Color drawerBackground = Color(0xFFF3ECDD);

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color accentGreen = Color(0xFF6FC3A0);
  static const Color accentGreenLight = Color(0xFFA3E0C5);
  // Passages <b class="rouge"> du livre, éclaircis pour rester lisibles sur
  // le fond sombre.
  static const Color rouge = Color(0xFFF08A7B);

  // Fonds des messages (SnackBar), avec texte blanc.
  static const Color success = Color(0xFF2E7D5B);
  static const Color error = Color(0xFFB3403A);

  static const String titleFont = 'Marcellus';

  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(
      seedColor: gold,
      brightness: Brightness.dark,
    ).copyWith(
      primary: gold,
      onPrimary: Colors.black,
      surface: background,
      onSurface: textPrimary,
      surfaceContainerHigh: surface,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      dividerTheme: const DividerThemeData(color: Colors.white12),
      snackBarTheme: const SnackBarThemeData(
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: darkGold,
        elevation: 0,
        iconTheme: IconThemeData(color: darkGold),
        titleTextStyle: TextStyle(
          color: darkGold,
          fontFamily: titleFont,
          fontSize: 22,
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontSize: 18),
        bodyMedium: TextStyle(color: Colors.white70),
        titleLarge: TextStyle(
          color: darkGold,
          fontFamily: titleFont,
          fontSize: 22,
        ),
      ),
    );
  }
}
