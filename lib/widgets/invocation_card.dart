// File: lib/widgets/invocation_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/learning_controller.dart';
import '../controllers/locale_controller.dart';
import '../data/invocations.dart';
import '../l10n/ui_strings_es.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'highlighted_text.dart';
import 'soft_motion.dart';

/// Carte affichant une invocation (titre + texte surligné) avec un bouton
/// dédié pour l'ajouter à "Ma Pratique". Si l'entrée a des enfants
/// (ex. "Lecture du Coran" regroupant les du'as de prosternation par
/// sourate), ils sont affichés en dessous, repliables.
class InvocationCard extends StatefulWidget {
  final String idPrefix;
  final InvocationEntry entry;

  /// Invocation à montrer à l'ouverture (dépliée et surlignée), et la clé à
  /// poser dessus pour pouvoir défiler jusqu'à elle.
  final String? targetId;
  final Key? targetKey;

  const InvocationCard({
    super.key,
    required this.idPrefix,
    required this.entry,
    this.targetId,
    this.targetKey,
  });

  @override
  State<InvocationCard> createState() => _InvocationCardState();
}

class _InvocationCardState extends State<InvocationCard> {
  late bool _expanded = [
    for (var i = 1; i <= widget.entry.children.length; i++)
      '${widget.idPrefix}-$i',
  ].contains(widget.targetId);

  Widget _markTarget(String id, Widget tile) =>
      id == widget.targetId
          ? ArrivalHighlight(key: widget.targetKey, child: tile)
          : tile;

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final entry = widget.entry;
    final hasChildren = entry.children.isNotEmpty;
    final id = '${widget.idPrefix}-0';
    final isSalawat = entry.category == 'salawat';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(12),
        border:
            isSalawat
                ? Border(
                  left: BorderSide(color: context.colors.heading, width: 3),
                )
                : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _markTarget(
              id,
              _InvocationTile(
                id: id,
                title: entry.title,
                text: entry.text,
                isSalawat: isSalawat,
                isSpanish: isSpanish,
              ),
            ),
            if (hasChildren) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Row(
                  children: [
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: context.colors.title,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        isSpanish
                            ? (_expanded
                                ? 'Ocultar las ${entry.children.length} invocaciones'
                                : 'Ver las ${entry.children.length} invocaciones')
                            : (_expanded
                                ? 'Masquer les ${entry.children.length} invocations'
                                : 'Voir les ${entry.children.length} invocations'),
                        style: TextStyle(
                          color: context.colors.title,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SoftExpand(
                expanded: _expanded,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, top: 8),
                  child: Column(
                    children: [
                      for (var i = 0; i < entry.children.length; i++) ...[
                        if (i > 0) const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: context.colors.title.withValues(
                                  alpha: 0.4,
                                ),
                                width: 2,
                              ),
                            ),
                          ),
                          padding: const EdgeInsets.only(left: 10),
                          child: _markTarget(
                            '${widget.idPrefix}-${i + 1}',
                            _InvocationTile(
                              id: '${widget.idPrefix}-${i + 1}',
                              title: entry.children[i].title,
                              text: entry.children[i].text,
                              isSpanish: isSpanish,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InvocationTile extends StatelessWidget {
  final String id;
  final String title;
  final String text;
  final bool isSalawat;
  final bool isSpanish;

  const _InvocationTile({
    required this.id,
    required this.title,
    required this.text,
    this.isSalawat = false,
    this.isSpanish = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LearningController>(
      builder: (context, controller, _) {
        final tracked = controller.isTracked(id);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isSalawat) ...[
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: context.colors.heading,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            color: context.colors.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  HighlightedText(text: text),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              icon: AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder:
                    (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                child: Icon(
                  key: ValueKey(tracked),
                  tracked ? Icons.bookmark : Icons.bookmark_add_outlined,
                  color:
                      tracked
                          ? context.colors.gold
                          : context.colors.textSecondary,
                ),
              ),
              tooltip: tr(
                isSpanish,
                tracked
                    ? 'invocation_already_tracked'
                    : 'invocation_add_tracked',
                tracked ? 'Déjà dans Ma Pratique' : 'Ajouter à Ma Pratique',
              ),
              onPressed:
                  tracked
                      ? null
                      : () => controller.addInvocation(
                        id,
                        text,
                        sourceFile: '31.invocations',
                        title: title,
                      ),
            ),
          ],
        );
      },
    );
  }
}
