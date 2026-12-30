// File: lib/widgets/reading_text_scale.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/settings_controller.dart';

/// Applique la taille de texte choisie dans les réglages, en plus de celle du
/// téléphone. À placer autour des textes à lire, pas des boutons.
class ReadingTextScale extends StatelessWidget {
  final Widget child;

  const ReadingTextScale({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final scale = context.watch<SettingsController>().textScale;
    final system = MediaQuery.textScalerOf(context).scale(14) / 14;
    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(system * scale)),
      child: child,
    );
  }
}
