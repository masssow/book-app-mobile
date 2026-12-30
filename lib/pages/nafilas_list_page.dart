// File: lib/pages/nafilas_list_page.dart
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../data/nafilas.dart';
import '../data/nafilas_es.dart';
import '../l10n/ui_strings_es.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'nafila_detail_page.dart';

class NafilasListPage extends StatefulWidget {
  const NafilasListPage({super.key});

  @override
  State<NafilasListPage> createState() => _NafilasListPageState();
}

class _NafilasListPageState extends State<NafilasListPage> {
  DateTime? _ramadanStart;

  @override
  void initState() {
    super.initState();
    _loadRamadanStart();
  }

  Future<void> _loadRamadanStart() async {
    final date = await StorageService.getRamadanStartDate();
    if (mounted) setState(() => _ramadanStart = date);
  }

  /// Index (0-based) du nafila du jour, affiché en avant entre 20h et
  /// minuit — la fenêtre pendant laquelle la notification du soir a lieu et
  /// où l'utilisateur s'apprête à prier ce nafila. En dehors de cette
  /// fenêtre (avant 20h ou après minuit sans nouvelle date), rien n'est mis
  /// en avant.
  int? _currentNightIndex(List<Map<String, String>> nights) {
    final start = _ramadanStart;
    if (start == null) return null;

    final now = DateTime.now();
    if (now.hour < 20) return null;

    final startDay = DateTime(start.year, start.month, start.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(startDay).inDays;

    if (diff < 0 || diff >= nights.length) return null;
    return diff;
  }

  Future<void> _pickRamadanStart(bool isSpanish) async {
    final firstDate = DateTime.now().subtract(const Duration(days: 1));
    // La date enregistrée peut être devenue antérieure à firstDate avec le
    // temps qui passe (ex. réglée l'an dernier) : showDatePicker lève une
    // assertion (crash silencieux, avant tout affichage) si initialDate est
    // avant firstDate, donc on retombe sur "aujourd'hui" dans ce cas.
    final storedStart = _ramadanStart;
    final initialDate =
        storedStart != null && !storedStart.isBefore(firstDate)
            ? storedStart
            : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: tr(isSpanish, 'nafilas_date_picker_help', 'Date de début du Ramadan'),
    );

    if (picked == null) return;

    try {
      await StorageService.saveRamadanStartDate(picked);
      // Pas de rappels programmés sur le web : la date sert seulement à
      // mettre en avant la nafila du soir.
      if (kIsWeb) {
        if (mounted) setState(() => _ramadanStart = picked);
        return;
      }
      await NotificationService.requestPermission();
      final result =
          await NotificationService.scheduleRamadanNotifications(picked);

      if (!mounted) return;
      setState(() => _ramadanStart = picked);

      if (result.count == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                isSpanish,
                'nafilas_no_reminder_scheduled',
                'Aucun rappel programmé : vérifiez que les notifications sont autorisées pour l\'app dans les réglages du téléphone.',
              ),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
        return;
      }

      final next = result.nextFireDate;
      final nextLabel =
          next != null
              ? '${tr(isSpanish, 'nafilas_next_reminder_prefix', ' Prochain rappel :')} ${next.day}/${next.month} à ${next.hour}h${next.minute.toString().padLeft(2, '0')}.'
              : '';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSpanish
                ? '${result.count} ${tr(isSpanish, 'nafilas_reminders_scheduled_suffix', '')}$nextLabel'
                : '${result.count} rappel(s) programmé(s) pour Ramadan 🌙.$nextLabel',
          ),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      log('NafilasListPage._pickRamadanStart failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${tr(isSpanish, 'nafilas_schedule_error_prefix', 'Erreur lors de la programmation des rappels :')} $e',
          ),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;
    final nights = isSpanish ? nafilaListEs : nafilaList;
    final currentIndex = _currentNightIndex(nights);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(isSpanish, 'nafilas_page_title', 'Nafilas Ramadan')),
        actions: const [
          if (kDebugMode)
            IconButton(
              icon: Icon(Icons.notifications_active_outlined),
              tooltip: 'Test : rappel dans 1 minute',
              onPressed: NotificationService.scheduleTest,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _ramadanStart == null
                        ? tr(
                            isSpanish,
                            'nafilas_set_start_hint',
                            'Régler le premier jour de Ramadan prévu',
                          )
                        : '${tr(isSpanish, 'nafilas_start_set_prefix', 'Premier jour de Ramadan réglé au')} ${_ramadanStart!.day}/${_ramadanStart!.month}/${_ramadanStart!.year}',
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _pickRamadanStart(isSpanish),
                  icon: Icon(Icons.calendar_month, color: context.colors.gold),
                  label: Text(
                    tr(isSpanish, 'nafilas_settings_button', 'Régler'),
                    style: TextStyle(color: context.colors.gold),
                  ),
                ),
              ],
            ),
          ),
          if (currentIndex != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _TonightCard(
                index: currentIndex,
                isSpanish: isSpanish,
                nights: nights,
              ),
            ),
            const SizedBox(height: 20),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                tr(isSpanish, 'nafilas_all_nights', 'Toutes les nuits'),
                style: TextStyle(
                  color: context.colors.title,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: nights.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final nafila = nights[i];
                return ListTile(
                  leading: Icon(
                    i == currentIndex
                        ? Icons.nightlight_round
                        : Icons.nightlight_outlined,
                    color:
                        i == currentIndex
                            ? context.colors.gold
                            : context.colors.title,
                  ),
                  title: Text(
                    nafila['night']!,
                    style: TextStyle(
                      color: context.colors.gold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    nafila['text']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NafilaDetailPage(index: i),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TonightCard extends StatelessWidget {
  final int index;
  final bool isSpanish;
  final List<Map<String, String>> nights;

  const _TonightCard({
    required this.index,
    required this.isSpanish,
    required this.nights,
  });

  @override
  Widget build(BuildContext context) {
    final nafila = nights[index];

    return Material(
      color: context.colors.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NafilaDetailPage(index: index),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.colors.gold, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(isSpanish, 'nafilas_tonight_label', 'NAFILA DE CE SOIR'),
                style: TextStyle(
                  color: context.colors.title,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                nafila['night']!,
                style: TextStyle(
                  color: context.colors.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                nafila['text']!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: context.colors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  tr(isSpanish, 'nafilas_see_detail', 'Voir le détail →'),
                  style: TextStyle(
                    color: context.colors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
