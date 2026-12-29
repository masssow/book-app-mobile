import 'package:flutter/material.dart';

/// Permet à une page de se rafraîchir quand elle redevient visible
/// (RouteAware.didPopNext). Attendre le résultat de Navigator.push ne suffit
/// pas : le lecteur utilise pushReplacement entre chapitres, ce qui termine
/// le push d'origine avant le vrai retour de l'utilisateur.
final routeObserver = RouteObserver<PageRoute<dynamic>>();
