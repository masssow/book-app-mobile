// File: lib/widgets/practice_illustration.dart
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Illustration d'une pratique enseignée (ablutions, prière, pèlerinage...).
/// Affiche une image bundlée avec une légende, ou rien si l'image n'existe
/// pas encore (le contenu visuel est fourni séparément par chapitre).
class PracticeIllustration extends StatelessWidget {
  final String assetPath;
  final String caption;

  const PracticeIllustration({
    super.key,
    required this.assetPath,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontStyle: FontStyle.italic,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
