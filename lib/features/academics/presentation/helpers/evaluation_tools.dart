import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/update_evaluation_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/evaluation_preview_popin.dart';

/// Ce que Mes évaluations demande au reste de l'application.
class EvaluationTools {
  final SujetReader readSujet;
  final CreateEvaluationsUseCase create;
  final UpdateEvaluationUseCase update;

  /// Les prochains jours d'un cours, à partir du jour de l'école.
  final Future<List<DateTime>> Function(CourseTracking course, DateTime today)
  days;
  final String Function() newId;

  /// Prévient à la fin de chaque envoi, et rend de quoi se désabonner : une
  /// note partie rend la publication possible.
  final void Function() Function(void Function() onSent) watchSends;

  const EvaluationTools({
    required this.readSujet,
    required this.create,
    required this.update,
    required this.days,
    required this.newId,
    required this.watchSends,
  });
}
