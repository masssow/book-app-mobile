// File: lib/pages/nafila_detail_page.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/locale_controller.dart';
import '../data/nafilas.dart';
import '../data/nafilas_es.dart';
import '../l10n/ui_strings_es.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../widgets/highlighted_text.dart';
import '../widgets/reading_text_scale.dart';
import '../widgets/nafila_card_widget.dart';

class NafilaDetailPage extends StatefulWidget {
  final int index;

  const NafilaDetailPage({super.key, required this.index});

  @override
  State<NafilaDetailPage> createState() => _NafilaDetailPageState();
}

class _NafilaDetailPageState extends State<NafilaDetailPage> {
  static const _viewportFraction = 0.82;
  static const _cardGap = 8.0;

  late final List<GlobalKey> _cardKeys = List.generate(
    NafilaCardWidget.templateCount,
    (_) => GlobalKey(),
  );
  late final PageController _pageController = PageController(
    viewportFraction: _viewportFraction,
  );
  int _currentPage = 0;
  bool _sharing = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final nights = isSpanish ? nafilaListEs : nafilaList;
    final nafila = nights[widget.index];

    return Scaffold(
      appBar: AppBar(title: Text(nafila['night']!)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ReadingTextScale(
                child: HighlightedText(text: nafila['text']!),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              tr(isSpanish, 'nafila_detail_share_title', 'Partager ce nafila'),
              style: TextStyle(
                color: context.colors.title,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            // La carte garde toujours sa taille réelle (320x427) et n'est que
            // réduite à l'écran : l'image partagée est identique sur tous
            // les téléphones.
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = min(
                  constraints.maxWidth * _viewportFraction - 2 * _cardGap,
                  NafilaCardWidget.cardWidth,
                );
                return SizedBox(
                  height:
                      cardWidth *
                      NafilaCardWidget.cardHeight /
                      NafilaCardWidget.cardWidth,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: NafilaCardWidget.templateCount,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, i) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: _cardGap,
                          ),
                          child: GestureDetector(
                            onTap: () => _openCardPreview(i, nafila, isSpanish),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: RepaintBoundary(
                                key: _cardKeys[i],
                                child: NafilaCardWidget(
                                  night: nafila['night']!,
                                  text: nafila['text']!,
                                  templateIndex: i,
                                  isSpanish: isSpanish,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(NafilaCardWidget.templateCount, (i) {
                final selected = i == _currentPage;
                return AnimatedContainer(
                  duration: AppMotion.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: selected ? 10 : 7,
                  height: selected ? 10 : 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        selected
                            ? context.colors.gold
                            : context.colors.title.withValues(alpha: 0.4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: _sharing ? null : () => _shareCard(_currentPage),
              icon: const Icon(Icons.share),
              label: Text(
                _sharing
                    ? (isSpanish ? 'Generando...' : 'Génération...')
                    : (isSpanish
                        ? 'Compartir esta tarjeta'
                        : 'Partager cette carte'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.gold,
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            SizedBox(height: 16 + MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  void _openCardPreview(int index, Map<String, String> nafila, bool isSpanish) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: FittedBox(
                  child: NafilaCardWidget(
                    night: nafila['night']!,
                    text: nafila['text']!,
                    templateIndex: index,
                    isSpanish: isSpanish,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed:
                    _sharing
                        ? null
                        : () async {
                          await _shareCard(index);
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }
                        },
                icon: const Icon(Icons.share),
                label: Text(
                  _sharing
                      ? (isSpanish ? 'Generando...' : 'Génération...')
                      : (isSpanish
                          ? 'Compartir esta tarjeta'
                          : 'Partager cette carte'),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(220, 50),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareCard(int index) async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _cardKeys[index].currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      // Pas de fichiers temporaires sur le web : l'image part de la mémoire.
      if (kIsWeb) {
        final name = 'nafila_${widget.index}.png';
        await Share.shareXFiles([
          XFile.fromData(bytes, mimeType: 'image/png', name: name),
        ], fileNameOverrides: [name]);
        return;
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/nafila_${widget.index}.png');
      await file.writeAsBytes(bytes);

      if (!mounted) return;
      await Share.shareXFiles([XFile(file.path)], text: 'Khouratoul Ayni');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erreur lors du partage : $e')));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}
