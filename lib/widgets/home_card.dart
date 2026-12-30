// File: lib/widgets/home_card.dart
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'icon_medallion.dart';

/// Bouton-carte de l'accueil. Toutes les cartes ont la même forme et la même
/// bordure dorée ; [filled] (fond doré) est réservé à l'action principale et
/// [progress] (0 à 1) y ajoute une barre de progression. [vertical] place
/// l'icône au-dessus du texte, pour les cartes en demi-largeur.
class HomeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? detail;
  final double? progress;
  final bool filled;
  final bool vertical;

  const HomeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.detail,
    this.progress,
    this.filled = false,
    this.vertical = false,
  });

  static const _radius = BorderRadius.all(Radius.circular(20));

  Color get _titleColor => filled ? AppTheme.background : AppTheme.gold;
  Color get _textColor => filled ? AppTheme.background : AppTheme.textPrimary;

  @override
  Widget build(BuildContext context) {
    final medallion = IconMedallion(icon: icon, onGold: filled);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: _radius,
            border: Border.all(color: AppTheme.gold, width: 1.2),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors:
                  filled
                      ? const [AppTheme.lightGold, AppTheme.gold]
                      : const [AppTheme.emerald, AppTheme.surface],
            ),
          ),
          child: InkWell(
            borderRadius: _radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child:
                  vertical
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          medallion,
                          const SizedBox(height: 12),
                          _buildTexts(),
                        ],
                      )
                      : Row(
                        children: [
                          medallion,
                          const SizedBox(width: 14),
                          Expanded(child: _buildTexts()),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 18,
                            color: _titleColor,
                          ),
                        ],
                      ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTexts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: _titleColor,
            fontFamily: AppTheme.titleFont,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: _textColor,
            fontSize: 14,
            fontWeight: filled ? FontWeight.w600 : null,
          ),
        ),
        if (progress != null) ...[
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            color: AppTheme.background,
            backgroundColor: AppTheme.background.withValues(alpha: 0.2),
          ),
        ],
        if (detail != null) ...[
          const SizedBox(height: 6),
          Text(detail!, style: TextStyle(color: _textColor, fontSize: 13)),
        ],
      ],
    );
  }
}
