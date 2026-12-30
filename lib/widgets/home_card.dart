// File: lib/widgets/home_card.dart
import 'package:flutter/material.dart';

import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'icon_medallion.dart';

/// Bouton-carte de l'accueil. Toutes les cartes ont la même forme et la même
/// bordure dorée ; [filled] (fond doré) est réservé à l'action principale et
/// [progress] (0 à 1) y ajoute une barre de progression. [vertical] place
/// l'icône au-dessus du texte, pour les cartes en demi-largeur. [items]
/// remplace [subtitle] par une courte liste, deux lignes au plus par élément.
class HomeCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? detail;
  final List<String> items;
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
    this.items = const [],
    this.progress,
    this.filled = false,
    this.vertical = false,
  });

  @override
  State<HomeCard> createState() => _HomeCardState();
}

class _HomeCardState extends State<HomeCard> {
  bool _pressed = false;

  static const _radius = BorderRadius.all(Radius.circular(20));

  Color get _titleColor => widget.filled ? AppTheme.night : AppTheme.gold;
  Color get _textColor => widget.filled ? AppTheme.night : Colors.white;

  @override
  Widget build(BuildContext context) {
    final medallion = IconMedallion(icon: widget.icon, onGold: widget.filled);

    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: AppMotion.fast,
      curve: AppMotion.curve,
      child: DecoratedBox(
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
                    widget.filled
                        ? [AppTheme.lightGold, AppTheme.gold]
                        : [AppTheme.emerald, AppTheme.forest],
              ),
            ),
            child: InkWell(
              borderRadius: _radius,
              onTap: widget.onTap,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child:
                    widget.vertical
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
      ),
    );
  }

  Widget _buildTexts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyle(
            color: _titleColor,
            fontFamily: AppTheme.titleFont,
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 4),
        if (widget.items.isEmpty)
          Text(
            widget.subtitle,
            style: TextStyle(
              color: _textColor,
              fontSize: 14,
              fontWeight: widget.filled ? FontWeight.w600 : null,
            ),
          )
        else
          for (final item in widget.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                '• $item',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _textColor, fontSize: 13),
              ),
            ),
        if (widget.progress != null) ...[
          const SizedBox(height: 10),
          TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: widget.progress),
            duration: AppMotion.slow,
            curve: AppMotion.curve,
            builder:
                (_, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  color: AppTheme.night,
                  backgroundColor: AppTheme.night.withValues(alpha: 0.2),
                ),
          ),
        ],
        if (widget.detail != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.detail!,
            style: TextStyle(color: _textColor, fontSize: 13),
          ),
        ],
      ],
    );
  }
}
