import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';

/// Les gestes sur une évaluation déjà créée. Écrits sur la tablette, envoyés
/// par l'outbox : ils marchent hors ligne.
abstract interface class EvaluationGestureRepository {
  Future<Either<Failure, Unit>> saveFiche(
    String evaluationId,
    EvaluationFiche fiche,
  );

  /// [annoncee] faux : retour en brouillon.
  Future<Either<Failure, Unit>> setAnnoncee(
    String evaluationId, {
    required bool annoncee,
  });

  /// L'enseignant a lu le refus : il ne s'affiche plus.
  Future<Either<Failure, Unit>> dismissRefusal(
    String evaluationId,
    EvaluationGesture gesture,
  );
}
