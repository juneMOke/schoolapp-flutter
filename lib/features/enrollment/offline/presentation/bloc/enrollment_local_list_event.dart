part of 'enrollment_local_list_bloc.dart';

sealed class EnrollmentLocalListEvent extends Equatable {
  const EnrollmentLocalListEvent();

  @override
  List<Object?> get props => [];
}

/// Réinitialise le listing (retour à l'état initial : ni requête, ni résultats).
class LocalListResetRequested extends EnrollmentLocalListEvent {
  const LocalListResetRequested();
}

/// Rejoue la dernière requête à sa page courante (re-lecture locale).
class LocalListRefreshRequested extends EnrollmentLocalListEvent {
  const LocalListRefreshRequested();
}

/// Montre ou masque les élèves désactivés (bascule « Afficher les
/// désactivés »), sans relire la base ; retour en première page.
class LocalListShowSuspendedChanged extends EnrollmentLocalListEvent {
  final bool show;

  const LocalListShowSuspendedChanged(this.show);

  @override
  List<Object?> get props => [show];
}

/// Filtre « Dossier » (R17) : recompose la liste sans relire la base.
class LocalListDossierFilterChanged extends EnrollmentLocalListEvent {
  final DossierFilter filter;

  const LocalListDossierFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Filtre « Arriérés » de la liste Réinscriptions (R22).
class LocalListArrearsFilterChanged extends EnrollmentLocalListEvent {
  final ArrearsFilter filter;

  const LocalListArrearsFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// Filtre de classe (barre « Par classe ») ; `null` = toutes.
class LocalListClassroomFilterChanged extends EnrollmentLocalListEvent {
  final String? classroomId;

  const LocalListClassroomFilterChanged(this.classroomId);

  @override
  List<Object?> get props => [classroomId];
}

/// Change de page (pagination client-side sur le cache de la dernière requête).
class LocalListPageRequested extends EnrollmentLocalListEvent {
  final int page;

  const LocalListPageRequested({required this.page});

  @override
  List<Object?> get props => [page];
}

/// Liste par statut métier (listing principal — première inscription /
/// préinscriptions).
class LocalListByStatusRequested extends EnrollmentLocalListEvent {
  final String status;
  final String academicYearId;
  final String? enrollmentType;
  final int page;
  final int size;

  const LocalListByStatusRequested({
    required this.status,
    this.academicYearId = '',
    this.enrollmentType,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    enrollmentType,
    page,
    size,
  ];
}

/// Recherche par nom (raffinée client-side sur la base filtrée par statut).
class LocalListByStudentNameRequested extends EnrollmentLocalListEvent {
  final String status;
  final String academicYearId;
  final String? enrollmentType;
  final String firstName;
  final String lastName;
  final String surname;
  final int page;
  final int size;

