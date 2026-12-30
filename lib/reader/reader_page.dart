// File: lib/reader/reader_page.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:html/dom.dart' as dom;
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';

import '../controllers/learning_controller.dart';
import '../controllers/locale_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/chapter_invocations/registry.dart';
import '../data/chapter_invocations/registry_es.dart';
import '../data/invocations.dart';
import '../data/invocations_es.dart';
import '../l10n/ui_strings_es.dart';
import '../services/storage_service.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../utils/html_text.dart';
import '../widgets/invocation_card.dart';
import '../widgets/practice_illustration.dart';
import '../widgets/reading_text_scale.dart';
import '../widgets/soft_motion.dart';

/// Nombre de chapitres lus avant de proposer une notation de l'app.
const _kReviewPromptThreshold = 3;

typedef _Passage =
    ({String id, String text, String? html, String? groupTitle});

class ReaderPage extends StatefulWidget {
  final String file;
  final String title;
  final List<Map<String, String>> chapters;
  final int index;

  /// Passage enregistré dans Ma Pratique à montrer à l'ouverture.
  final ({String id, String text, int? position})? target;

  const ReaderPage({
    super.key,
    required this.file,
    required this.title,
    required this.chapters,
    required this.index,
    this.target,
  });

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  String content = '';
  bool isSpanish = false;
  final _targetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    isSpanish = context.read<LocaleController>().isSpanish;
    _loadHtml();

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
    // La version web n'a pas de fiche sur un store.
    if (kIsWeb) return;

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
                style: TextStyle(color: context.colors.text, fontSize: 16, height: 1.4),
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
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadHtml() async {
    final folder = isSpanish ? 'assets/chapters_es' : 'assets/chapters';
    try {
      final data = await rootBundle.loadString(
        '$folder/${widget.file}.html',
      );

      if (mounted) {
        setState(() => content = data);
        _scrollToTarget();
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

  static bool _isRouge(dom.Element element) =>
      element.localName == 'b' && element.classes.contains('rouge');

  static bool _isTappable(dom.Element element) =>
      element.text.trim().isNotEmpty && !_isRouge(element);

  /// Ce que Ma Pratique enregistre pour un passage du chapitre.
  _Passage _passageOf(dom.Element element) {
    // Le texte brut reste la base des identifiants déjà enregistrés.
    final rawText = element.text.trim();
    final group = _groupFor(rawText);
    if (group != null) {
      return (
        id: '${widget.file}-group-${group.title.hashCode}',
        text: group.text,
        // Le texte du groupe est affiché via HighlightedText.
        html: null,
        groupTitle: group.title,
      );
    }

    final isSpan = element.localName == 'span';
    return (
      id: _invocationId(isSpan ? element.attributes['id'] : null, rawText),
      text: htmlFragmentToText(element.innerHtml),
      // outerHtml garde la balise <b>, nécessaire pour que Ma Pratique
      // applique le même style que le chapitre.
      html: (isSpan ? element.innerHtml : element.outerHtml).trim(),
      groupTitle: null,
    );
  }

  static dom.Element _rootOf(dom.Element element) {
    var root = element;
    while (root.parent != null) {
      root = root.parent!;
    }
    return root;
  }

  static List<dom.Element> _passagesIn(dom.Element element) =>
      _rootOf(element).querySelectorAll('b, span');

  /// Titre le plus proche au-dessus du passage. Au chapitre des nafilas, les
  /// nuits sont écrites en <b class="rouge"> et non en <h2>.
  static String? _headingAbove(dom.Element passage) {
    String? heading;
    for (final element in _rootOf(
      passage,
    ).querySelectorAll('h1, h2, h3, b, span')) {
      if (identical(element, passage)) break;
      final isHeading = element.localName!.startsWith('h');
      if (!isHeading && !_isRouge(element)) continue;
      final text =
          htmlFragmentToText(
            element.innerHtml,
          ).replaceFirst(RegExp(r'[\s:,]+$'), '').trim();
      if (text.isNotEmpty) heading = text;
    }
    return heading;
  }

  /// Passage demandé par Ma Pratique : celui touché à l'enregistrement, ou à
  /// défaut (entrée ancienne) le premier au même contenu. En dernier recours,
  /// celui qui a le même rang : les versions française et espagnole d'un
  /// chapitre ont les mêmes passages dans le même ordre.
  dom.Element? _findTarget(dom.Element anyPassage) {
    final target = widget.target;
    if (target == null) return null;

    final passages = _passagesIn(anyPassage);
    final position = target.position;
    dom.Element? first;
    for (final (i, element) in passages.indexed) {
      if (!_isTappable(element)) continue;
      // Le texte compte aussi : l'identifiant change avec les espaces du
      // fichier, qui diffèrent d'une langue à l'autre.
      final passage = _passageOf(element);
      if (passage.id != target.id && passage.text != target.text) continue;
      if (position == null || position == i) return element;
      first ??= element;
    }
    if (first != null || position == null || position >= passages.length) {
      return first;
    }
    final samePosition = passages[position];
    return _isTappable(samePosition) ? samePosition : null;
  }

  // Recherché une seule fois par analyse du chapitre par Html.
  dom.Element? _targetRoot;
  dom.Element? _targetElement;

  dom.Element? _targetIn(dom.Element element) {
    if (widget.target == null) return null;
    final root = _rootOf(element);
    if (!identical(root, _targetRoot)) {
      _targetRoot = root;
      _targetElement = _findTarget(element);
    }
    return _targetElement;
  }

  void _scrollToTarget() {
    if (widget.target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = _targetKey.currentContext;
      if (targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.2,
        duration: AppMotion.slow,
        curve: AppMotion.curve,
      );
    });
  }

  Widget _buildPassage(
    dom.Element element,
    AppColors colors,
    double fontScale,
  ) {
    if (element.text.trim().isEmpty) return const SizedBox.shrink();

    final displayText = htmlFragmentToText(element.innerHtml);
    final style = TextStyle(
      color: colors.gold,
      fontWeight: FontWeight.bold,
      fontSize: 14 * fontScale,
    );
    if (_isRouge(element)) {
      return Text(displayText, style: style.copyWith(color: colors.rouge));
    }

    final passage = _passageOf(element);
    final text = GestureDetector(
      onTap: () => _showLearningDialog(element, passage),
      child: Text(
        displayText,
        style: style.copyWith(
          decoration:
              passage.groupTitle != null ? TextDecoration.underline : null,
        ),
      ),
    );

    if (!identical(_targetIn(element), element)) return text;
    return ArrivalHighlight(key: _targetKey, child: text);
  }

  Future<void> _addToLearning(dom.Element element, _Passage passage) async {
    await context.read<LearningController>().addInvocation(
          passage.id,
          passage.text,
          html: passage.html,
          sourceFile: widget.file,
          sourcePosition: _passagesIn(element).indexOf(element),
          title: passage.groupTitle ?? _headingAbove(element),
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

  void _showLearningDialog(dom.Element element, _Passage passage) {
    final groupTitle = passage.groupTitle;
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr(isSpanish, 'reader_add_to_learning_title', 'Ajouter à Ma Pratique ?'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.colors.text,
                    ),
                  ),
                  if (groupTitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      groupTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: context.colors.text,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _addToLearning(element, passage);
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

    // Pas de ListView : défiler jusqu'à une carte suppose qu'elle existe.
    return SingleChildScrollView(
      child: Column(
        spacing: 12,
        children: [
          for (final (i, entry) in entries.indexed)
            InvocationCard(
              idPrefix: '$idPrefix-$i',
              entry: entry,
              targetId: widget.target?.id,
              targetKey: _targetKey,
            ),
        ],
      ),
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
    final colors = context.colors;
    final settings = context.watch<SettingsController>();
    final fontScale = settings.textScale;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease_rounded),
            tooltip: tr(isSpanish, 'reader_shrink_text', 'Réduire le texte'),
            onPressed:
                fontScale > SettingsController.minTextScale
                    ? () => settings.setTextScale(fontScale - 0.1)
                    : null,
          ),
          IconButton(
            icon: const Icon(Icons.text_increase_rounded),
            tooltip: tr(isSpanish, 'reader_grow_text', 'Agrandir le texte'),
            onPressed:
                fontScale < SettingsController.maxTextScale
                    ? () => settings.setTextScale(fontScale + 0.1)
                    : null,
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
                              ? ReadingTextScale(
                                child: _buildInvocationCards(isSpanish),
                              )
                              : SingleChildScrollView(
                        child: Html(
                          data: content,
                          extensions: [
                            // La majorité des invocations du livre sont en <b>
                            // (doré), pas en <span> : les deux sont tappables
                            // pour "Ma Pratique" sans toucher au HTML.
                            TagExtension(
                              tagsToExtend: {'b', 'span'},
                              builder:
                                  (context) => _buildPassage(
                                    context.element!,
                                    colors,
                                    fontScale,
                                  ),
                            ),
                          ],
                          style: {
                            "h1": Style(
                              color: colors.heading,
                              fontFamily: AppTheme.titleFont,
                              fontSize: FontSize(26 * fontScale),
                              fontWeight: FontWeight.bold,
                              textAlign: TextAlign.center,
                            ),
                            "h2": Style(
                              color: colors.subheading,
                              fontSize: FontSize(20 * fontScale),
                              fontWeight: FontWeight.w600,
                            ),
                            "b": Style(
                              color: colors.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: FontSize(14 * fontScale),
                            ),
                            "b.rouge": Style(
                              color: colors.rouge,
                              fontWeight: FontWeight.bold,
                              fontSize: FontSize(14 * fontScale),
                            ),
                            "p": Style(
                              color: colors.text,
                              fontSize: FontSize(14 * fontScale),
                              lineHeight: const LineHeight(1.5),
                            ),
                            "ul": Style(
                              color: colors.text,
                              fontSize: FontSize(14 * fontScale),
                              lineHeight: const LineHeight(1.5),
                              margin: Margins.only(top: 6, bottom: 6),
                              padding: HtmlPaddings.only(left: 8),
                            ),
                            "li": Style(
                              color: colors.text,
                              fontSize: FontSize(14 * fontScale),
                              lineHeight: const LineHeight(1.4),
                            ),
                            "body": Style(
                              fontSize: FontSize(14 * fontScale),
                              color: colors.text,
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
        color: enabled ? context.colors.gold : context.colors.textFaint,
      ),
      const SizedBox(width: 6),
      Text(
        label,
        style: TextStyle(
          color: enabled ? context.colors.gold : context.colors.textFaint,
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
          color: enabled ? context.colors.title : context.colors.textFaint,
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
