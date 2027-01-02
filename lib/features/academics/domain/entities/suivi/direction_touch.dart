import 'package:equatable/equatable.dart';

/// Ce que la direction peut faire sur l'évaluation d'un enseignant.
enum DirectionGesture {
  created('CREATION'),
  modified('MODIFICATION'),
  announced('ANNONCE'),
  drafted('BROUILLON');

  const DirectionGesture(this.apiValue);

  final String apiValue;

  static DirectionGesture? fromApi(Object? value) =>
      values.where((g) => g.apiValue == value).firstOrNull;
}

/// Le dernier geste de la direction sur une évaluation.
class DirectionTouch extends Equatable {
  final DirectionGesture gesture;

  /// Nul si la personne n'est plus connue de l'école.
  final String? by;
  final DateTime at;

  const DirectionTouch({required this.gesture, required this.at, this.by});

  /// Un geste que cette version ne connaît pas se tait.
  static DirectionTouch? of({Object? gesture, Object? by, Object? at}) {
    final known = DirectionGesture.fromApi(gesture);
    final when = at is String ? DateTime.tryParse(at) : null;
    if (known == null || when == null) return null;
    return DirectionTouch(
      gesture: known,
      at: when,
      by: by is String && by.trim().isNotEmpty ? by.trim() : null,
    );
  }

  static DirectionTouch? fromJson(Object? raw) => raw is Map
      ? of(gesture: raw['geste'], by: raw['par'], at: raw['le'])
      : null;

  @override
  List<Object?> get props => [gesture, by, at];
}
