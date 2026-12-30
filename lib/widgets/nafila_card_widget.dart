// File: lib/widgets/nafila_card_widget.dart
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import '../data/nafila_summary_exclusions.dart';
import '../data/nafila_summary_exclusions_es.dart';
import '../theme/app_theme.dart';
import '../utils/nafila_parser.dart';

/// Rendu "carte postale" d'un nafila, destiné à être capturé en image et
/// partagé. Le décor (fond) est fourni par le designer sous forme d'image
/// (assets/nafila_cards/template_N.png) ; ce widget se contente de
/// superposer le texte par-dessus, avec une taille de police qui s'adapte
/// automatiquement à la longueur variable du nafila. Tant que le designer
/// n'a pas livré les visuels, un fond de repli uni est utilisé (aucun
/// changement de code nécessaire quand les fichiers seront ajoutés).
class NafilaCardWidget extends StatelessWidget {
  final String night;
  final String text;
  final int templateIndex;
  final String cheikhName;
  final bool isSpanish;

  const NafilaCardWidget({
    super.key,
    required this.night,
    required this.text,
    this.templateIndex = 0,
    this.cheikhName = 'Serigne Souhaib Mbacké',
    this.isSpanish = false,
  });

  static const int templateCount = 3;
  // Dimensions physiques plus grandes qu'un simple "postcard preview" :
  // à pourcentages de padding et tailles de police (px) inchangés, plus de
  // pixels absolus signifie plus de place réelle pour le texte avant de
  // toucher le plancher minFontSize de AutoSizeText — corrige les textes
  // encore coupés sur les modèles à zone contrainte (mosquée, arche fleurie).
  static const double cardWidth = 320;
  static const double cardHeight = 427;

  String get _backgroundAsset =>
      'assets/nafila_cards/template_${(templateIndex % templateCount) + 1}.png';

  /// Chaque fond a une zone "sûre" différente pour le texte, mesurée sur les
  /// visuels réels livrés par le designer (les motifs sont plus imposants
  /// que ce qu'une estimation grossière aurait suggéré) :
  /// - Modèle 1 : cadre fin dans les 4 coins uniquement, large zone libre au
  ///   centre.
  /// - Modèle 2 : arche + lanternes très hautes en haut (jusqu'à ~50% de la
  ///   hauteur), silhouette de mosquée en bas (à partir de ~65%) — la zone
  ///   libre est étroite, d'où des polices réduites pour ce modèle.
  /// - Modèle 3 : arche fleurie en haut (jusqu'à ~35%), motif floral en bas
  ///   (à partir de ~88%).
  EdgeInsets get _contentPadding {
    switch (templateIndex % templateCount) {
      case 1:
        // L'arche n'est qu'un contour décoratif : l'intérieur qu'elle
        // délimite est un fond uni vide, utilisable presque jusqu'à son
        // sommet. Seuls les bords (où pendent les lanternes) sont à éviter,
        // déjà exclus par le padding horizontal de 14%.
        return const EdgeInsets.only(
          left: cardWidth * 0.14,
          right: cardWidth * 0.14,
          top: cardHeight * 0.17,
          bottom: cardHeight * 0.42,
        );
      case 2:
        return const EdgeInsets.only(
          left: cardWidth * 0.10,
          right: cardWidth * 0.10,
          top: cardHeight * 0.36,
          bottom: cardHeight * 0.14,
        );
      default:
        return const EdgeInsets.symmetric(
          horizontal: cardWidth * 0.09,
          vertical: cardHeight * 0.14,
        );
    }
  }

  /// Modèle 2 (mosquée/lanternes) : zone libre la plus étroite des 3, donc
  /// polices encore plus réduites et signature déplacée en bas à droite (en
  /// dehors du flux de contenu) pour laisser toute la place au texte du
  /// nafila plutôt que de partager l'espace avec elle.
  bool get _isMosqueTemplate => templateIndex % templateCount == 1;
  /// Modèle 3 (arche fleurie) : légèrement plus contraint que le modèle 1,
  /// polices un cran plus petites mais signature gardée en bas, centrée.
  bool get _isFloralTemplate => templateIndex % templateCount == 2;

  /// Choisit une taille selon le modèle : normale, réduite (mosquée), ou
  /// intermédiaire (arche fleurie).
  double _size(double normal, double mosque, double floral) {
    if (_isMosqueTemplate) return mosque;
    if (_isFloralTemplate) return floral;
    return normal;
  }

  @override
  Widget build(BuildContext context) {
    final summary = parseNafilaSummary(
      text,
      exclude: isSpanish
          ? (nafilaSummaryExclusionsEs[night] ?? const {})
          : (nafilaSummaryExclusions[night] ?? const {}),
    );
    final compact = _isMosqueTemplate;

    return Container(
      width: cardWidth,
      height: cardHeight,
      color: AppTheme.night,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _backgroundAsset,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
          Padding(
            padding: _contentPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AutoSizeText(
                  night.toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  minFontSize: _size(8, 6, 7),
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: _size(14, 10, 12),
                    fontWeight: FontWeight.bold,
                    letterSpacing: _size(1.1, 0.8, 1.0),
                  ),
                ),
                SizedBox(height: _size(8, 4, 6)),
                Expanded(child: _summaryAndText(summary)),
                SizedBox(height: _size(6, 3, 4)),
                _signature(compact: compact),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _signature({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Khouratoul Ayni',
          style: TextStyle(
            color: AppTheme.gold,
            fontSize: compact ? 8 : 11,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          cheikhName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white60, fontSize: compact ? 6 : 8),
        ),
      ],
    );
  }

  /// En-tête "X rakas" + liste des sourates (résumé best-effort), suivi du
  /// texte intégral et non altéré du nafila. Le texte complet est toujours
  /// affiché : sa taille de police se réduit automatiquement pour tenir dans
  /// l'espace disponible plutôt que d'être tronqué.
  Widget _summaryAndText(NafilaSummary summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!summary.isEmpty) ...[
          if (summary.rakas != null)
            AutoSizeText(
              '${summary.rakas} Rakas',
              textAlign: TextAlign.center,
              maxLines: 1,
              minFontSize: _size(9, 7, 8),
              style: TextStyle(
                color: AppTheme.gold,
                fontSize: _size(16, 12, 14),
                fontWeight: FontWeight.bold,
              ),
            ),
          if (summary.sourates.isNotEmpty) ...[
            SizedBox(height: _size(4, 2, 3)),
            ...summary.sourates.map(
              (s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 0.5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('·  ', style: TextStyle(color: AppTheme.gold, fontSize: _size(10, 7, 8))),
                    Flexible(
                      child: Text(
                        s.count != null ? '${s.name} (${s.count} fois)' : s.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppTheme.gold,
                          fontSize: _size(10, 7, 8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: _size(6, 3, 4)),
          Container(height: 1, color: AppTheme.darkGold.withValues(alpha: 0.4)),
          SizedBox(height: _size(6, 3, 4)),
        ],
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: AutoSizeText(
              text,
              textAlign: TextAlign.center,
              minFontSize: _size(6, 5, 5),
              maxFontSize: _size(12, 10, 10),
              style: const TextStyle(color: Colors.white, height: 1.2),
            ),
          ),
        ),
      ],
    );
  }
}
