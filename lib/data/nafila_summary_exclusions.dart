/// Mots/segments cités à ne pas afficher dans le résumé "sourates" des
/// cartes de nafila (lib/widgets/nafila_card_widget.dart), repérés au cas
/// par cas car ce ne sont pas des noms de sourates à réciter (lieux, durées,
/// phrases de discours rapporté...) bien qu'entre guillemets dans le texte
/// source. Le texte intégral affiché ailleurs n'est jamais modifié.
final Map<String, Set<String>> nafilaSummaryExclusions = {
  'Nuit du 5 au 6': {'Makhama'},
  'Nuit du 7 au 8': {'Siraat'},
  'Nuit du 11 au 12': {'Tawrète', 'Zabor'},
  'Nuit du 19 au 20': {'Salla lahou tahala halehi wasalama'},
  'Nuit du 20 au 21': {'Tawrète', 'Injiil', 'Zabaur', 'Coran'},
  'Nuit du 22 au 23': {'Siraat'},
  'Nuit du 29 au 30': {
    'Siraat',
    'Asr',
    'Répands sur cette perosnne ta miséricorde car elle ne m’a jamais oubliée dans la vie terrestre',
    'Celui-ci à damner car il m’a toujours régligé',
    'Bismilahi rahmani rahimi',
  },
};
