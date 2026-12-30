// File: lib/pages/learning_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';

import '../controllers/learning_controller.dart';
import '../controllers/locale_controller.dart';
import '../data/chapters.dart';
import '../data/chapters_es.dart';
import '../l10n/ui_strings_es.dart';
import '../reader/reader_page.dart';
import '../services/storage_service.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../utils/practice_title.dart';
import '../widgets/highlighted_text.dart';
import '../widgets/reading_text_scale.dart';

class LearningPage extends StatelessWidget {
  const LearningPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(isSpanish, 'learning_page_title', 'Ma Pratique')),
      ),
      body: Consumer<LearningController>(
        builder: (context, controller, _) {
          final entries = controller.items.entries.toList();

          if (entries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  tr(
                    isSpanish,
                    'learning_empty',
                    'Aucune invocation ajoutée pour le moment.\n'
                        'Touchez un passage en doré dans un chapitre pour l\'ajouter ici.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              ),
            );
          }

          final learnedCount = entries.where((e) => e.value.learned).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isSpanish
                      ? '$learnedCount / ${entries.length} prácticas realizadas/aprendidas'
                      : '$learnedCount / ${entries.length} pratiques réalisées/apprises',
                  style: TextStyle(
                    color: context.colors.title,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final id = entries[i].key;
                    final item = entries[i].value;

                    return _LearningTile(
                      id: id,
                      item: item,
                      isSpanish: isSpanish,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Longueur de texte au-delà de laquelle une carte est repliée par défaut
/// avec un bouton "Voir plus" (les invocations regroupées, ex. le Nodd ou
/// les longues doha, peuvent faire plusieurs centaines de caractères).
const _kLongTextThreshold = 220;

class _LearningTile extends StatefulWidget {
  final String id;
  final LearningItem item;
  final bool isSpanish;

  const _LearningTile({
    required this.id,
    required this.item,
    required this.isSpanish,
  });

  @override
  State<_LearningTile> createState() => _LearningTileState();
}

class _LearningTileState extends State<_LearningTile> {
  bool _expanded = false;

  void _openSourceChapter(BuildContext context) {
    final sourceFile = widget.item.sourceFile;
    if (sourceFile == null) return;

    final chapters = widget.isSpanish ? chapterListEs : chapterList;
    final index = chapters.indexWhere((c) => c['file'] == sourceFile);
    if (index == -1) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => ReaderPage(
              file: sourceFile,
              title: chapters[index]['title']!,
              chapters: chapters,
              index: index,
              target: (
                id: widget.id,
                text: widget.item.text,
                position: widget.item.sourcePosition,
              ),
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<LearningController>();
    final id = widget.id;
    final item = widget.item;
    final isSpanish = widget.isSpanish;
    final isLong = item.text.length > _kLongTextThreshold;
    final title = practiceTitle(item, isSpanish ? chapterListEs : chapterList);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: item.learned,
              activeColor: context.colors.gold,
              onChanged: (_) => controller.toggleLearned(id),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 6),
                      child: Text(
                        title,
                        style: TextStyle(
                          color: context.colors.heading,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openSourceChapter(context),
                    child: AnimatedSize(
                    duration: AppMotion.medium,
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: isLong && !_expanded
                      ? ClipRect(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 90),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: _InvocationText(item: item),
                          ),
                        ),
                      )
                      : _InvocationText(item: item),
                  ),
                  ),
                  if (isLong)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _expanded = !_expanded),
                        child: Text(
                          _expanded
                              ? (isSpanish ? 'Ver menos' : 'Voir moins')
                              : (isSpanish ? 'Ver más' : 'Voir plus'),
                          style: TextStyle(
                            color: context.colors.heading,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  // Wrap : les boutons passent à la ligne sur petit écran.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        isSpanish
                            ? 'Recitaciones: ${item.count}'
                            : 'Récitations : ${item.count}',
                        style: TextStyle(color: context.colors.textSecondary),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.sourceFile != null)
                            IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              icon: Icon(
                                Icons.menu_book_rounded,
                                color: context.colors.gold,
                              ),
                              onPressed: () => _openSourceChapter(context),
                              tooltip:
                                  isSpanish
                                      ? 'Abrir el capítulo'
                                      : 'Ouvrir le chapitre',
                            ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            icon: Icon(
                              Icons.add_circle_outline,
                              color: context.colors.gold,
                            ),
                            onPressed: () => controller.incrementCount(id),
                            tooltip:
                                isSpanish
                                    ? 'Añadir una recitación'
                                    : 'Ajouter une récitation',
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            icon: Icon(
                              Icons.refresh,
                              color: context.colors.textSecondary,
                            ),
                            onPressed: () => controller.resetCount(id),
                            tooltip:
                                isSpanish
                                    ? 'Reiniciar el contador'
                                    : 'Réinitialiser le compteur',
                          ),
                          IconButton(
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            icon: Icon(
                              Icons.delete_outline,
                              color: context.colors.textSecondary,
                            ),
                            onPressed: () => controller.removeInvocation(id),
                            tooltip: isSpanish ? 'Quitar' : 'Retirer',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rend le passage sauvegardé avec exactement le même style que dans le
/// chapitre d'origine :
/// - entrées venant du lecteur HTML générique (balises <b>/<span>) :
///   fragment HTML capturé au moment du tap (LearningItem.html), rendu avec
///   les mêmes styles doré/rouge que le chapitre.
/// - entrées venant des cartes d'invocation du chapitre 31 (pas de balise
///   <b>/<span>, juste des guillemets «»/"" à surligner) : pas de `html`
///   stocké, on retombe sur HighlightedText, le même widget que la carte
///   d'origine (lib/widgets/invocation_card.dart) — texte blanc avec
///   guillemets dorés, PAS un flat doré.
class _InvocationText extends StatelessWidget {
  final LearningItem item;

  const _InvocationText({required this.item});

  @override
  Widget build(BuildContext context) =>
      ReadingTextScale(child: _buildText(context));

  Widget _buildText(BuildContext context) {
    final html = item.html;
    if (html == null || html.isEmpty) {
      return HighlightedText(
        text: item.text,
        baseStyle: TextStyle(
          color: context.colors.text,
          fontWeight: FontWeight.w600,
        ),
        strikethrough: item.learned,
      );
    }

    return Html(
      data: html,
      style: {
        "body": Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          color: context.colors.text,
          fontWeight: FontWeight.w600,
          textDecoration: item.learned ? TextDecoration.lineThrough : null,
        ),
        "b": Style(color: context.colors.gold, fontWeight: FontWeight.bold),
        "b.rouge": Style(
          color: context.colors.rouge,
          fontWeight: FontWeight.bold,
        ),
      },
    );
  }
}
