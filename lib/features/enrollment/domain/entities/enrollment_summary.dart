import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/reenrollment_info.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_summary.dart';

class EnrollmentSummary extends Equatable {
  final String enrollmentId;
  final String enrollmentCode;
  final String status;
  final StudentSummary student;

  /// Type d'inscription (valeur API : `NEW_ENROLLMENT` / `RE_ENROLLMENT` /
  /// `PRE_ENROLLMENT`). Axe **orthogonal** au [status] : un dossier de
  /// réinscription suit le même cycle de `status` qu'une première inscription
  /// (`IN_PROGRESS` en brouillon) — seul un dossier RE créé avant cet
  /// alignement peut encore porter `status = PRE_REGISTERED` (auto-guérison
  /// au prochain re-save, cf. `LocalDraftResumeDetailPolicy.draftStatus`).
  /// Null pour un résumé issu du serveur (le DTO online ne l'expose pas
  /// encore) → l'UI retombe sur l'affichage par statut. Voir [isReEnrollment].
  final String? enrollmentType;

  /// État de synchro du dossier LOCAL projeté dans la liste (null pour un
  /// résumé issu du serveur, qui n'a pas d'axe synchro). Sert à distinguer un
  /// **brouillon local** (`DRAFT`, repris depuis le listing) des dossiers
  /// autoritaires. Voir [isLocalDraft].
  final SyncState? syncState;

  /// Niveau **de la ligne**, quand la source sait le dire — seule la lecture
  /// LOCALE le sait aujourd'hui (le `EnrollmentSummaryDto` du serveur ne porte
  /// aucun niveau, donc un résumé issu du réseau les laisse à `null`).
  ///
  /// Sans eux, la seule source d'un niveau à l'affichage serait les critères de
  /// la recherche : une recherche par identité n'en transporte aucun, et la
  /// ligne ne saurait pas dire de quel niveau est l'élève trouvé.
  ///
  /// `schoolLevelName` peut être `null` alors que [schoolLevelId] est renseigné
  /// (référentiel pas encore descendu) : ne jamais déduire l'absence de niveau
  /// de l'absence de libellé.
  final String? schoolLevelId;
  final String? schoolLevelName;
  final String? schoolLevelGroupName;

  /// Année de l'inscription — connue de la seule lecture LOCALE.
  final String? academicYearId;

  /// Début de la période de désactivation ouverte (lecture LOCALE) ; `null`
  /// si l'élève n'est pas désactivé. [suspensionReason] : code du motif.
  final DateTime? suspendedAt;
  final String? suspensionReason;

  /// Manques du dossier (R3, lecture LOCALE) ; vide = complet.
  final List<DossierGap> dossierGaps;

  /// Classe de l'année (lecture LOCALE), `null` si non affecté.
  final String? classroomId;
  final String? classroomName;

  /// Ce que la cohorte N-1 dit de l'élève (liste Réinscriptions), sinon
  /// `null`.
  final ReenrollmentInfo? reenrollment;

  /// Raisons « à vérifier » posées par un accusé (lecture LOCALE).
  final List<ReviewNoteItem> reviewNote;

  const EnrollmentSummary({
    required this.enrollmentId,
    required this.enrollmentCode,
    required this.status,
    required this.student,
    this.enrollmentType,
    this.syncState,
    this.schoolLevelId,
    this.schoolLevelName,
    this.schoolLevelGroupName,
    this.academicYearId,
    this.suspendedAt,
    this.suspensionReason,
    this.dossierGaps = const [],
    this.classroomId,
    this.classroomName,
    this.reenrollment,
    this.reviewNote = const [],
  });

  /// La même ligne, avec ce que la cohorte N-1 dit de l'élève.
  EnrollmentSummary withReenrollment(ReenrollmentInfo? info) =>
      EnrollmentSummary(
        enrollmentId: enrollmentId,
        enrollmentCode: enrollmentCode,
        status: status,
        student: student,
        enrollmentType: enrollmentType,
        syncState: syncState,
        schoolLevelId: schoolLevelId,
        schoolLevelName: schoolLevelName,
        schoolLevelGroupName: schoolLevelGroupName,
        academicYearId: academicYearId,
        suspendedAt: suspendedAt,
        suspensionReason: suspensionReason,
        dossierGaps: dossierGaps,
        classroomId: classroomId,
        classroomName: classroomName,
        reenrollment: info,
        reviewNote: reviewNote,
      );

  /// « Inscrit — à compléter » : dossier confirmé (pas un brouillon, pas un
  /// candidat) avec au moins un manque (R3).
  bool get isIncomplete =>
      dossierGaps.isNotEmpty && enrollmentId.isNotEmpty && !isLocalDraft;

  /// L'élève est désactivé : toujours inscrit, mis de côté.
  bool get isSuspended => suspendedAt != null;

  /// Seul un dossier complété, tiré de la base locale, se désactive.
  bool get isSuspendable =>
      status == 'COMPLETED' &&
      enrollmentId.isNotEmpty &&
      academicYearId != null;

  /// Vrai pour un brouillon local du wizard offline (non finalisé, non
  /// synchronisé) : la ligne est repérée « Brouillon » et son tap reprend le
  /// wizard au lieu d'ouvrir la consultation.
  bool get isLocalDraft => syncState == SyncState.draft;

  /// Vrai pour un dossier de **réinscription** (type `RE_ENROLLMENT`) : la ligne
  /// affiche une pastille de type « Réinscription » à la place du statut, pour
  /// distinguer visuellement du statut brut (`IN_PROGRESS` en flux normal, ou
  /// un legacy `PRE_REGISTERED` — un dossier RE ne se fie jamais au `status`
  /// pour son affichage, seulement au `enrollmentType`).
  bool get isReEnrollment => enrollmentType == 'RE_ENROLLMENT';

  /// Vrai pour un **candidat de réinscription** du vivier N-1 pas encore
  /// transformé en dossier (`enrollmentId` vide — même convention que le routage
  /// du tap dans le scaffold : id vide → seed d'un nouveau brouillon RE). La
  /// ligne affiche « À réinscrire » plutôt que le statut brut `PENDING`.
  bool get isReenrollmentCandidate => enrollmentId.isEmpty;

  /// Vrai pour un dossier (ou candidat) de **pré-inscription** (type
  /// `PRE_ENROLLMENT`) — qu'il soit encore un candidat brut du vivier
  /// (`enrollmentId` vide) ou déjà un dossier local. Contrairement à RE, PRE
  /// n'a que 2 pastilles (En cours / Pré-inscrit) : pas de 3e état "candidat
  /// non engagé", donc pas de getter séparé pour le candidat brut — un
  /// candidat PRE affiche déjà « En cours » comme un dossier fraîchement
  /// seedé (voir `preEnrollmentCandidateToEnrollmentSummary`).
  bool get isPreEnrollment => enrollmentType == 'PRE_ENROLLMENT';

  @override
  List<Object?> get props => [
    enrollmentId,
    enrollmentCode,
    status,
    student,
    enrollmentType,
    syncState,
    schoolLevelId,
    schoolLevelName,
    schoolLevelGroupName,
    academicYearId,
    suspendedAt,
    suspensionReason,
    dossierGaps,
    classroomId,
    classroomName,
    reenrollment,
    reviewNote,
  ];
}
