import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/create_evaluation_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';

/// Ce que l'assistant doit savoir : le cours demandé d'abord, puis la même
/// branche dans les autres classes du niveau.
class EvaluationPreparation {
  final DateTime today;
  final List<CourseTracking> courses;

  /// Les prochains jours de chaque cours ; vide sans emploi du temps.
  final Map<String, List<DateTime>> days;

  const EvaluationPreparation({
    required this.today,
    required this.courses,
    this.days = const {},
  });
}

/// Une évaluation à créer. Son id vient de l'appareil : la renvoyer ne la crée
/// pas deux fois.
typedef NewEvaluation = ({
  String id,
  String courseId,
  CreateEvaluationRequest request,
  List<SujetQuestion> questions,
});

/// La fiche et le sujet, entiers.
typedef EvaluationChange = ({
  EvaluationFiche fiche,
  EvaluationCadre cadre,
  double maxPoints,
  List<SujetQuestion> questions,
});

/// Pourquoi le serveur refuse un geste de la direction.
abstract final class DirectionRefusal {
  static const changed = 'EVALUATION_CHANGED';
  static const past = 'EVALUATION_PAST';

  static String? codeOf(Failure failure) =>
      failure is ApiErrorDetails ? failure.detailCode : null;

  /// Le cours qui bloque, quand plusieurs classes partent ensemble.
  static String? courseOf(Failure failure) {
    final id = failure is ApiErrorDetails ? failure.details : null;
    return id?['coursId'] is String ? id!['coursId'] as String : null;
  }

  /// Le serveur a répondu non : rien n'a été écrit. Sinon, on ne sait pas.
  static bool isSure(Failure failure) =>
      codeOf(failure) != null ||
      failure is ValidationFailure ||
      failure is NotFoundFailure ||
      failure is UnauthorizedFailure ||
      failure is InvalidCredentialsFailure;
}
