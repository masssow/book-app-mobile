import '../services/storage_service.dart';

/// Titre d'une invocation de Ma Pratique : celui enregistré avec elle, ou à
/// défaut (entrée ancienne) le titre de son chapitre.
String? practiceTitle(LearningItem item, List<Map<String, String>> chapters) {
  if (item.title != null) return item.title;
  for (final chapter in chapters) {
    if (chapter['file'] == item.sourceFile) return chapter['title'];
  }
  return null;
}
