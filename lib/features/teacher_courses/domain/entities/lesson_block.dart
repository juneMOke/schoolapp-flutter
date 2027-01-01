import 'package:equatable/equatable.dart';

enum LessonBlockType {
  title('titre'),
  paragraph('paragraphe'),
  list('liste'),
  keyPoint('encadre'),
  example('exemple'),
  situation('situation'),
  exercise('exercice');

  const LessonBlockType(this.wireValue);

  final String wireValue;

  /// Valeur inconnue ⇒ un paragraphe : un bloc venu d'un serveur plus récent
  /// reste lisible.
  static LessonBlockType fromWire(String? value) => values.firstWhere(
    (t) => t.wireValue == value?.toLowerCase(),
    orElse: () => paragraph,
  );
}

/// Un bloc du contenu d'une leçon. Une liste porte [items], un exercice sa
/// réponse ([answer]), pour l'enseignant seul.
class LessonBlock extends Equatable {
  final String id;
  final LessonBlockType type;
  final String text;
  final List<String> items;
  final String? answer;

  const LessonBlock({
    required this.id,
    required this.type,
    this.text = '',
    this.items = const [],
    this.answer,
  });

  /// Un bloc vide n'est jamais enregistré.
  bool get isEmpty =>
      text.trim().isEmpty &&
      (answer ?? '').trim().isEmpty &&
      items.every((i) => i.trim().isEmpty);

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type.wireValue,
    'texte': text,
    'items': items,
    'reponse': answer,
  };

  static LessonBlock? tryParse(Object? raw) {
    if (raw is! Map || raw['id'] is! String) return null;
    final (text, items, answer) = (raw['texte'], raw['items'], raw['reponse']);
    return LessonBlock(
      id: raw['id'] as String,
      type: LessonBlockType.fromWire(raw['type'] as String?),
      text: text is String ? text : '',
      items: items is List ? [...items.whereType<String>()] : const [],
      answer: answer is String && answer.trim().isNotEmpty ? answer : null,
    );
  }

  @override
  List<Object?> get props => [id, type, text, items, answer];
}
