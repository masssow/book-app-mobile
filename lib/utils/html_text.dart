/// Convertit un fragment HTML en texte affichable comme le ferait un
/// navigateur : les espaces et retours à la ligne du fichier source sont
/// réduits à un seul espace, seuls <br> et </li> créent une nouvelle ligne.
String htmlFragmentToText(String innerHtml) {
  return innerHtml
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'<br\s*/?>|</li>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r' *\n[ \n]*'), '\n')
      .trim();
}
