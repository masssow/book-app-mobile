// File: lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/route_observer.dart';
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
  String? lastFile;
  String? lastTitle;
  int? lastIndex;

  @override
  void initState() {
    super.initState();
    _loadLastRead();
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
  void didPopNext() => _loadLastRead();

  Future<void> _loadLastRead() async {
    final lastRead = await StorageService.getLastRead();

    if (lastRead != null && mounted) {
      setState(() {
        lastFile = lastRead.file;
        lastTitle = lastRead.title;
        lastIndex = lastRead.index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>();
    final isSpanish = locale.isSpanish;
    final chapters = isSpanish ? chapterListEs : chapterList;

    return Scaffold(
      drawer: _buildDrawer(context, isSpanish, chapters),
      appBar: AppBar(
        title: Text(tr(isSpanish, 'home_title', 'Mon Livre')),
        // Sélecteur de langue espagnol masqué : contenu pas encore relu par
        // le traducteur. La logique LocaleController reste en place,
        // `locale` par défaut sur 'fr' pour tous les utilisateurs.
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.35,
            child: Image.asset('assets/images/bg_home.jpg', fit: BoxFit.cover),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromRGBO(13, 31, 28, 0.55),
                  Color.fromRGBO(13, 31, 28, 0.85),
                  AppTheme.background,
                ],
                stops: [0.0, 0.6, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  /// --- CONTENU HAUT (légèrement au-dessus du centre) ---
                  Expanded(
                    child: Align(
                      alignment: const Alignment(0, -0.2),
                      // -0.2 = légèrement au-dessus du centre
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'KHOURATOUL AYNI',
                            style: TextStyle(
                              color: AppTheme.gold,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(isSpanish, 'home_tagline', 'Conseil à un ami'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            tr(
                              isSpanish,
                              'home_treatise_line',
                              'Traité Soufi et de Jurisprudence\nPar Cheikh Abo Madyana Shouhaïbou Mbacke (1918 - 1991).',
                            ),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tr(
                              isSpanish,
                              'home_translation_credit',
                              'TRADUIT DU WOLOFAL PAR LA DAHIRA\nSAFÎNATOUL-AMAN DES ENSEIGNANTS DE KAOLACK',
                            ),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// --- BOUTON BAS ---
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.gold,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      if (lastFile != null &&
                          lastTitle != null &&
                          lastIndex != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => ReaderPage(
                                  file: lastFile!,
                                  title: lastTitle!,
                                  chapters: chapters,
                                  index: lastIndex!,
                                ),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ChapterListPage(),
                          ),
                        );
                      }
                    },
                    child: Text(
                      (lastFile != null &&
                              lastTitle != null &&
                              lastIndex != null)
                          ? tr(isSpanish, 'home_continue_reading', 'Continuer la lecture')
                          : tr(isSpanish, 'home_start_reading', 'Commencer la lecture'),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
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
                      MaterialPageRoute(
                        builder: (_) => const LearningPage(),
                      ),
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
