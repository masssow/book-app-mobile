{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // Une seule variante du moteur, pour que la copie hors ligne soit complète.
    canvasKitVariant: 'full',
    // Polices servies par le site lui-même : lecture hors ligne et aucune
    // requête vers Google.
    fontFallbackBaseUrl: 'fonts/',
  },
});
