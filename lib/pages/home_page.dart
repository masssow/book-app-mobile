// File: lib/pages/home_page.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/learning_controller.dart';
import '../controllers/locale_controller.dart';
import '../services/storage_service.dart';
import '../services/update_service.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import '../utils/practice_title.dart';
import '../utils/route_observer.dart';
import '../widgets/app_drawer.dart';
import '../widgets/home_card.dart';
import '../widgets/soft_motion.dart';
import '../reader/reader_page.dart';
import '../data/chapters.dart';
import '../data/chapters_es.dart';
import '../data/nafilas.dart';
import '../data/nafilas_es.dart';
import '../l10n/ui_strings_es.dart';
import 'chapter_list_page.dart';
import 'learning_page.dart';
import 'nafilas_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  LastRead? _lastRead;
  int _readCount = 0;
  DateTime? _ramadanStart;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _offerUpdate();
    // La nuit affichée doit suivre la date si l'app est restée ouverte.
    _lifecycle = AppLifecycleListener(onResume: _loadProgress);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => _loadProgress();

  Future<void> _loadProgress() async {
    final lastRead = await StorageService.getLastRead();
    final read = await StorageService.getReadChapters();
    final ramadanStart = await StorageService.getRamadanStartDate();
    if (!mounted) return;
    setState(() {
      _lastRead = lastRead;
      _readCount = read.length;
      _ramadanStart = ramadanStart;
    });
  }

  Future<void> _offerUpdate() async {
    if (!await UpdateService.offerUpdate() || !mounted) return;
    final isSpanish = context.read<LocaleController>().isSpanish;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(isSpanish, 'update_ready', 'La nouvelle version est prête.'),
        ),
        persist: true,
        showCloseIcon: true,
        action: SnackBarAction(
          label: tr(isSpanish, 'update_install', 'Installer'),
          onPressed: UpdateService.install,
        ),
      ),
    );
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final chapters = isSpanish ? chapterListEs : chapterList;

    return Scaffold(
      drawer: const AppDrawer(),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        iconTheme: IconThemeData(color: context.colors.text, size: 28),
      ),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            const _HomeBackground(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                // Laisse le visage dégagé au-dessus du titre.
                MediaQuery.sizeOf(context).width * 0.62,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeTitle(isSpanish: isSpanish),
                  const SizedBox(height: 24),
                  FadeSlideIn(child: _buildReadingCard(isSpanish, chapters)),
                  const SizedBox(height: 12),
                  FadeSlideIn(
                    index: 1,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: HomeCard(
                              vertical: true,
                              icon: Icons.auto_stories_rounded,
                              title: tr(
                                isSpanish,
                                'drawer_chapters',
                                'Chapitres',
                              ),
                              subtitle: tr(
                                isSpanish,
                                'home_chapters_hint',
                                'Parcourir tout le livre',
                              ),
                              onTap: () => _open(const ChapterListPage()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _buildLearningCard(isSpanish)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeSlideIn(index: 2, child: _buildNafilasCard(isSpanish)),
                  const SizedBox(height: 28),
                  Text(
                    tr(
                      isSpanish,
                      'home_translation_credit',
                      'TRADUIT DU WOLOFAL PAR LA DAHIRA\nSAFÎNATOUL-AMAN DES ENSEIGNANTS DE KAOLACK',
                    ),
                    style: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingCard(bool isSpanish, List<Map<String, String>> chapters) {
    final lastRead = _lastRead;
    if (lastRead == null || lastRead.index >= chapters.length) {
      return HomeCard(
        filled: true,
        icon: Icons.menu_book_rounded,
        title: tr(isSpanish, 'home_start_reading', 'Commencer la lecture'),
        subtitle: chapters.first['title']!,
        onTap: () => _open(const ChapterListPage()),
      );
    }

    final chapter = chapters[lastRead.index];
    return HomeCard(
      filled: true,
      icon: Icons.menu_book_rounded,
      title: tr(isSpanish, 'home_continue_reading', 'Continuer la lecture'),
      subtitle: chapter['title']!,
      progress: _readCount / chapters.length,
      detail:
          '$_readCount / ${chapters.length} ${tr(isSpanish, 'home_chapters_read', 'chapitres lus')}',
      onTap:
          () => _open(
            ReaderPage(
              file: chapter['file']!,
              title: chapter['title']!,
              chapters: chapters,
              index: lastRead.index,
            ),
          ),
    );
  }

  Widget _buildLearningCard(bool isSpanish) {
    final items = context.watch<LearningController>().items.values;
    final learned = items.where((item) => item.learned).length;
    // Du plus récent au plus ancien ; plusieurs invocations peuvent venir du
    // même titre, qu'on n'affiche qu'une fois.
    final chapters = isSpanish ? chapterListEs : chapterList;
    final lastTitles =
        items
            .toList()
            .reversed
            .map((item) => practiceTitle(item, chapters))
            .nonNulls
            .toSet()
            .take(2)
            .toList();

    return HomeCard(
      vertical: true,
      icon: Icons.workspace_premium_rounded,
      title: tr(isSpanish, 'drawer_learning', 'Ma Pratique'),
      subtitle:
          items.isEmpty
              ? tr(
                isSpanish,
                'home_learning_hint',
                'Vos invocations à apprendre',
              )
              : '$learned / ${items.length} ${tr(isSpanish, 'home_learned', 'apprises')}',
      items: lastTitles,
      onTap: () => _open(const LearningPage()),
    );
  }

  /// Titre de la nafila du jour, avec le même calcul que les rappels : la nuit
  /// n a lieu le soir du jour (début + n). Null hors du Ramadan réglé.
  String? _nightOfToday(List<Map<String, String>> nights) {
    final start = _ramadanStart;
    if (start == null) return null;
    final now = DateTime.now();
    // En UTC : un changement d'heure ne décale pas le nombre de jours.
    final index =
        DateTime.utc(
          now.year,
          now.month,
          now.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    return index >= 0 && index < nights.length ? nights[index]['night'] : null;
  }

  Widget _buildNafilasCard(bool isSpanish) {
    final start = _ramadanStart;
    // Une date de l'an dernier n'a plus d'intérêt : on réaffiche l'invitation.
    final isCurrent =
        start != null &&
        DateTime.now().isBefore(start.add(const Duration(days: 30)));
    final tonight = _nightOfToday(isSpanish ? nafilaListEs : nafilaList);

    return HomeCard(
      icon: Icons.nightlight_round,
      title: tr(isSpanish, 'drawer_nafilas', 'Nafilas Ramadan'),
      subtitle:
          tonight ??
          (isCurrent
              ? '${tr(isSpanish, 'nafilas_start_set_prefix', 'Premier jour de Ramadan réglé au')} ${start.day}/${start.month}/${start.year}'
              // Pas de rappels dans la version web.
              : kIsWeb
              ? tr(
                isSpanish,
                'home_nafilas_hint_web',
                'Une prière pour chaque nuit',
              )
              : tr(
                isSpanish,
                'home_nafilas_hint',
                'Une prière pour chaque nuit, avec un rappel le soir',
              )),
      onTap: () => _open(const NafilasListPage()),
    );
  }
}

/// Photo de l'auteur, non retouchée, en arrière-plan du haut de l'écran :
/// un voile de la couleur du fond la fond dans l'app et garde les textes lisibles.
class _HomeBackground extends StatelessWidget {
  const _HomeBackground();

  @override
  Widget build(BuildContext context) {
    final veil = context.colors.background;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: Alignment.topCenter,
      child: AspectRatio(
        // Proportions de la photo : elle remplit la largeur sans être agrandie
        // davantage, car sa définition est faible.
        aspectRatio: 812 / 992,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              // Évite un filet clair sous le voile (arrondi de pixels).
              bottom: 2,
              child: Image.asset(
                'assets/images/cheikh_image_fondV2.png',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                semanticLabel: 'Cheikh Abo Madyana Shouhaïbou Mbacké',
                // Apparaît en douceur une fois l'image décodée.
                frameBuilder:
                    (_, image, frame, wasSync) =>
                        wasSync
                            ? image
                            : AnimatedOpacity(
                              opacity: frame == null ? 0 : 1,
                              duration: AppMotion.slow,
                              curve: AppMotion.curve,
                              child: image,
                            ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    veil.withValues(alpha: isDark ? 0.6 : 0.3),
                    veil.withValues(alpha: isDark ? 0.4 : 0.1),
                    veil.withValues(alpha: 0.85),
                    veil,
                  ],
                  stops: const [0, 0.3, 0.62, 0.95],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTitle extends StatelessWidget {
  final bool isSpanish;

  const _HomeTitle({required this.isSpanish});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          child: Text(
            'KHOURATOUL AYNI',
            style: TextStyle(
              color: context.colors.gold,
              fontFamily: AppTheme.titleFont,
              fontSize: 36,
              letterSpacing: 1.5,
              shadows: [
                Shadow(color: context.colors.background, blurRadius: 12),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          tr(isSpanish, 'home_tagline', 'Conseil à un ami'),
          style: TextStyle(
            color: context.colors.text,
            fontSize: 19,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr(
            isSpanish,
            'home_treatise_line',
            'Traité Soufi et de Jurisprudence\nPar Cheikh Abo Madyana Shouhaïbou Mbacke\n(1918 - 1991)',
          ),
          style: TextStyle(
            color: context.colors.text,
            fontSize: 14,
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
