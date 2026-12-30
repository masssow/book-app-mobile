// File: lib/pages/about_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/locale_controller.dart';
import '../l10n/ui_strings_es.dart';
import '../theme/app_theme.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(isSpanish, 'about_page_title', 'À propos')),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                isSpanish,
                'about_heading',
                'Présentation de l\'application',
              ),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: context.colors.title,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              tr(
                isSpanish,
                'about_body',
                'Cette application est une édition numérique du précieux ouvrage "Khouratoul Ayni",'
                'traduit du Wolofal par le Dahira Safinatoul Aman, une organisation d\'enseignants engagés de Kaolack, au Sénégal, œuvrant pour la vulgarisation des sciences islamiques.\n\n Développée par Massgrafik, cette application s\'inscrit dans un projet collaboratif de diffusion des œuvres de théologie musulmane — en particulier celles de l’érudit Cheikh Ahmadou Bamba Mbacké — et de promotion des valeurs spirituelles et juridiques islamiques. Elle vise à faciliter l’accès à cet ouvrage à travers une interface claire et immersive.\n\n Ce projet a vu le jour en collaboration avec le groupe de traduction Nouroul Houda                Éditions, œuvrant pour la transmission des sciences islamiques au sein de la communauté musulmane, à travers des langues telles que le français et l\'espagnol.',
              ),
              style: TextStyle(
                fontSize: 16,
                color: context.colors.text,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