  const LocalListByStudentNameRequested({
    required this.status,
    this.academicYearId = '',
    this.enrollmentType,
    required this.firstName,
    required this.lastName,
    required this.surname,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    enrollmentType,
    firstName,
    lastName,
    surname,
    page,
    size,
  ];
}

/// Recherche par noms + date de naissance (raffinée client-side).
class LocalListByStudentNamesAndDateOfBirthRequested
    extends EnrollmentLocalListEvent {
  final String status;
  final String academicYearId;
  final String? enrollmentType;
  final String firstName;
  final String lastName;
  final String surname;
  final String dateOfBirth;
  final int page;
  final int size;

  const LocalListByStudentNamesAndDateOfBirthRequested({
    required this.status,
    this.academicYearId = '',
    this.enrollmentType,
    required this.firstName,
    required this.lastName,
    required this.surname,
    required this.dateOfBirth,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    enrollmentType,
    firstName,
    lastName,
    surname,
    dateOfBirth,
    page,
    size,
  ];
}

/// Recherche par date de naissance exacte (raffinée client-side).
class LocalListByDateOfBirthRequested extends EnrollmentLocalListEvent {
  final String status;
  final String academicYearId;
  final String? enrollmentType;
  final String dateOfBirth;
  final int page;
  final int size;

  const LocalListByDateOfBirthRequested({
    required this.status,
    this.academicYearId = '',
    this.enrollmentType,
    required this.dateOfBirth,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    enrollmentType,
    dateOfBirth,
    page,
    size,
  ];
}

/// Recherche par info académique (réinscriptions) : base = niveaux locaux,
/// raffinement nom client-side.
class LocalListByAcademicInfoRequested extends EnrollmentLocalListEvent {
  final String firstName;
  final String lastName;
  final String surname;
  final String schoolLevelGroupId;
  final String schoolLevelId;
  final int page;
  final int size;

  const LocalListByAcademicInfoRequested({
    required this.firstName,
    required this.lastName,
    required this.surname,
    required this.schoolLevelGroupId,
    required this.schoolLevelId,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    surname,
    schoolLevelGroupId,
    schoolLevelId,
    page,
    size,
  ];
}

/// Recherche par info académique (Première inscription) : dossiers de l'année
/// courante bornés au niveau/groupe visé ET au statut métier actif (brouillons
/// inclus), raffinement nom client-side. Réutilise le type de requête
/// `byAcademicInfo` (widgets de résultats inchangés), la source étant portée
/// par [AcademicInfoSource.currentYearByStatus].
class LocalListByAcademicInfoAndStatusRequested
    extends EnrollmentLocalListEvent {
  final String status;
  final String academicYearId;
  final String? enrollmentType;
  final String firstName;
  final String lastName;
  final String surname;
  final String schoolLevelGroupId;
  final String schoolLevelId;
  final int page;
  final int size;

  const LocalListByAcademicInfoAndStatusRequested({
    required this.status,
    this.academicYearId = '',
    this.enrollmentType,
    required this.firstName,
    required this.lastName,
    required this.surname,
    required this.schoolLevelGroupId,
    required this.schoolLevelId,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    status,
    academicYearId,
    enrollmentType,
    firstName,
    lastName,
    surname,
    schoolLevelGroupId,
    schoolLevelId,
    page,
    size,
  ];
}

/// Recherche par info académique (pré-inscriptions) : vivier
/// `ref_pre_enrollments`, raffinement nom client-side. Réutilise le type de
/// requête `byAcademicInfo` (widgets de résultats inchangés), la source étant
/// portée par [AcademicInfoSource.preEnrollmentCohort]. Pas d'axe
/// status/enrollmentType : le vivier PRE n'en a pas besoin (miroir RE).
class LocalListByPreEnrollmentAcademicInfoRequested
    extends EnrollmentLocalListEvent {
  final String firstName;
  final String lastName;
  final String surname;
  final String schoolLevelGroupId;
  final String schoolLevelId;
  final int page;
  final int size;

  const LocalListByPreEnrollmentAcademicInfoRequested({
    required this.firstName,
    required this.lastName,
    required this.surname,
    required this.schoolLevelGroupId,
    required this.schoolLevelId,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
  });

  @override
  List<Object?> get props => [
    firstName,
    lastName,
    surname,
    schoolLevelGroupId,
    schoolLevelId,
    page,
    size,
  ];
}

/// Recherche **Facturation** : les élèves réellement inscrits l'année courante
/// (dossiers finalisés SYNCED|PENDING_SYNC|SYNC_ERROR), et non le vivier de
/// réinscription N-1. Base = table `enrollments` scopée année + niveaux ;
/// raffinement nom client-side. Réutilise le type de requête `byAcademicInfo`
/// (les widgets de résultats restent inchangés), la source étant portée par
/// [AcademicInfoSource.currentYearEnrolled].
class LocalListByEnrolledAcademicInfoRequested
    extends EnrollmentLocalListEvent {
  final String academicYearId;
  final String firstName;
  final String lastName;
  final String surname;
  final String schoolLevelGroupId;
  final String schoolLevelId;
  final int page;
  final int size;

  /// Les élèves désactivés aussi (Documents) ; exclus par défaut.
  final bool includeSuspended;

  const LocalListByEnrolledAcademicInfoRequested({
    required this.academicYearId,
    required this.firstName,
    required this.lastName,
    required this.surname,
    required this.schoolLevelGroupId,
    required this.schoolLevelId,
    this.page = 0,
    this.size = AppConstants.enrollmentDefaultPageSize,
    this.includeSuspended = false,
  });

  @override
  List<Object?> get props => [
    academicYearId,
    firstName,
    lastName,
    surname,
    schoolLevelGroupId,
    schoolLevelId,
    page,
    size,
    includeSuspended,
  ];
}
