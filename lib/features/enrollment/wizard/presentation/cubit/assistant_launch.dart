import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';

/// Ce que l'assistant reçoit à l'ouverture.
class AssistantLaunch {
  /// Reprise d'un brouillon (I8) ; `null` = nouvelle inscription.
  final String? resumeEnrollmentId;

  /// L'étape demandée par l'adresse (`?etape=`, Q2), bornée à l'atteint.
  final AssistantStep? requestedStep;

  /// Les noms lancés dans la recherche de la liste (I9).
  final String prefillLastName;
  final String prefillSurname;
  final String prefillFirstName;

  const AssistantLaunch({
    this.resumeEnrollmentId,
    this.requestedStep,
    this.prefillLastName = '',
    this.prefillSurname = '',
    this.prefillFirstName = '',
  });
}

/// L'année et sa structure, lues dans `AcademicYearContextBloc`.
class AssistantYear {
  final String id;
  final String name;
  final List<SchoolLevelGroupBundle> groups;

  const AssistantYear({
    required this.id,
    required this.name,
    required this.groups,
  });
}
