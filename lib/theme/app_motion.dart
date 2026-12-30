// lib/theme/app_motion.dart
import 'package:flutter/material.dart';

/// Règles d'animation de l'app : toutes les durées et courbes sont ici.
///
/// - une animation accompagne une action ou une arrivée, jamais en boucle ;
/// - le texte du livre et des invocations reste immobile ;
/// - « Supprimer les animations » d'Android est respecté : Flutter raccourcit
///   alors les AnimationController, sur lesquels tout repose ici. Ne pas
///   utiliser de Timer ou de Future.delayed pour animer.
abstract final class AppMotion {
  /// Retour immédiat : appui, icône qui change.
  static const fast = Duration(milliseconds: 150);

  /// Dépliage, changement de page.
  static const medium = Duration(milliseconds: 250);

  /// Apparition d'un écran, barre de progression.
  static const slow = Duration(milliseconds: 350);

  /// Surlignage passager du passage vers lequel on vient de défiler.
  static const highlight = Duration(milliseconds: 2500);

  /// Décalage entre deux éléments qui apparaissent à la suite.
  static const stagger = Duration(milliseconds: 60);

  static const curve = Curves.easeOutCubic;
}

/// Transition entre les pages : fondu et léger glissement vers le haut.
class SoftPageTransitionsBuilder extends PageTransitionsBuilder {
  const SoftPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: AppMotion.curve)),
      child: SlideTransition(
        position: animation.drive(
          Tween(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).chain(CurveTween(curve: AppMotion.curve)),
        ),
        child: child,
      ),
    );
  }
}
