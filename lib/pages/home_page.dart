// File: lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/learning_controller.dart';
import '../controllers/locale_controller.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/route_observer.dart';
import '../widgets/home_card.dart';
import '../reader/reader_page.dart';
import '../data/chapters.dart';
import '../data/chapters_es.dart';
import '../l10n/ui_strings_es.dart';
import 'chapter_list_page.dart';
import 'learning_page.dart';
import 'nafilas_list_page.dart';
import 'about_page.dart' as about;
import 'contact_page.dart' as contact;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  LastRead? _lastRead;
  int _readCount = 0;
  DateTime? _ramadanStart;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) routeObserver.subscribe(this, route);
  }

  @override
  void dispose() {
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

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final chapters = isSpanish ? chapterListEs : chapterList;

    // Sélecteur de langue espagnol masqué : contenu pas encore relu par le
    // traducteur. La logique LocaleController reste en place, la langue par
    // défaut étant 'fr' pour tous les utilisateurs.
    return Scaffold(
      drawer: _buildDrawer(context, isSpanish, chapters),
      extendBodyBehindAppBar: true,
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _HomeHeader(isSpanish: isSpanish),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildReadingCard(isSpanish, chapters),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: HomeCard(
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
                  const SizedBox(height: 12),
                  _buildNafilasCard(isSpanish),
                  const SizedBox(height: 28),
                  Text(
                    tr(
                      isSpanish,
                      'home_translation_credit',
                      'TRADUIT DU WOLOFAL PAR LA DAHIRA\nSAFÎNATOUL-AMAN DES ENSEIGNANTS DE KAOLACK',
                    ),
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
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
        highlighted: true,
        icon: Icons.menu_book_rounded,
        title: tr(isSpanish, 'home_start_reading', 'Commencer la lecture'),
        subtitle: chapters.first['title']!,
        onTap: () => _open(const ChapterListPage()),
      );
    }

    final chapter = chapters[lastRead.index];
    return HomeCard(
      highlighted: true,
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

    return HomeCard(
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
      onTap: () => _open(const LearningPage()),
    );
  }

  Widget _buildNafilasCard(bool isSpanish) {
    final start = _ramadanStart;
    // Une date de l'an dernier n'a plus d'intérêt : on réaffiche l'invitation.
    final isCurrent =
        start != null &&
        DateTime.now().isBefore(start.add(const Duration(days: 30)));

    return HomeCard(
      icon: Icons.nightlight_round,
      title: tr(isSpanish, 'drawer_nafilas', 'Nafilas Ramadan'),
      subtitle:
          isCurrent
              ? '${tr(isSpanish, 'nafilas_start_set_prefix', 'Premier jour de Ramadan réglé au')} ${start.day}/${start.month}/${start.year}'
              : tr(
                isSpanish,
                'home_nafilas_hint',
                'Une prière pour chaque nuit, avec un rappel le soir',
              ),
      onTap: () => _open(const NafilasListPage()),
    );
  }

  Widget _buildDrawer(
    BuildContext context,
    bool isSpanish,
    List<Map<String, String>> chapters,
  ) {
    return Drawer(
      backgroundColor: AppTheme.drawerBackground,
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close_rounded, color: AppTheme.darkGold),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.transparent),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                tr(isSpanish, 'menu', 'Menu'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkGold,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _ChaptersSection(
                  isSpanish: isSpanish,
                  chapters: chapters,
                  onChapterTap: (i, chapter) {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => ReaderPage(
                              file: chapter['file']!,
                              title: chapter['title']!,
                              chapters: chapters,
                              index: i,
                            ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppTheme.darkGold,
                  ),
                  title: Text(
                    tr(isSpanish, 'drawer_learning', 'Ma Pratique'),
                    style: const TextStyle(
                      color: AppTheme.drawerText,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.darkGold,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LearningPage()),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.nightlight_round,
                    color: AppTheme.darkGold,
                  ),
                  title: Text(
                    tr(isSpanish, 'drawer_nafilas', 'Nafilas Ramadan'),
                    style: const TextStyle(
                      color: AppTheme.drawerText,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.darkGold,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NafilasListPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.info_rounded,
                    color: AppTheme.darkGold,
                  ),
                  title: Text(
                    tr(isSpanish, 'drawer_about', 'À propos'),
                    style: const TextStyle(
                      color: AppTheme.drawerText,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.darkGold,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const about.AboutPage(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.alternate_email_rounded,
                    color: AppTheme.darkGold,
                  ),
                  title: Text(
                    tr(isSpanish, 'drawer_contact', 'Contact'),
                    style: const TextStyle(
                      color: AppTheme.drawerText,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.darkGold,
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const contact.ContactPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// En-tête de l'accueil : photo de l'auteur, non retouchée, dans une arche
/// dorée sur un halo émeraude, suivie du titre.
class _HomeHeader extends StatelessWidget {
  final bool isSpanish;

  const _HomeHeader({required this.isSpanish});

  // Taille volontairement modérée : la photo d'origine est peu définie.
  static const _photoWidth = 180.0;
  static const _photoHeight = 220.0;
  static const _arch = BorderRadius.vertical(
    top: Radius.circular(_photoWidth / 2),
    bottom: Radius.circular(12),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + 28,
            bottom: 20,
          ),
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              radius: 0.5,
              colors: [AppTheme.emerald, AppTheme.background],
            ),
          ),
          child: Container(
            width: _photoWidth,
            height: _photoHeight,
            foregroundDecoration: BoxDecoration(
              borderRadius: _arch,
              border: Border.all(color: AppTheme.gold, width: 2.5),
            ),
            child: ClipRRect(
              borderRadius: _arch,
              child: Image.asset(
                'assets/images/cheikh_image_fondV2.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                semanticLabel: 'Cheikh Abo Madyana Shouhaïbou Mbacké',
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const FittedBox(
                child: Text(
                  'KHOURATOUL AYNI',
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontFamily: AppTheme.titleFont,
                    fontSize: 34,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr(isSpanish, 'home_tagline', 'Conseil à un ami'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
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
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FlagButton extends StatelessWidget {
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  const _FlagButton({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppTheme.gold : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}

/// Section "Chapitres" du drawer, avec une icône d'expansion dont le sens
/// (bas replié / haut déplié) est géré explicitement pour éviter le rendu
/// incohérent de l'icône par défaut d'ExpansionTile en Material 3.
class _ChaptersSection extends StatefulWidget {
  final bool isSpanish;
  final List<Map<String, String>> chapters;
  final void Function(int index, Map<String, String> chapter) onChapterTap;

  const _ChaptersSection({
    required this.isSpanish,
    required this.chapters,
    required this.onChapterTap,
  });

  @override
  State<_ChaptersSection> createState() => _ChaptersSectionState();
}

class _ChaptersSectionState extends State<_ChaptersSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(
            Icons.auto_stories_rounded,
            color: AppTheme.darkGold,
          ),
          title: Text(
            tr(widget.isSpanish, 'drawer_chapters', 'Chapitres'),
            style: const TextStyle(
              color: AppTheme.drawerText,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          trailing: AnimatedRotation(
            turns: _expanded ? 0.25 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.darkGold,
            ),
          ),
          onTap: () => setState(() => _expanded = !_expanded),
        ),
        if (_expanded)
          ...widget.chapters.asMap().entries.map((entry) {
            final i = entry.key;
            final chapter = entry.value;

            return ListTile(
              dense: true,
              leading: const Icon(
                Icons.bookmark_border_rounded,
                color: AppTheme.darkGold,
                size: 20,
              ),
              title: Text(
                chapter['title']!,
                style: const TextStyle(
                  color: AppTheme.drawerText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () => widget.onChapterTap(i, chapter),
            );
          }),
      ],
    );
  }
}
