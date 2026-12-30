// File: lib/widgets/app_drawer.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../data/chapters.dart';
import '../data/chapters_es.dart';
import '../l10n/ui_strings_es.dart';
import '../pages/about_page.dart';
import '../pages/contact_page.dart';
import '../pages/learning_page.dart';
import '../pages/nafilas_list_page.dart';
import '../pages/settings_page.dart';
import '../reader/reader_page.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'icon_medallion.dart';
import 'soft_motion.dart';

/// Menu latéral de l'accueil.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, Widget page) {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final chapters = isSpanish ? chapterListEs : chapterList;

    return Drawer(
      backgroundColor: context.colors.background,
      child: Column(
        children: [
          const _DrawerHeader(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                0,
                12,
                0,
                12 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                _ChaptersSection(
                  title: tr(isSpanish, 'drawer_chapters', 'Chapitres'),
                  chapters: chapters,
                  onChapterTap:
                      (i) => _open(
                        context,
                        ReaderPage(
                          file: chapters[i]['file']!,
                          title: chapters[i]['title']!,
                          chapters: chapters,
                          index: i,
                        ),
                      ),
                ),
                _DrawerItem(
                  icon: Icons.workspace_premium_rounded,
                  title: tr(isSpanish, 'drawer_learning', 'Ma Pratique'),
                  onTap: () => _open(context, const LearningPage()),
                ),
                _DrawerItem(
                  icon: Icons.nightlight_round,
                  title: tr(isSpanish, 'drawer_nafilas', 'Nafilas Ramadan'),
                  onTap: () => _open(context, const NafilasListPage()),
                ),
                const Divider(height: 32, indent: 20, endIndent: 20),
                _DrawerItem(
                  icon: Icons.settings_rounded,
                  title: tr(isSpanish, 'settings_title', 'Réglages'),
                  onTap: () => _open(context, const SettingsPage()),
                ),
                _DrawerItem(
                  icon: Icons.info_rounded,
                  title: tr(isSpanish, 'drawer_about', 'À propos'),
                  onTap: () => _open(context, const AboutPage()),
                ),
                _DrawerItem(
                  icon: Icons.alternate_email_rounded,
                  title: tr(isSpanish, 'drawer_contact', 'Contact'),
                  onTap: () => _open(context, const ContactPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    // L'en-tête est vert dans les deux thèmes : barre d'état toujours claire.
    return AnnotatedRegion(
      value: AppTheme.overlayStyle(Brightness.dark),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top + 24,
          20,
          20,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.emerald, AppTheme.forest],
          ),
          border: Border(bottom: BorderSide(color: AppTheme.gold, width: 1.2)),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/branding/medallion.png',
              width: 68,
              height: 68,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'Khouratoul Ayni',
                style: TextStyle(
                  color: AppTheme.gold,
                  fontFamily: AppTheme.titleFont,
                  fontSize: 24,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: IconMedallion(icon: icon, size: 38),
      title: Text(
        title,
        style: TextStyle(
          color: context.colors.text,
          fontWeight: FontWeight.w600,
          fontSize: 17,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// Entrée "Chapitres", dépliable : la flèche pointe à droite repliée et vers
/// le bas dépliée.
class _ChaptersSection extends StatefulWidget {
  final String title;
  final List<Map<String, String>> chapters;
  final ValueChanged<int> onChapterTap;

  const _ChaptersSection({
    required this.title,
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
      children: [
        _DrawerItem(
          icon: Icons.auto_stories_rounded,
          title: widget.title,
          trailing: AnimatedRotation(
            turns: _expanded ? 0.25 : 0,
            duration: AppMotion.medium,
            child: Icon(
              Icons.chevron_right_rounded,
              color: context.colors.gold,
            ),
          ),
          onTap: () => setState(() => _expanded = !_expanded),
        ),
        SoftExpand(
          expanded: _expanded,
          child: Column(
            children: [
              for (final (i, chapter) in widget.chapters.indexed)
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: SizedBox(
                    width: 38,
                    child: Text(
                      '${i + 1}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.colors.gold,
                        fontFamily: AppTheme.titleFont,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  title: Text(
                    chapter['title']!,
                    style: TextStyle(color: context.colors.text, fontSize: 15),
                  ),
                  onTap: () => widget.onChapterTap(i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
