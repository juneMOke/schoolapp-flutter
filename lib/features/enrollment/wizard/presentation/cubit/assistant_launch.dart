import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_screen.dart';

/// Ce que l'assistant reçoit à l'ouverture.
class AssistantLaunch {
  /// Reprise d'un brouillon (I8) ; `null` = nouvelle inscription.
  final String? resumeEnrollmentId;

  /// L'étape demandée par l'adresse (`?etape=`, Q2), bornée à l'atteint.
  final AssistantScreen? requestedStep;

  /// Les noms lancés dans la recherche de la liste (I9).
  final String prefillLastName;
  final String prefillSurname;
  final String prefillFirstName;

  /// v2.2 (I12) : « Inscrire un élève dans la même classe » — le cycle et
  /// le niveau déjà choisis.
  final String? sameLevelGroupId;
  final String? sameLevelId;

  /// Le bandeau « Même classe que … » : l'élève et la classe d'avant.
  final String? sameAsName;
  final String? sameAsLevel;

  /// Une saisie neuve demandée depuis l'assistant lui-même (écran de fin,
  /// fenêtre des doublons) : l'adresse change, la page repart de zéro.
  final String? session;

  const AssistantLaunch({
    this.resumeEnrollmentId,
    this.requestedStep,
    this.prefillLastName = '',
    this.prefillSurname = '',
    this.prefillFirstName = '',
    this.sameLevelGroupId,
    this.sameLevelId,
    this.sameAsName,
    this.sameAsLevel,
    this.session,
  });

  bool get isResume => resumeEnrollmentId != null;

  /// Paramètres de l'adresse (`?etape=`, `brouillon=`, `pre_*`), pour qu'un
  /// rechargement rouvre la même saisie (Q2).
  factory AssistantLaunch.fromQuery(Map<String, String> query) =>
      AssistantLaunch(
        resumeEnrollmentId: _blankToNull(query[draftParam]),
        requestedStep: AssistantScreen.fromNumber(
          int.tryParse(query[stepParam] ?? ''),
        ),
        prefillLastName: query['pre_nom'] ?? '',
        prefillSurname: query['pre_postnom'] ?? '',
        prefillFirstName: query['pre_prenom'] ?? '',
        sameLevelGroupId: _blankToNull(query[groupParam]),
        sameLevelId: _blankToNull(query[levelParam]),
        sameAsName: _blankToNull(query[sameAsParam]),
        sameAsLevel: _blankToNull(query[sameLevelNameParam]),
        session: _blankToNull(query[sessionParam]),
      );

  /// L'adresse de l'assistant pour ce lancement (entrées de la liste).
  String toLocation(String path) {
    final query = <String, String>{
      draftParam: ?resumeEnrollmentId,
      if (requestedStep != null) stepParam: '${requestedStep!.number}',
      if (prefillLastName.isNotEmpty) 'pre_nom': prefillLastName,
      if (prefillSurname.isNotEmpty) 'pre_postnom': prefillSurname,
      if (prefillFirstName.isNotEmpty) 'pre_prenom': prefillFirstName,
      groupParam: ?sameLevelGroupId,
      levelParam: ?sameLevelId,
      sameAsParam: ?sameAsName,
      sameLevelNameParam: ?sameAsLevel,
      sessionParam: ?session,
    };
    return Uri(
      path: path,
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }

  static const stepParam = 'etape';
  static const draftParam = 'brouillon';
  static const groupParam = 'cycle';
  static const levelParam = 'classe';
  static const sessionParam = 's';
  static const sameAsParam = 'apres';
  static const sameLevelNameParam = 'classe_nom';

  static String? _blankToNull(String? v) =>
      v == null || v.trim().isEmpty ? null : v;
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
