/// Extraction "best effort" du nombre de rakas et de la liste des sourates
/// depuis le texte libre d'un nafila (lib/data/nafilas.dart). Le texte source
/// est une phrase de mérites en prose, pas un format structuré : ce parseur
/// sert uniquement à alimenter un résumé visuel (en-tête des cartes
/// partageables) et ne doit jamais remplacer le texte intégral affiché par
/// ailleurs, pour ne pas risquer d'altérer le contenu religieux.
class NafilaSourate {
  final String name;
  final int? count;

  const NafilaSourate(this.name, this.count);
}

class NafilaSummary {
  final int? rakas;
  final List<NafilaSourate> sourates;

  const NafilaSummary({required this.rakas, required this.sourates});

  bool get isEmpty => rakas == null && sourates.isEmpty;
}

/// [exclude] : segments cités à ne pas lister comme sourates (le parseur
/// capture toute citation entre guillemets, y compris des mots/phrases qui
/// n'en sont pas — ex. «Makhama», «Siraat», ou des phrases de discours
/// rapporté — repérés au cas par cas pour chaque nafila, sans jamais
/// modifier le texte intégral affiché par ailleurs).
NafilaSummary parseNafilaSummary(String text, {Set<String> exclude = const {}}) {
  final rakasMatch = RegExp(
    r'(\d+)\s*\)?\s*rakas',
    caseSensitive: false,
  ).firstMatch(text);
  final rakas =
      rakasMatch != null ? int.tryParse(rakasMatch.group(1)!) : null;

  final sourateMatches = RegExp(
    r'[«"]([^»"]+)[»"](?:\s*\((\d+)\s*fois\))?',
  ).allMatches(text);

  final excludeLower = exclude.map((e) => e.toLowerCase()).toSet();

  final sourates =
      sourateMatches
          .map(
            (m) => NafilaSourate(
              m.group(1)!.trim(),
              m.group(2) != null ? int.tryParse(m.group(2)!) : null,
            ),
          )
          .where((s) => !excludeLower.contains(s.name.toLowerCase()))
          .toList();

  return NafilaSummary(rakas: rakas, sourates: sourates);
}
