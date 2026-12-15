import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Les six listes (R4). `withoutGuardian` est un sous-ensemble de
/// `incomplete` : il n'entre pas dans la somme.
enum FirstEnrollmentList {
  all,
  drafts,
  complete,
  incomplete,
  withoutGuardian,
  deactivated,
}

/// « Inscrits » (R6, contrat §2.3 et avenant) : sur `enrollment_date`, au jour
/// de Kinshasa.
enum EnrolledPeriod { year, week, day }

/// Les tris (R8, contrat §2.4).
/// Le nom d'abord, par défaut (avenant 6) ; plus de « Reste dû » : la
/// liste ne parle plus des frais.
enum FirstEnrollmentSort { name, matricule, classroom, newest }

/// La vue des résultats.
enum FirstEnrollmentView { list, byLevel }

/// Ce que la secrétaire a demandé : liste, motif, critères, tri, vue, page.
/// Tout ce qui est ici vit aussi dans l'adresse (Q2).
class FirstEnrollmentQuery extends Equatable {
  static const int pageSize = 15;

  final FirstEnrollmentList list;

  /// Un motif de « Dossiers à compléter » ; ignoré sur une autre liste.
  final DossierGap? missing;
  final String? cycleId;
  final String? levelId;
  final String lastName;
  final String surname;
  final String firstName;
  final String matricule;
  final EnrolledPeriod period;
  final FirstEnrollmentSort sort;
  final FirstEnrollmentView view;

  /// Page affichée, à partir de 0.
  final int page;

  const FirstEnrollmentQuery({
    this.list = FirstEnrollmentList.all,
    this.missing,
    this.cycleId,
    this.levelId,
    this.lastName = '',
    this.surname = '',
    this.firstName = '',
    this.matricule = '',
    this.period = EnrolledPeriod.year,
    this.sort = FirstEnrollmentSort.name,
    this.view = FirstEnrollmentView.list,
    this.page = 0,
  });

  /// Un critère est posé (hors liste, tri, vue et page) : sert à choisir
  /// entre « Aucun élève inscrit » et « Aucun élève ne correspond ».
  bool get hasCriteria =>
      cycleId != null ||
      levelId != null ||
      lastName.trim().isNotEmpty ||
      surname.trim().isNotEmpty ||
      firstName.trim().isNotEmpty ||
      matricule.trim().isNotEmpty ||
      period != EnrolledPeriod.year;

  FirstEnrollmentQuery copyWith({
    FirstEnrollmentList? list,
    Object? missing = _keep,
    Object? cycleId = _keep,
    Object? levelId = _keep,
    String? lastName,
    String? surname,
    String? firstName,
    String? matricule,
    EnrolledPeriod? period,
    FirstEnrollmentSort? sort,
    FirstEnrollmentView? view,
    int? page,
  }) => FirstEnrollmentQuery(
    list: list ?? this.list,
    missing: identical(missing, _keep) ? this.missing : missing as DossierGap?,
    cycleId: identical(cycleId, _keep) ? this.cycleId : cycleId as String?,
    levelId: identical(levelId, _keep) ? this.levelId : levelId as String?,
    lastName: lastName ?? this.lastName,
    surname: surname ?? this.surname,
    firstName: firstName ?? this.firstName,
    matricule: matricule ?? this.matricule,
    period: period ?? this.period,
    sort: sort ?? this.sort,
    view: view ?? this.view,
    page: page ?? this.page,
  );

  @override
  List<Object?> get props => [
    list,
    missing,
    cycleId,
    levelId,
    lastName,
    surname,
    firstName,
    matricule,
    period,
    sort,
    view,
    page,
  ];
}

const Object _keep = Object();
