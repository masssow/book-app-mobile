import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/locale_controller.dart';
import '../l10n/ui_strings_es.dart';
import '../theme/app_theme.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  void _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSpanish = context.watch<LocaleController>().isSpanish;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(isSpanish, 'contact_page_title', 'Contactez-nous')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                isSpanish,
                'contact_intro',
                'Nous sommes à votre écoute pour toute remarque, suggestion ou partenariat.',
              ),
              style: TextStyle(
                fontSize: 16,
                color: context.colors.text,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ContactButton(
                  icon: Icon(
                    Icons.email_outlined,
                    color: context.colors.gold,
                    size: 32,
                  ),
                  label: tr(isSpanish, 'contact_email', 'Email'),
                  onTap: () => _launchUrl('mailto:masssowcode@gmail.com'),
                ),
                const SizedBox(width: 32),
                _ContactButton(
                  icon: const FaIcon(
                    FontAwesomeIcons.whatsapp,
                    color: Color(0xFF25D366),
                    size: 32,
                  ),
                  label: tr(isSpanish, 'contact_whatsapp', 'WhatsApp'),
                  onTap: () => _launchUrl('https://wa.me/33751068747'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Center(
              child: TextButton(
                onPressed: () => _launchUrl(
                  'https://masssow.github.io/Khouratoul-Ayni-presentation/confidentialite.html',
                ),
                child: Text(
                  tr(
                    isSpanish,
                    'contact_privacy_policy',
                    'Politique de confidentialité',
                  ),
                  style: TextStyle(
                    color: context.colors.gold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(color: context.colors.text, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
