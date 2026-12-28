import 'package:uuid/uuid.dart';

/// Les identifiants que la tablette et le serveur calculent chacun de leur
/// côté, sur la même règle (contrat Classes v2).
abstract final class ClassroomMovementIds {
  static const _uuid = Uuid();

  /// Le transfert qu'une ligne de mouvement produit : posé localement dès le
  /// geste, il est celui que le serveur rendra.
  static String transferOf(String movementId, String studentId) =>
      _uuid.v5(movementId, 'transfer:${studentId.toLowerCase()}');

  /// La ligne membre provisoire d'un premier placement. Jamais envoyée.
  static String provisionalMember(String movementId, String studentId) =>
      'local:$movementId:$studentId';

  static String outboxEntry(String movementId) =>
      'CLASSROOM_MOVEMENT:$movementId';
}
