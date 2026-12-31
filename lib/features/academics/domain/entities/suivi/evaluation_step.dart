import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';

/// Les quatre temps d'une évaluation ; leur nom est celui de l'adresse.
enum EvaluationStep {
  sujet,
  copie,
  notes,
  publication;

  /// L'étape où l'enseignant a quelque chose à faire en ouvrant l'évaluation.
  static EvaluationStep of(TrackedEvaluation eval, DateTime today) =>
      switch (eval.stageOn(today)) {
        EvaluationStage.refused || EvaluationStage.upcoming => sujet,
        EvaluationStage.draft => eval.daysFrom(today) >= 0 ? sujet : notes,
        EvaluationStage.toPublish => publication,
        EvaluationStage.today ||
        EvaluationStage.toGrade ||
        EvaluationStage.published => notes,
      };
}
