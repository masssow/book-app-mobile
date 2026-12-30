// File: lib/widgets/icon_medallion.dart
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Icône dans un disque doré, ou sombre si [onGold] (posée sur du doré).
/// Partagée par les cartes de l'accueil et le menu latéral.
class IconMedallion extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool onGold;

  const IconMedallion({
    super.key,
    required this.icon,
    this.size = 44,
    this.onGold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onGold ? AppTheme.background : null,
        gradient:
            onGold
                ? null
                : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.lightGold, AppTheme.darkGold],
                ),
      ),
      child: Icon(
        icon,
        size: size * 0.54,
        color: onGold ? AppTheme.gold : AppTheme.background,
      ),
    );
  }
}
