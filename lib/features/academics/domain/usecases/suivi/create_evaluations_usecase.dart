import 'package:dartz/dartz.dart' show Either;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/create_evaluation_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';

/// La création pour un cours ; [request] reçoit l'évaluation dont le sujet est
/// repris (nulle pour la première).
typedef PlannedEvaluation = ({
  String coursId,
  CreateEvaluationRequest Function(String? sourceEvaluationId) request,
});

/// Donne la même épreuve à une ou plusieurs classes : une évaluation par
/// cours, chacune avec sa propre copie du sujet. La première est la source des
/// suivantes.
///
/// Un échec s'arrête là où il survient ; rappeler avec les mêmes [created] et
/// [written] reprend sans rien créer deux fois.
class CreateEvaluationsUseCase {
  final Future<Either<Failure, Evaluation>> Function(
    String coursId,
    CreateEvaluationRequest request,
  )
  _create;
  final Future<Either<Failure, EvaluationSujet>> Function(
    String evaluationId, {
    required EvaluationCadre cadre,
    required List<SujetQuestion> questions,
  })
  _saveSujet;
  final String Function() _newId;

  const CreateEvaluationsUseCase({
    required Future<Either<Failure, Evaluation>> Function(
      String coursId,
      CreateEvaluationRequest request,
    )
    create,
    required Future<Either<Failure, EvaluationSujet>> Function(
      String evaluationId, {
      required EvaluationCadre cadre,
      required List<SujetQuestion> questions,
    })
    saveSujet,
    required String Function() newId,
  }) : _create = create,
       _saveSujet = saveSujet,
       _newId = newId;

  /// [created] : cours → évaluation créée. [written] : les cours dont le sujet
  /// est écrit. Rend l'échec, ou `null` si tout est fait.
  Future<Failure?> call(
    List<PlannedEvaluation> plan, {
    required EvaluationCadre cadre,
    required List<SujetQuestion> questions,
    required Map<String, String> created,
    required Set<String> written,
  }) async {
    for (final (index, item) in plan.indexed) {
      if (!created.containsKey(item.coursId)) {
        final source = index == 0 ? null : created[plan.first.coursId];
        final failure = (await _create(item.coursId, item.request(source)))
            .fold<Failure?>((f) => f, (evaluation) {
              created[item.coursId] = evaluation.id;
              return null;
            });
        if (failure != null) return failure;
      }
      if (questions.isEmpty || written.contains(item.coursId)) continue;
      final failure = (await _saveSujet(
        created[item.coursId]!,
        cadre: cadre,
        // Une copie par classe : modifier l'une ne touche pas l'autre.
        questions: index == 0
            ? questions
            : [for (final q in questions) q.copyWith(id: _newId())],
      )).fold<Failure?>((f) => f, (_) => null);
      if (failure != null) return failure;
      written.add(item.coursId);
    }
    return null;
  }
}
