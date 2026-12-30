// File: lib/pages/onboarding_page.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'home_page.dart';

class _OnboardingSlide {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });
}

const _slides = [
  _OnboardingSlide(
    icon: Icons.auto_stories_rounded,
    title: 'Bienvenue sur Khouratoul Ayni',
    description:
        'L\'édition numérique du précieux ouvrage de Serigne Souhaïbou Mbacké, traduit du Wolofal.',
  ),
  _OnboardingSlide(
    icon: Icons.menu_book_rounded,
    title: 'Chapitres',
    description:
        'Lisez l\'ouvrage chapitre par chapitre, à votre rythme. Votre progression est sauvegardée automatiquement.',
  ),
  _OnboardingSlide(
    icon: Icons.workspace_premium_rounded,
    title: 'Ma Pratique',
    description:
        'Touchez un passage en doré dans un chapitre pour l\'ajouter à votre liste personnelle et suivre votre apprentissage.',
  ),
  _OnboardingSlide(
    icon: Icons.nightlight_round,
    title: 'Nafilas Ramadan',
    description:
        // Pas de rappels dans la version web.
        kIsWeb
            ? 'Retrouvez les nafilas nocturnes du mois de Ramadan, indiquez le début de Ramadan pour voir celle du soir, et partagez-les sous forme de cartes.'
            : 'Retrouvez les nafilas nocturnes du mois de Ramadan, programmez le début de Ramadan et recevez un rappel chaque soir, ainsi que des cartes à partager.',
  ),
];

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await StorageService.saveHasSeenOnboarding();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  'Passer',
                  style: TextStyle(color: context.colors.textSecondary),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final slide = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(slide.icon, size: 96, color: context.colors.gold),
                        const SizedBox(height: 32),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.colors.gold,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.colors.textSecondary,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final selected = i == _page;
                return AnimatedContainer(
                  duration: AppMotion.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: selected ? 10 : 7,
                  height: selected ? 10 : 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? context.colors.gold
                        : context.colors.title.withValues(alpha: 0.4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: isLast
                    ? _finish
                    : () => _controller.nextPage(
                          duration: AppMotion.slow,
                          curve: AppMotion.curve,
                        ),
                child: Text(
                  isLast ? 'Commencer' : 'Suivant',
                  style: const TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
