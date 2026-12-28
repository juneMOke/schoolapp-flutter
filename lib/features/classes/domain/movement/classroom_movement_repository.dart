import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

/// Qui fait le geste, tel que l'historique le nommera.
typedef MovementAuthor = ({String? name, String? role});

/// Ce qu'une annulation a rendu.
class MovementUndone {
  /// Élèves remis où ils étaient.
  final int restored;

  /// Élèves laissés en place : ils ont bougé depuis.
  final int kept;

  const MovementUndone({required this.restored, required this.kept});
}

/// Pourquoi un geste n'a pas pu être enregistré.
enum MovementRefusal {
  /// Plus de [ClassroomMovementRepository.maxLines] élèves.
  tooMany,

  /// Déjà annulé, ou annulation d'une annulation.
  notReversible,

  /// Plus de 24 h : un élève placé ne redevient plus « sans classe ».
  tooLate,

  /// Tous ses élèves ont bougé depuis.
  movedSince,

  /// Aucun élève à déplacer : tous ont déjà leur classe.
  nothingToMove,
}

class MovementRefusedFailure extends Failure {
  final MovementRefusal refusal;

  const MovementRefusedFailure(this.refusal) : super('Mouvement refusé');

  @override
  List<Object?> get props => [refusal];
}

/// Les gestes de répartition : écrits sur la tablette, envoyés par la file.
abstract interface class ClassroomMovementRepository {
  /// Borne d'un lot, partagée avec le serveur.
  static const maxLines = 500;

  /// Un placement ne s'annule que pendant ce délai.
  static const undoWindow = Duration(hours: 24);

  /// Les niveaux dont la répartition vient de changer ; vide = tous.
  Stream<Set<String>> get changes;

  /// Enregistre un geste ; rend son identifiant, à annuler par [undo].
  Future<Either<Failure, String>> record({
    required String academicYearId,
    required String schoolLevelId,
    required MovementKind kind,
    required List<MovementLine> lines,
    required MovementAuthor author,
  });

  Future<Either<Failure, MovementUndone>> undo(
    String movementId, {
    required MovementAuthor author,
  });

  /// Du plus récent au plus ancien.
  Future<Either<Failure, List<ClassroomMovement>>> history({
    required String academicYearId,
    required String schoolLevelId,
  });
}
