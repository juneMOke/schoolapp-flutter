import 'package:dartz/dartz.dart' show Either, Unit;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_gesture.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/evaluation_gesture_repository.dart';

/// Ce que « Date et barème » change au sujet ; [maxPoints] nul : inchangé.
typedef SujetChange = ({
  EvaluationCadre cadre,
  List<SujetQuestion> questions,
  double? maxPoints,
});

/// Les gestes sur une évaluation déjà créée. Chacun rend l'échec, ou `null`.
class UpdateEvaluationUseCase {
  final EvaluationGestureRepository _gestures;
  final Future<Either<Failure, EvaluationSujet>> Function(
    String evaluationId, {
    required EvaluationCadre cadre,
    required List<SujetQuestion> questions,
    double? maxPoints,
  })
  _saveSujet;

  const UpdateEvaluationUseCase({
    required EvaluationGestureRepository gestures,
    required Future<Either<Failure, EvaluationSujet>> Function(
      String evaluationId, {
      required EvaluationCadre cadre,
      required List<SujetQuestion> questions,
      double? maxPoints,
    })
    saveSujet,
  }) : _gestures = gestures,
       _saveSujet = saveSujet;

  /// La fiche d'abord, puis le sujet s'il a changé. Rejouer après un échec est
  /// sans danger : chaque écriture remplace la précédente.
  Future<Failure?> save(
    String evaluationId, {
    required EvaluationFiche fiche,
    SujetChange? sujet,
  }) async {
    final failure = _failure(await _gestures.saveFiche(evaluationId, fiche));
    if (failure != null || sujet == null) return failure;
    return (await _saveSujet(
      evaluationId,
      cadre: sujet.cadre,
      questions: sujet.questions,
      maxPoints: sujet.maxPoints,
    )).fold((f) => f, (_) => null);
  }

  Future<Failure?> announce(String evaluationId) async =>
      _failure(await _gestures.setAnnoncee(evaluationId, annoncee: true));

  Future<Failure?> dismissRefusal(
    String evaluationId,
    EvaluationGesture gesture,
  ) async => _failure(await _gestures.dismissRefusal(evaluationId, gesture));

  static Failure? _failure(Either<Failure, Unit> result) =>
      result.fold((f) => f, (_) => null);
}
