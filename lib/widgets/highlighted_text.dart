// File: lib/widgets/highlighted_text.dart
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Affiche un texte en surlignant en doré les segments entre guillemets
/// («»/"") — typiquement des noms de sourates ou formules d'invocation —
/// sans en altérer le contenu. Les lignes commençant par "- " (listes en
/// tirets présentes dans le texte source) sont affichées comme des puces
/// indentées plutôt qu'en texte continu.
class HighlightedText extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;
  final bool strikethrough;

  const HighlightedText({
    super.key,
    required this.text,
    this.baseStyle,
    this.strikethrough = false,
  });

  static final _quotedPattern = RegExp(r'[«"][^»"]+[»"]');

  static List<TextSpan> _highlightSpans(String line, Color gold) {
    final spans = <TextSpan>[];
    var lastEnd = 0;

    for (final match in _quotedPattern.allMatches(line)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: line.substring(lastEnd, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            color: gold,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      lastEnd = match.end;
    }
    if (lastEnd < line.length) {
      spans.add(TextSpan(text: line.substring(lastEnd)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedBase =
        baseStyle ?? TextStyle(color: colors.text, height: 1.5);
    final style = strikethrough
        ? resolvedBase.copyWith(decoration: TextDecoration.lineThrough)
        : resolvedBase;
    final lines = text.split('\n');

    if (lines.length == 1) {
      return Text.rich(
        TextSpan(style: style, children: _highlightSpans(text, colors.gold)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) const SizedBox(height: 4),
          _buildLine(lines[i], style, colors),
        ],
      ],
    );
  }

  Widget _buildLine(String line, TextStyle style, AppColors colors) {
    final trimmed = line.trimLeft();
    final isBullet = trimmed.startsWith('- ');

    if (!isBullet) {
      return Text.rich(
        TextSpan(style: style, children: _highlightSpans(line, colors.gold)),
      );
    }

    final content = trimmed.substring(2);
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: style.copyWith(color: colors.title)),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: style,
                children: _highlightSpans(content, colors.gold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
