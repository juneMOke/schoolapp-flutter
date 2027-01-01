import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_origin.dart';

class EnrollmentDetailIntent extends Equatable {
  static const String originQueryParameter = 'origin';
  static const String studentIdQueryParameter = 'studentId';
  static const String statusQueryParameter = 'status';
  static const String enrollmentTypeQueryParameter = 'enrollmentType';
  static const String resumeStageQueryParameter = 'stage';
  static const String prefillLastNameQueryParameter = 'pre_nom';
  static const String prefillSurnameQueryParameter = 'pre_postnom';
  static const String prefillFirstNameQueryParameter = 'pre_prenom';

  final EnrollmentDetailOrigin origin;
  final String enrollmentId;
  final String? studentId;
  final String? status;
  final String? enrollmentType;

  /// Reprise d'un brouillon : sa dernière étape enregistrée (F1). Le parcours
  /// rouvre l'étape qui la suit ; `null` = la première.
  final DraftStage? resumeStage;

  /// Nouvelle inscription : les nom, post-nom et prénom saisis dans la
  /// recherche (I9, A10), proposés à l'étape Identité. Vides par défaut.
  final String prefillLastName;
  final String prefillSurname;
  final String prefillFirstName;

  const EnrollmentDetailIntent({
    required this.origin,
    required this.enrollmentId,
    this.studentId,
    this.status,
    this.enrollmentType,
    this.resumeStage,
    this.prefillLastName = '',
    this.prefillSurname = '',
    this.prefillFirstName = '',
  });

  bool get hasPrefill =>
      prefillLastName.isNotEmpty ||
      prefillSurname.isNotEmpty ||
      prefillFirstName.isNotEmpty;

  /// [studentId] réutilise le slot générique pour porter le `preEnrollmentId`
  /// d'un candidat BRUT (`enrollmentId` encore vide, segment de route littéral
  /// `new`) à travers le round-trip GoRouter — même procédé que
  /// `.reRegistration` avec son `studentId` réel. Une fois le dossier seedé
  /// (id réel), `studentId` redevient superflu (le dossier se rouvre par
  /// `enrollmentId`).
  const EnrollmentDetailIntent.preRegistration({
    required String enrollmentId,
    String? studentId,
  }) : this(
         origin: EnrollmentDetailOrigin.preRegistration,
         enrollmentId: enrollmentId,
         studentId: studentId,
       );

  const EnrollmentDetailIntent.newFirstRegistration({
    String prefillLastName = '',
    String prefillSurname = '',
    String prefillFirstName = '',
  }) : this(
         origin: EnrollmentDetailOrigin.newFirstRegistration,
         enrollmentId: 'new',
         prefillLastName: prefillLastName,
         prefillSurname: prefillSurname,
         prefillFirstName: prefillFirstName,
       );

  const EnrollmentDetailIntent.reRegistration({
    required String enrollmentId,
    required String studentId,
  }) : this(
         origin: EnrollmentDetailOrigin.reRegistration,
         enrollmentId: enrollmentId,
         studentId: studentId,
       );

  /// Reprise d'un brouillon LOCAL déjà en base : l'`enrollmentId` est l'id
  /// client du dossier DRAFT ; `studentId` est indicatif (l'agrégat local le
  /// porte déjà). `enrollmentType` = valeur RÉELLE du dossier repris (portée
  /// par `EnrollmentSummary` au tap) : sans elle, un re-save d'identité
  /// écraserait un brouillon RE/PRE avec le défaut NEW (cf.
  /// `LocalDraftResumeDetailPolicy`). Pas de `status` : `draftStatus` est
  /// DÉRIVÉ du type par la policy, pas lu depuis un status persisté (qui
  /// peut être une valeur legacy périmée sur un brouillon ancien).
  const EnrollmentDetailIntent.localDraftResume({
    required String enrollmentId,
    String? studentId,
    String? enrollmentType,
    DraftStage? resumeStage,
  }) : this(
         origin: EnrollmentDetailOrigin.localDraftResume,
         enrollmentId: enrollmentId,
         studentId: studentId,
         enrollmentType: enrollmentType,
         resumeStage: resumeStage,
       );

  /// Correction d'un dossier **déjà complété**, ouvert depuis sa consultation.
  /// L'`enrollmentId` est celui du dossier finalisé en base — conservé, c'est la
  /// clé d'idempotence au push. `enrollmentType` porte la valeur RÉELLE du
  /// dossier (NEW/RE) pour la même raison que la reprise de brouillon : sans
  /// elle, un re-save d'identité écraserait le type par le défaut NEW.
  const EnrollmentDetailIntent.completedReedition({
    required String enrollmentId,
    String? studentId,
    String? enrollmentType,
  }) : this(
         origin: EnrollmentDetailOrigin.completedReedition,
         enrollmentId: enrollmentId,
         studentId: studentId,
         enrollmentType: enrollmentType,
       );

