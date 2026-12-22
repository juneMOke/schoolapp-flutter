import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';

/// Les compteurs des listes (R4) et des motifs, sur le périmètre seul, sans
/// les autres critères.
class FirstEnrollmentCounts extends Equatable {
  final Map<FirstEnrollmentList, int> byList;

  /// Les motifs de « Dossiers à compléter », dans l'ordre de la spec ; un
  /// motif à 0 n'y figure pas.
  final Map<DossierGap, int> byGap;

  const FirstEnrollmentCounts({required this.byList, required this.byGap});

  static const FirstEnrollmentCounts zero = FirstEnrollmentCounts(
    byList: {},
    byGap: {},
  );

  int of(FirstEnrollmentList list) => byList[list] ?? 0;

  @override
  List<Object?> get props => [byList, byGap];
}

/// Un groupe de la vue Par classe : un niveau (F9), ou « niveau non choisi »
/// ([levelId] nul) en dernier.
class LevelGroup extends Equatable {
  final String? levelId;
  final String? levelName;
  final String? cycleName;
  final List<FirstEnrollmentRow> rows;
  final int drafts;
  final int incomplete;
  final int withoutGuardian;

  const LevelGroup({
    required this.levelId,
    required this.levelName,
    required this.cycleName,
    required this.rows,
    required this.drafts,
    required this.incomplete,
    required this.withoutGuardian,
  });

  @override
  List<Object?> get props => [
    levelId,
    levelName,
    cycleName,
    rows,
    drafts,
    incomplete,
    withoutGuardian,
  ];
}

/// Ce que l'écran montre pour une requête : la page, le total filtré, le
/// total du périmètre, les compteurs et, en vue Par classe, les groupes.
class FirstEnrollmentViewData extends Equatable {
  final List<FirstEnrollmentRow> pageRows;
  final int matchCount;
  final int perimeterCount;
  final int pageCount;
  final int page;
  final FirstEnrollmentCounts counts;
  final List<LevelGroup> levelGroups;

  /// Lignes retenues que l'export du serveur ne contient pas : les
  /// brouillons (sur la tablette seulement) et les inscriptions pas encore
  /// envoyées (L8).
  final int draftMatches;
  final int unsentMatches;

  /// Désactivés retirés par « Masquer les désactivés » (R16) : « 465 élèves
  /// sur 478 » compte aussi ceux-là.
  final int hiddenDeactivated;

  const FirstEnrollmentViewData({
    required this.pageRows,
    required this.matchCount,
    required this.perimeterCount,
    required this.pageCount,
    required this.page,
    required this.counts,
    this.levelGroups = const [],
    this.draftMatches = 0,
    this.unsentMatches = 0,
    this.hiddenDeactivated = 0,
  });

  /// Les inscriptions à l'écran : la page, ou les élèves des groupes.
  Set<String> get shownIds => {
    for (final r in pageRows) r.enrollmentId,
    for (final g in levelGroups)
      for (final r in g.rows) r.enrollmentId,
  };

  @override
  List<Object?> get props => [
    pageRows,
    matchCount,
    perimeterCount,
    pageCount,
    page,
    counts,
    levelGroups,
    draftMatches,
    unsentMatches,
    hiddenDeactivated,
  ];
}
