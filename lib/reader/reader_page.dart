// File: lib/reader/reader_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';

import '../controllers/learning_controller.dart';
import '../controllers/locale_controller.dart';
import '../data/chapter_invocations/registry.dart';
import '../data/chapter_invocations/registry_es.dart';
import '../data/invocations.dart';
import '../data/invocations_es.dart';
import '../l10n/ui_strings_es.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/html_text.dart';
import '../widgets/invocation_card.dart';
import '../widgets/practice_illustration.dart';

/// Nombre de chapitres lus avant de proposer une notation de l'app.
const _kReviewPromptThreshold = 3;

class ReaderPage extends StatefulWidget {
  final String file;
  final String title;
  final List<Map<String, String>> chapters;
  final int index;

  const ReaderPage({
    super.key,
    required this.file,
    required this.title,
    required this.chapters,
    required this.index,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  String content = '';
  double fontScale = 1.0;
  bool isSpanish = false;

  static const double _minScale = 0.85;
  static const double _maxScale = 1.5;

  @override
  void initState() {
    super.initState();
    isSpanish = context.read<LocaleController>().isSpanish;
    _loadHtml();
    _loadFontScale();

    // Sauvegarde position lecture
    StorageService.saveLastRead(
      file: widget.file,
      title: widget.title,
      index: widget.index,
    );
    StorageService.markChapterRead(widget.index);

    _maybePromptReview();
  }

  Future<void> _maybePromptReview() async {
    final alreadyRequested = await StorageService.getHasRequestedReview();
    if (alreadyRequested) return;

    final count = await StorageService.incrementChaptersReadCount();
    if (count < _kReviewPromptThreshold) return;

    await StorageService.saveHasRequestedReview();
    if (!mounted) return;

    // Laisse le contenu du chapitre s'afficher avant d'interrompre la
    // lecture avec la demande d'avis.
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: AppTheme.background,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr(
                  isSpanish,
                  'review_prompt_message',
                  "Merci d'utiliser Khouratoul Ayni ! Un avis nous aiderait beaucoup. Diereudieuf Mouride !",
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  final inAppReview = InAppReview.instance;
                  if (await inAppReview.isAvailable()) {
                    await inAppReview.requestReview();
                  } else {
                    // Repli : ouvre directement la fiche Play Store si
                    // l'API native n'est pas disponible (ex. Play Services
                    // absents, quota de rappels natifs atteint). Sur
                    // Android, openStoreListing utilise automatiquement le
                    // package de l'app (com.khouratoul.app).
                    await inAppReview.openStoreListing();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(tr(isSpanish, 'review_prompt_button', 'Noter Khouratoul Ayni')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  tr(isSpanish, 'review_prompt_later', 'Plus tard'),
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadFontScale() async {
    final scale = await StorageService.getFontScale();
    if (mounted) setState(() => fontScale = scale);
  }

  void _changeFontScale(double delta) {
    final newScale = (fontScale + delta).clamp(_minScale, _maxScale);
    setState(() => fontScale = newScale);
    StorageService.saveFontScale(newScale);
  }

  Future<void> _loadHtml() async {
    final folder = isSpanish ? 'assets/chapters_es' : 'assets/chapters';
    try {
      final data = await rootBundle.loadString(
        '$folder/${widget.file}.html',
      );

      if (mounted) {
        setState(() => content = data);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          content = '<p><b>Erreur :</b> chapitre introuvable.</p>';
        });
      }
    }
  }

  /// Identifiant stable pour une invocation : utilise l'id du span s'il
  /// existe, sinon dérive un id du chapitre + du texte (spans non identifiés
  /// dans les chapitres existants).
  String _invocationId(String? spanId, String text) {
    return spanId ?? '${widget.file}-${text.hashCode}';
  }

  /// Si [rawText] (le fragment tapé) appartient à l'une des cartes
  /// regroupées de ce chapitre (lib/data/chapter_invocations/), renvoie
  /// cette carte : taper n'importe quel mot du groupe sauvegardera alors le
  /// titre + le texte complet du groupe dans Ma Pratique, plutôt que le
  /// seul fragment isolé. Le texte affiché dans le chapitre n'est jamais
  /// modifié — seul ce qui est enregistré dans Ma Pratique change.
  InvocationEntry? _groupFor(String rawText) {
    final registry = isSpanish ? chapterInvocationsRegistryEs : chapterInvocationsRegistry;
    final entries = registry[widget.file];
    if (entries == null) return null;
    for (final entry in entries) {
      if (entry.text.contains(rawText)) return entry;
    }
    return null;
  }

  Future<void> _addToLearning(String id, String text, String? html) async {
    await context.read<LearningController>().addInvocation(
          id,
          text,
          html: html,
          sourceFile: widget.file,
        );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(isSpanish, 'reader_added_to_learning', 'Ajouté à Ma Pratique 📖'),
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showLearningDialog(String id, String text, [String? html, String? groupTitle]) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.white.withValues(alpha: 0.95),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr(isSpanish, 'reader_add_to_learning_title', 'Ajouter à Ma Pratique ?'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.background,
                    ),
                  ),
                  if (groupTitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      groupTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: AppTheme.background,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _addToLearning(id, text, html);
                    },
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: Text(
                      tr(isSpanish, 'reader_add_to_learning_button', 'Ajouter à Ma Pratique'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.gold,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildInvocationCards(bool isSpanish) {
    final entries = isSpanish ? invocationListEs : invocationList;
    final idPrefix = isSpanish ? '31.invocations-card-es' : '31.invocations-card';

    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        return InvocationCard(
          idPrefix: '$idPrefix-$i',
          entry: entries[i],
        );
      },
    );
  }

  void _navigateTo(int newIndex) {
    final chapter = widget.chapters[newIndex];

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => ReaderPage(
              file: chapter['file']!,
              title: chapter['title']!,
              chapters: widget.chapters,
              index: newIndex,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease_rounded),
            tooltip: tr(isSpanish, 'reader_shrink_text', 'Réduire le texte'),
            onPressed:
                fontScale > _minScale ? () => _changeFontScale(-0.1) : null,
          ),
          IconButton(
            icon: const Icon(Icons.text_increase_rounded),
            tooltip: tr(isSpanish, 'reader_grow_text', 'Agrandir le texte'),
            onPressed:
                fontScale < _maxScale ? () => _changeFontScale(0.1) : null,
          ),
        ],
      ),
      body:
          content.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  children: [
                    Text(
                      '${tr(isSpanish, 'reader_chapter_label', 'Chapitre')} ${widget.index + 1} / ${widget.chapters.length}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (widget.chapters[widget.index]['illustration'] != null)
                      PracticeIllustration(
                        assetPath:
                            widget.chapters[widget.index]['illustration']!,
                        caption: widget.title,
                      ),
                    const SizedBox(height: 12),
                    Expanded(
                      child:
                          widget.file == '31.invocations'
                              ? _buildInvocationCards(isSpanish)
                              : SingleChildScrollView(
                        child: Html(
                          data: content,
                          extensions: [
                            TagExtension(
                              tagsToExtend: {'span'},
                              builder: (context) {
                                final rawText =
                                    context.element?.text.trim() ?? '';
                                if (rawText.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                // rawText reste la base des identifiants
                                // déjà enregistrés dans Ma Pratique.
                                final displayText = htmlFragmentToText(
                                  context.element!.innerHtml,
                                );
                                final group = _groupFor(rawText);
                                final id = group != null
                                    ? '${widget.file}-group-${group.title.hashCode}'
                                    : _invocationId(context.attributes['id'], rawText);
                                final saveText = group?.text ?? displayText;
                                final saveHtml =
                                    group == null ? context.element?.innerHtml.trim() : null;

                                return GestureDetector(
                                  onTap: () => _showLearningDialog(id, saveText, saveHtml, group?.title),
                                  child: Text(
                                    displayText,
                                    style: TextStyle(
                                      color: AppTheme.gold,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14 * fontScale,
                                      decoration:
                                          group != null ? TextDecoration.underline : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                            // La majorité des invocations du livre sont en <b>
                            // (doré), pas en <span> : on les rend tappables
                            // pour "Ma Pratique" sans toucher au HTML.
                            TagExtension(
                              tagsToExtend: {'b'},
                              builder: (context) {
                                final rawText =
                                    context.element?.text.trim() ?? '';
                                if (rawText.isEmpty) {
                                  return const SizedBox.shrink();
                                }

                                final isRouge =
                                    context.attributes['class']?.contains(
                                      'rouge',
                                    ) ??
                                    false;

                                if (isRouge) {
                                  return Text(
                                    htmlFragmentToText(
                                      context.element!.innerHtml,
                                    ),
                                    style: TextStyle(
                                      color: AppTheme.rouge,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14 * fontScale,
                                    ),
                                  );
                                }

                                // rawText reste la base des identifiants
                                // déjà enregistrés dans Ma Pratique.
                                final displayText = htmlFragmentToText(
                                  context.element!.innerHtml,
                                );
                                final group = _groupFor(rawText);
                                final id = group != null
                                    ? '${widget.file}-group-${group.title.hashCode}'
                                    : _invocationId(null, rawText);
                                final saveText = group?.text ?? displayText;
                                // outerHtml (pas innerHtml) : préserve la
                                // balise <b>/<b class="rouge"> elle-même,
                                // nécessaire pour que Ma Pratique applique le
                                // même style que le chapitre lors du rendu.
                                // Non utilisé quand le tap appartient à un
                                // groupe (le texte du groupe est affiché via
                                // HighlightedText, pas via le HTML brut).
                                final saveHtml =
                                    group == null ? context.element?.outerHtml.trim() : null;

                                return GestureDetector(
                                  onTap: () => _showLearningDialog(id, saveText, saveHtml, group?.title),
                                  child: Text(
                                    displayText,
                                    style: TextStyle(
                                      color: AppTheme.gold,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14 * fontScale,
                                      decoration:
                                          group != null ? TextDecoration.underline : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                          style: {
                            "h1": Style(
                              color: AppTheme.accentGreenLight,
                              fontFamily: AppTheme.titleFont,
                              fontSize: FontSize(26 * fontScale),
                              fontWeight: FontWeight.bold,
                              textAlign: TextAlign.center,
                            ),
                            "h2": Style(
                              color: AppTheme.accentGreen,
                              fontSize: FontSize(20 * fontScale),
                              fontWeight: FontWeight.w600,
                            ),
                            "b": Style(
                              color: AppTheme.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: FontSize(14 * fontScale),
                            ),
                            "b.rouge": Style(
                              color: AppTheme.rouge,
                              fontWeight: FontWeight.bold,
                              fontSize: FontSize(14 * fontScale),
                            ),
                            "p": Style(
                              color: AppTheme.textPrimary,
                              fontSize: FontSize(14 * fontScale),
                              lineHeight: LineHeight(1.5),
                            ),
                            "ul": Style(
                              color: AppTheme.textPrimary,
                              fontSize: FontSize(14 * fontScale),
                              lineHeight: LineHeight(1.5),
                              margin: Margins.only(top: 6, bottom: 6),
                              padding: HtmlPaddings.only(left: 8),
                            ),
                            "li": Style(
                              color: AppTheme.textPrimary,
                              fontSize: FontSize(14 * fontScale),
                              lineHeight: LineHeight(1.4),
                            ),
                            "body": Style(
                              fontSize: FontSize(14 * fontScale),
                              color: AppTheme.textPrimary,
                            ),
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _NavButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            label: tr(isSpanish, 'reader_previous', 'Précédent'),
                            alignEnd: false,
                            onPressed:
                                widget.index > 0
                                    ? () => _navigateTo(widget.index - 1)
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _NavButton(
                            icon: Icons.arrow_forward_ios_rounded,
                            label: tr(isSpanish, 'reader_next', 'Suivant'),
                            alignEnd: true,
                            onPressed:
                                widget.index < widget.chapters.length - 1
                                    ? () => _navigateTo(widget.index + 1)
                                    : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool alignEnd;
  final VoidCallback? onPressed;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.alignEnd,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final children = [
      Icon(
        icon,
        size: 13,
        color: enabled ? AppTheme.gold : Colors.white24,
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: TextStyle(
          color: enabled ? AppTheme.gold : Colors.white24,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    ];

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
        minimumSize: const Size(0, 0),
        side: BorderSide(
          color: enabled ? AppTheme.darkGold : Colors.white24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: alignEnd ? children.reversed.toList() : children,
      ),
    );
  }
}