  EnrollmentDetailIntent withEnrollmentId(String enrollmentId) {
    return EnrollmentDetailIntent(
      origin: origin,
      enrollmentId: enrollmentId,
      studentId: studentId,
      status: status,
      enrollmentType: enrollmentType,
      resumeStage: resumeStage,
    );
  }

  Map<String, String> toQueryParameters() {
    return {
      originQueryParameter: origin.name,
      if (studentId != null && studentId!.isNotEmpty)
        studentIdQueryParameter: studentId!,
      if (status != null && status!.isNotEmpty) statusQueryParameter: status!,
      if (enrollmentType != null && enrollmentType!.isNotEmpty)
        enrollmentTypeQueryParameter: enrollmentType!,
      if (resumeStage != null) resumeStageQueryParameter: resumeStage!.wire,
      if (prefillLastName.isNotEmpty)
        prefillLastNameQueryParameter: prefillLastName,
      if (prefillSurname.isNotEmpty)
        prefillSurnameQueryParameter: prefillSurname,
      if (prefillFirstName.isNotEmpty)
        prefillFirstNameQueryParameter: prefillFirstName,
    };
  }

  String toLocation() {
    return Uri(
      path: '${EnrollmentConstants.enrollmentDetailRoute}/$enrollmentId',
      queryParameters: toQueryParameters(),
    ).toString();
  }

  static EnrollmentDetailIntent fromRouteContext({
    required String enrollmentId,
    required Map<String, String> queryParameters,
    Object? extra,
  }) {
    final extraIntent = extra is EnrollmentDetailIntent
        ? extra.withEnrollmentId(enrollmentId)
        : null;

    final origin = _parseOrigin(queryParameters[originQueryParameter]);
    if (origin == null) {
      return extraIntent ??
          EnrollmentDetailIntent.preRegistration(enrollmentId: enrollmentId);
    }

    final studentId = queryParameters[studentIdQueryParameter]?.trim();
    final status = queryParameters[statusQueryParameter]?.trim();
    final enrollmentType = queryParameters[enrollmentTypeQueryParameter]
        ?.trim();

    return switch (origin) {
      EnrollmentDetailOrigin.preRegistration =>
        EnrollmentDetailIntent.preRegistration(
          enrollmentId: enrollmentId,
          studentId: (studentId != null && studentId.isNotEmpty)
              ? studentId
              : null,
        ),
      EnrollmentDetailOrigin.reRegistration =>
        (studentId != null && studentId.isNotEmpty)
            ? EnrollmentDetailIntent.reRegistration(
                enrollmentId: enrollmentId,
                studentId: studentId,
              )
            : extraIntent ??
                  EnrollmentDetailIntent.preRegistration(
                    enrollmentId: enrollmentId,
                  ),
      EnrollmentDetailOrigin.firstRegistration => EnrollmentDetailIntent(
        origin: EnrollmentDetailOrigin.firstRegistration,
        enrollmentId: enrollmentId,
        studentId: studentId,
        status: status,
      ),
      EnrollmentDetailOrigin.newFirstRegistration => EnrollmentDetailIntent(
        origin: EnrollmentDetailOrigin.newFirstRegistration,
        enrollmentId: enrollmentId,
        studentId: studentId,
        status: status,
        prefillLastName:
            queryParameters[prefillLastNameQueryParameter]?.trim() ?? '',
        prefillSurname:
            queryParameters[prefillSurnameQueryParameter]?.trim() ?? '',
        prefillFirstName:
            queryParameters[prefillFirstNameQueryParameter]?.trim() ?? '',
      ),
      EnrollmentDetailOrigin.localDraftResume =>
        EnrollmentDetailIntent.localDraftResume(
          enrollmentId: enrollmentId,
          studentId: (studentId != null && studentId.isNotEmpty)
              ? studentId
              : null,
          enrollmentType: (enrollmentType != null && enrollmentType.isNotEmpty)
              ? enrollmentType
              : null,
          resumeStage: DraftStage.fromWire(
            queryParameters[resumeStageQueryParameter],
          ),
        ),
      EnrollmentDetailOrigin.completedReedition =>
        EnrollmentDetailIntent.completedReedition(
          enrollmentId: enrollmentId,
          studentId: (studentId != null && studentId.isNotEmpty)
              ? studentId
              : null,
          enrollmentType: (enrollmentType != null && enrollmentType.isNotEmpty)
              ? enrollmentType
              : null,
        ),
    };
  }

  static EnrollmentDetailOrigin? _parseOrigin(String? value) {
    return EnrollmentDetailOrigin.values
        .where((origin) => origin.name == value)
        .firstOrNull;
  }

  @override
  List<Object?> get props => [
    origin,
    enrollmentId,
    studentId,
    status,
    enrollmentType,
    resumeStage,
    prefillLastName,
    prefillSurname,
    prefillFirstName,
  ];
}
