// Chaînes d'interface en espagnol (hors contenu religieux, géré séparément
// dans lib/data/*_es.dart et assets/chapters_es/).
//
// NOTE : les fonctionnalités "Nafilas Ramadan" et les cartes d'invocations du
// chapitre 31 ne sont pas encore câblées en espagnol car leur contenu
// religieux (lib/data/nafilas.dart, lib/data/invocations.dart) n'a pas
// encore été traduit — seuls les 32 chapitres HTML (assets/chapters_es/)
// et les titres/l'interface le sont pour l'instant. Les clés nafilas_*
// ci-dessous sont prêtes mais pas encore utilisées.
final Map<String, String> uiStringsEs = {
  // Accueil / drawer
  'menu': 'Menú',
  'home_title': 'Mi Libro',
  'home_subtitle': 'KHOURATOUL AYNI',
  'home_tagline': 'Consejo a un amigo',
  'drawer_chapters': 'Capítulos',
  'drawer_learning': 'Mi Práctica',
  'drawer_nafilas': 'Nafilas de Ramadán',
  'drawer_about': 'Acerca de',
  'drawer_contact': 'Contacto',
  'home_continue_reading': 'Continuar la lectura',
  'home_chapters_hint': 'Explorar todo el libro',
  'home_chapters_read': 'capítulos leídos',
  'home_learning_hint': 'Tus invocaciones por aprender',
  'home_learned': 'aprendidas',
  'home_nafilas_hint':
      'Una oración para cada noche, con un recordatorio por la tarde',
  'home_nafilas_hint_web': 'Una oración para cada noche',
  'home_start_reading': 'Comenzar la lectura',
  'update_ready': 'La nueva versión está lista.',
  'update_install': 'Instalar',
  'home_treatise_line':
      'Tratado Sufí y de Jurisprudencia\nPor Cheikh Abo Madyana Shouhaïbou Mbacke\n(1918 - 1991)',
  'home_translation_credit':
      'TRADUCIDO POR NOUROUL HOUDA ÉDITIONS\nDE LA VERSIÓN FRANCESA DE SAFÎNATOUL-AMAN',

  // Réglages
  'settings_title': 'Ajustes',
  'settings_theme': 'Tema',
  'settings_theme_light': 'Claro',
  'settings_theme_dark': 'Oscuro',
  'settings_theme_auto': 'Auto',
  'settings_text_size': 'Tamaño del texto',
  'settings_text_preview': 'Este es el tamaño del texto durante la lectura.',
  'settings_language': 'Idioma',
  'settings_rate': 'Calificar la aplicación',
  'settings_rate_hint':
      'Su opinión ayuda a otros lectores a descubrir el libro.',
  'settings_rate_error': 'No se puede abrir Play Store.',

  // Liste des chapitres
  'chapters_page_title': 'Capítulos',

  // À propos
  'about_page_title': 'Acerca de',
  'about_heading': 'Presentación de la aplicación',
  'about_body':
      'Esta aplicación es una edición digital de la valiosa obra "Khouratoul Ayni", '
      'traducida del Wolofal por el Dahira Safinatoul Aman, una organización de docentes comprometidos de Kaolack, en Senegal, que trabaja por la difusión de las ciencias islámicas.\n\n Desarrollada por Massgrafik, esta aplicación se inscribe en un proyecto colaborativo de difusión de las obras de teología musulmana — en particular las del erudito Cheikh Ahmadou Bamba Mbacké — y de promoción de los valores espirituales y jurídicos islámicos. Su objetivo es facilitar el acceso a esta obra a través de una interfaz clara e inmersiva.\n\n Este proyecto vio la luz en colaboración con el grupo de traducción Nouroul Houda Ediciones, que trabaja por la transmisión de las ciencias islámicas dentro de la comunidad musulmana, en idiomas como el francés y el español.',

  // Contact
  'contact_page_title': 'Contáctenos',
  'contact_intro':
      'Estamos a su escucha para cualquier comentario, sugerencia o colaboración.',
  'contact_email': 'Correo',
  'contact_whatsapp': 'WhatsApp',
  'contact_privacy_policy': 'Política de privacidad',

  // Ma Pratique (Mon Apprentissage)
  'learning_page_title': 'Mi Práctica',
  'learning_empty':
      'Aún no se ha añadido ninguna invocación.\n'
      'Toque un pasaje en dorado en un capítulo para añadirlo aquí.',
  'learning_recitations_count': 'Recitaciones: {count}',

  // Nafilas Ramadan
  'nafilas_page_title': 'Nafilas de Ramadán',
  'nafilas_settings_button': 'Ajustar',
  'nafilas_all_nights': 'Todas las noches',
  'nafilas_tonight_label': 'NAFILA DE ESTA NOCHE',
  'nafilas_see_detail': 'Ver el detalle →',
  'nafila_detail_share_title': 'Compartir este nafila',
  'nafilas_set_start_hint': 'Ajustar el primer día de Ramadán previsto',
  'nafilas_start_set_prefix': 'Primer día de Ramadán ajustado al',
  'nafilas_date_picker_help': 'Fecha de inicio del Ramadán',
  'nafilas_no_reminder_scheduled':
      'No se programó ningún recordatorio: verifique que las notificaciones estén autorizadas para la app en los ajustes del teléfono.',
  'nafilas_next_reminder_prefix': ' Próximo recordatorio:',
  'nafilas_reminders_scheduled_suffix': 'recordatorio(s) programado(s) para el Ramadán 🌙.',
  'nafilas_schedule_error_prefix': 'Error al programar los recordatorios:',

  // Lecteur de chapitre
  'reader_shrink_text': 'Reducir el texto',
  'reader_grow_text': 'Agrandar el texto',
  'reader_chapter_label': 'Capítulo',
  'reader_previous': 'Anterior',
  'reader_next': 'Siguiente',
  'reader_added_to_learning': 'Añadido a Mi Práctica 📖',
  'reader_add_to_learning_title': '¿Añadir a Mi Práctica?',
  'reader_add_to_learning_button': 'Añadir a Mi Práctica',
  'invocation_already_tracked': 'Ya está en Mi Práctica',
  'invocation_add_tracked': 'Añadir a Mi Práctica',

  // Notation
  'review_prompt_message':
      '¡Gracias por usar Khouratoul Ayni! Una reseña nos ayudaría mucho. ¡Diereudieuf Mouride!',
  'review_prompt_button': 'Calificar Khouratoul Ayni',
  'review_prompt_later': 'Más tarde',
};

/// Renvoie la traduction espagnole de [key] si [isSpanish], sinon
/// [frFallback] (texte français déjà en dur dans les widgets).
String tr(bool isSpanish, String key, String frFallback) {
  if (!isSpanish) return frFallback;
  return uiStringsEs[key] ?? frFallback;
}
