import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// L'étape à saisir dans toute l'école (« Classes prêtes · P5 12 / 18 »).
class ResultsSchoolFill extends Equatable {
  final String? cibleKey;
  final String code;
  final int classes;
  final int ready;
  final int? percent;
  final int missing;

  const ResultsSchoolFill({
    this.cibleKey,
    this.code = '',
    this.classes = 0,
    this.ready = 0,
    this.percent,
    this.missing = 0,
  });

  @override
  List<Object?> get props => [cibleKey, code, classes, ready, percent, missing];
}

/// Le bandeau (R1, R3) : toute l'école, quel que soit le filtre des onglets.
class ResultsSchool extends Equatable {
  final double? moyenne;
  final double? tauxReussite;
  final ResultsComparison? comparaison;
  final int elevesClasses;
  final int effectif;
  final int reussites;

  /// Rythmes mixtes : les chiffres sont ceux de ce cycle, pas « toute l'école ».
  final String? cycleLibelle;
  final List<ResultsFrise> frises;

  /// `null` : tout est clôturé.
  final ResultsSchoolFill? remplissage;

  const ResultsSchool({
    this.moyenne,
    this.tauxReussite,
    this.comparaison,
    this.elevesClasses = 0,
    this.effectif = 0,
    this.reussites = 0,
    this.cycleLibelle,
    this.frises = const [],
    this.remplissage,
  });

  @override
  List<Object?> get props => [
    moyenne,
    tauxReussite,
    comparaison,
    elevesClasses,
    effectif,
    reussites,
    cycleLibelle,
    frises,
    remplissage,
  ];
}

/// Une classe au classement par taux de réussite (R13).
class ResultsRankedClass extends Equatable {
  final String classroomId;
  final String classe;
  final String? levelId;
  final String niveau;
  final double? tauxReussite;
  final double? tauxDeltaPts;
  final double? moyenne;
  final int elevesClasses;
  final int effectif;

  const ResultsRankedClass({
    required this.classroomId,
    required this.classe,
    this.levelId,
    this.niveau = '',
    this.tauxReussite,
    this.tauxDeltaPts,
    this.moyenne,
    this.elevesClasses = 0,
    this.effectif = 0,
  });

  @override
  List<Object?> get props => [
    classroomId,
    classe,
    levelId,
    niveau,
    tauxReussite,
    tauxDeltaPts,
    moyenne,
    elevesClasses,
    effectif,
  ];
}

/// Un cours du périmètre (`GET /cours`), du plus faible au plus fort.
class ResultsCourseAverage extends Equatable {
  final String brancheId;
  final String libelle;
  final double? moyenne;
  final double? tauxReussite;
  final int classes;

  const ResultsCourseAverage({
    required this.brancheId,
    required this.libelle,
    this.moyenne,
    this.tauxReussite,
    this.classes = 0,
  });

  @override
  List<Object?> get props => [
    brancheId,
    libelle,
    moyenne,
    tauxReussite,
    classes,
  ];
}
