// Version espagnole de registry.dart.
import '../invocations.dart' show InvocationEntry;
import '11.nodd_es.dart' show chapter11InvocationsEs;
import '12.priereRituelle_es.dart' show chapter12InvocationsEs;
import '14.priereVendredi_es.dart' show chapter14InvocationsEs;

final Map<String, List<InvocationEntry>> chapterInvocationsRegistryEs = {
  '11.nodd': chapter11InvocationsEs,
  '12.priereRituelle': chapter12InvocationsEs,
  '14.priereVendredi': chapter14InvocationsEs,
};
