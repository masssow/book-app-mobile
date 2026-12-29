// Registre des chapitres migrés vers l'affichage en cartes (voir
// lib/widgets/invocation_card.dart). Un chapitre absent de ce registre
// continue d'utiliser l'ancien mécanisme de tap sur balises <b>/<span>
// (lib/reader/reader_page.dart) — migration progressive, chapitre par
// chapitre. Une entrée FR nécessite une entrée ES correspondante dans
// registry_es.dart pour que le chapitre reste cohérent dans les deux
// langues (sinon la version espagnole retombe sur l'ancien mécanisme brut
// pour ce chapitre).
import '../invocations.dart' show InvocationEntry;
import '11.nodd.dart' show chapter11Invocations;
import '12.priereRituelle.dart' show chapter12Invocations;
import '14.priereVendredi.dart' show chapter14Invocations;

final Map<String, List<InvocationEntry>> chapterInvocationsRegistry = {
  '11.nodd': chapter11Invocations,
  '12.priereRituelle': chapter12Invocations,
  '14.priereVendredi': chapter14Invocations,
};
