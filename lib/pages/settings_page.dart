// File: lib/pages/settings_page.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../controllers/settings_controller.dart';
import '../l10n/ui_strings_es.dart';
import '../theme/app_theme.dart';
import '../widgets/icon_medallion.dart';
import '../widgets/reading_text_scale.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _rateApp(BuildContext context, bool isSpanish) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Ouvre la fiche du store : Google déconseille la fenêtre d'avis
      // intégrée derrière un bouton, car son quota peut la rendre muette.
      await InAppReview.instance.openStoreListing();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.error,
          content: Text(
            tr(
              isSpanish,
              'settings_rate_error',
              'Impossible d\'ouvrir le Play Store.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>();
    final settings = context.watch<SettingsController>();
    final isSpanish = locale.isSpanish;

    return Scaffold(
      appBar: AppBar(title: Text(tr(isSpanish, 'settings_title', 'Réglages'))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _Section(
            icon: Icons.brightness_6_rounded,
            title: tr(isSpanish, 'settings_theme', 'Thème'),
            child: _Choice<ThemeMode>(
              selected: settings.themeMode,
              onChanged: settings.setThemeMode,
              segments: [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(tr(isSpanish, 'settings_theme_light', 'Clair')),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(tr(isSpanish, 'settings_theme_dark', 'Sombre')),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(tr(isSpanish, 'settings_theme_auto', 'Auto')),
                ),
              ],
            ),
          ),
          _Section(
            icon: Icons.format_size_rounded,
            title: tr(isSpanish, 'settings_text_size', 'Taille du texte'),
            child: _TextSizeSetting(settings: settings, isSpanish: isSpanish),
          ),
          _Section(
            icon: Icons.translate_rounded,
            title: tr(isSpanish, 'settings_language', 'Langue'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Choice<String>(
                  selected: locale.languageCode,
                  onChanged: locale.setLanguage,
                  segments: const [
                    ButtonSegment(value: 'fr', label: Text('Français')),
                    ButtonSegment(
                      value: 'es',
                      label: Text('Español'),
                      enabled: LocaleController.spanishAvailable,
                    ),
                  ],
                ),
                if (!LocaleController.spanishAvailable) ...[
                  const SizedBox(height: 8),
                  Text(
                    'La version espagnole arrive bientôt.',
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          // La version web n'a pas de fiche sur un store.
          if (!kIsWeb)
            _Section(
              icon: Icons.star_rounded,
              title: tr(isSpanish, 'settings_rate', 'Noter l\'application'),
              onTap: () => _rateApp(context, isSpanish),
              child: Text(
                tr(
                  isSpanish,
                  'settings_rate_hint',
                  'Votre avis aide d\'autres lecteurs à découvrir le livre.',
                ),
                style: TextStyle(color: context.colors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bloc d'un réglage : icône et titre, puis son contenu.
class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final VoidCallback? onTap;

  const _Section({
    required this.icon,
    required this.title,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: colors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.divider),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconMedallion(icon: icon, size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: colors.gold,
                        fontFamily: AppTheme.titleFont,
                        fontSize: 19,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(Icons.chevron_right_rounded, color: colors.gold),
                ],
              ),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _Choice<T> extends StatelessWidget {
  final T selected;
  final ValueChanged<T> onChanged;
  final List<ButtonSegment<T>> segments;

  const _Choice({
    required this.selected,
    required this.onChanged,
    required this.segments,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: segments,
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

class _TextSizeSetting extends StatelessWidget {
  final SettingsController settings;
  final bool isSpanish;

  const _TextSizeSetting({required this.settings, required this.isSpanish});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final letter = TextStyle(color: colors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('A', style: letter.copyWith(fontSize: 14)),
            Expanded(
              child: Slider(
                value: settings.textScale,
                min: SettingsController.minTextScale,
                max: SettingsController.maxTextScale,
                divisions: 13,
                label: '${(settings.textScale * 100).round()} %',
                semanticFormatterCallback:
                    (value) => '${(value * 100).round()} %',
                onChanged: settings.setTextScale,
              ),
            ),
            Text('A', style: letter.copyWith(fontSize: 24)),
          ],
        ),
        const SizedBox(height: 4),
        ReadingTextScale(
          child: Text(
            tr(
              isSpanish,
              'settings_text_preview',
              'Voici la taille du texte pendant la lecture.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.text, fontSize: 14, height: 1.5),
          ),
        ),
      ],
    );
  }
}
