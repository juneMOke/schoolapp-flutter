import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';

/// La requête de la liste telle qu'elle vit dans l'adresse (Q2) : un F5, un
/// lien ou Précédent rouvre la même liste. Une valeur par défaut n'y figure
/// pas ; une valeur retouchée à la main retombe sur le défaut. Les noms ne
/// s'y écrivent qu'à « Rechercher » (R7) : jamais une entrée par frappe.
abstract final class FirstEnrollmentAddress {
  static const listParam = 'liste';
  static const missingParam = 'motif';
  static const cycleParam = 'cycle';
  static const levelParam = 'niveau';
  static const lastNameParam = 'nom';
  static const surnameParam = 'postnom';
  static const firstNameParam = 'prenom';
  static const matriculeParam = 'matricule';
  static const periodParam = 'inscrits';
  static const sortParam = 'tri';
  static const viewParam = 'vue';
  static const pageParam = 'page';

  static const keys = [
    listParam,
    missingParam,
    cycleParam,
    levelParam,
    lastNameParam,
    surnameParam,
    firstNameParam,
    matriculeParam,
    periodParam,
    sortParam,
    viewParam,
    pageParam,
  ];

  static const listWords = {
    FirstEnrollmentList.all: null,
    FirstEnrollmentList.drafts: 'brouillons',
    FirstEnrollmentList.complete: 'complets',
    FirstEnrollmentList.incomplete: 'a-completer',
    FirstEnrollmentList.withoutGuardian: 'sans-tuteur',
    FirstEnrollmentList.deactivated: 'desactives',
  };

  static const _missingWords = {
    DossierGap.guardian: 'tuteur',
    DossierGap.address: 'adresse',
    DossierGap.previousYear: 'annee-precedente',
    DossierGap.firstName: 'prenom',
    DossierGap.birthDate: 'date-de-naissance',
    DossierGap.birthPlace: 'lieu-de-naissance',
    DossierGap.nationality: 'nationalite',
  };

  static const _periodWords = {
    EnrolledPeriod.year: null,
    EnrolledPeriod.week: 'semaine',
    EnrolledPeriod.day: 'aujourdhui',
  };

  static const _sortWords = {
    FirstEnrollmentSort.name: null,
    FirstEnrollmentSort.matricule: 'matricule',
    FirstEnrollmentSort.classroom: 'classe',
    FirstEnrollmentSort.newest: 'recents',
  };

  static const _viewWords = {
    FirstEnrollmentView.list: null,
    FirstEnrollmentView.byLevel: 'par-classe',
  };

  /// Le mot d'un motif, pour le lien du tableau de bord (U8).
  static String missingWord(DossierGap gap) => _missingWords[gap]!;

  static Map<String, String?> toParams(FirstEnrollmentQuery q) => {
    listParam: listWords[q.list],
    missingParam: q.list == FirstEnrollmentList.incomplete && q.missing != null
        ? _missingWords[q.missing]
        : null,
    cycleParam: q.cycleId,
    levelParam: q.levelId,
    lastNameParam: _text(q.lastName),
    surnameParam: _text(q.surname),
    firstNameParam: _text(q.firstName),
    matriculeParam: _text(q.matricule),
    periodParam: _periodWords[q.period],
    sortParam: _sortWords[q.sort],
    viewParam: _viewWords[q.view],
    pageParam: q.page > 0 ? '${q.page + 1}' : null,
  };

  static FirstEnrollmentQuery fromParams(Map<String, String?> v) {
    final list = _of(listWords, v[listParam], FirstEnrollmentList.all);
    final page = int.tryParse(v[pageParam] ?? '');
    return FirstEnrollmentQuery(
      list: list,
      missing: list == FirstEnrollmentList.incomplete
          ? _of<DossierGap?>(_missingWords, v[missingParam], null)
          : null,
      cycleId: _text(v[cycleParam] ?? ''),
      levelId: _text(v[levelParam] ?? ''),
      lastName: v[lastNameParam]?.trim() ?? '',
      surname: v[surnameParam]?.trim() ?? '',
      firstName: v[firstNameParam]?.trim() ?? '',
      matricule: v[matriculeParam]?.trim().toUpperCase() ?? '',
      period: _of(_periodWords, v[periodParam], EnrolledPeriod.year),
      sort: _of(_sortWords, v[sortParam], FirstEnrollmentSort.name),
      view: _of(_viewWords, v[viewParam], FirstEnrollmentView.list),
      // Une page au-delà de la dernière est rebornée par la projection.
      page: page != null && page > 1 ? page - 1 : 0,
    );
  }

  static String? _text(String value) {
    final t = value.trim();
    return t.isEmpty ? null : t;
  }

  static T _of<T>(Map<T, String?> words, String? word, T fallback) {
    if (word == null) return fallback;
    for (final e in words.entries) {
      if (e.value == word) return e.key;
    }
    return fallback;
  }
}
