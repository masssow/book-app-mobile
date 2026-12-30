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
    // La légende est dans frameBuilder pour disparaître avec l'image quand
    // celle-ci n'existe pas.
    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      frameBuilder:
          (context, image, frame, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: image,
                ),
                const SizedBox(height: 8),
                Text(
                  caption,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
