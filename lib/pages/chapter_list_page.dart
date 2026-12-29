import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/locale_controller.dart';
import '../data/chapters.dart';
import '../data/chapters_es.dart';
import '../l10n/ui_strings_es.dart';
import '../reader/reader_page.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class ChapterListPage extends StatefulWidget {
  const ChapterListPage({super.key});

  @override
  State<ChapterListPage> createState() => _ChapterListPageState();
}

class _ChapterListPageState extends State<ChapterListPage> {
  Set<int> readChapters = {};

  @override
  void initState() {
    super.initState();
    _loadReadChapters();
  }

  Future<void> _loadReadChapters() async {
    final read = await StorageService.getReadChapters();
    if (mounted) setState(() => readChapters = read);
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final chapters = isSpanish ? chapterListEs : chapterList;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(isSpanish, 'chapters_page_title', 'Chapitres')),
      ),
      body: ListView.separated(
        itemCount: chapters.length,
        separatorBuilder:
            (_, __) => const Divider(height: 1, color: Colors.white12),
        itemBuilder: (context, index) {
          final isRead = readChapters.contains(index);

          return ListTile(
            leading: Icon(
              isRead
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: isRead ? AppTheme.gold : Colors.white38,
              size: 20,
            ),
            title: Text(
              chapters[index]['title']!,
              style: const TextStyle(color: Colors.white),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Color.fromRGBO(185, 151, 91, 1),
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => ReaderPage(
                        file: chapters[index]['file']!,
                        title: chapters[index]['title']!,
                        chapters: chapters,
                        index: index,
                      ),
                ),
              );
              _loadReadChapters();
            },
          );
        },
      ),
    );
  }
}
