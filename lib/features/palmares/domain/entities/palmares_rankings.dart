import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';

/// Un élève dans un classement au-delà de sa classe (lauréat, classement
/// d'une branche, meilleurs élèves) : il porte sa classe.
class PalmaresRankedStudent extends Equatable {
  final ClassResultsIdentity eleve;
  final String? classroomId;
  final String? classe;
  final String? levelId;
  final String? niveau;
  final int? place;
  final bool exAequo;
  final double? total;
  final double? max;
  final double? pourcentage;
  final ResultsMention? mention;

  const PalmaresRankedStudent({
    required this.eleve,
    this.classroomId,
    this.classe,
    this.levelId,
    this.niveau,
    this.place,
    this.exAequo = false,
    this.total,
    this.max,
    this.pourcentage,
    this.mention,
  });

  @override
  List<Object?> get props => [
    eleve,
    classroomId,
    classe,
    levelId,
    niveau,
    place,
    exAequo,
    total,
    max,
    pourcentage,
    mention,
  ];
}

/// Une branche au périmètre (P14) : une `ligneBaremeId`, jamais fusionnée par
/// nom. [classement] : tous les classés qui l'ont, triés par le serveur.
class PalmaresBranchStat extends Equatable {
  final String ligneBaremeId;
  final String libelle;
  final String? partie;
  final int ordre;
  final double? max;
  final int eleves;
  final double? moyenne;
  final int sousLaMoitie;
  final List<PalmaresRankedStudent> laureats;
  final List<PalmaresRankedStudent> classement;

  const PalmaresBranchStat({
    required this.ligneBaremeId,
    required this.libelle,
    this.partie,
    this.ordre = 0,
    this.max,
    this.eleves = 0,
    this.moyenne,
    this.sousLaMoitie = 0,
    this.laureats = const [],
    this.classement = const [],
  });

  @override
  List<Object?> get props => [
    ligneBaremeId,
    libelle,
    partie,
    ordre,
    max,
    eleves,
    moyenne,
    sousLaMoitie,
    laureats,
    classement,
  ];
}

/// Une grille du périmètre et les classes qui la suivent.
class PalmaresBranchGrid extends Equatable {
  final List<({String classroomId, String classe})> classes;
  final List<PalmaresBranchStat> branches;

  const PalmaresBranchGrid({this.classes = const [], this.branches = const []});

  @override
  List<Object?> get props => [classes, branches];
}

/// `GET /academics/palmares/branches` (classe ou niveau, PD4).
class PalmaresBranches extends Equatable {
  final PalmaresScopeHeader entete;
  final List<PalmaresBranchGrid> grilles;

  const PalmaresBranches({required this.entete, this.grilles = const []});

  @override
  List<Object?> get props => [entete, grilles];
}

/// Une section nommée des meilleurs élèves (un cycle, un niveau).
class PalmaresLeaderGroup extends Equatable {
  final String id;
  final String libelle;
  final String? cycleId;
  final List<PalmaresRankedStudent> eleves;

  const PalmaresLeaderGroup({
    required this.id,
    required this.libelle,
    this.cycleId,
    this.eleves = const [],
  });

  @override
  List<Object?> get props => [id, libelle, cycleId, eleves];
}

/// `GET /academics/palmares/meilleurs` (P13), sous `academics.stats.read`.
/// Les sections absentes du périmètre arrivent vides.
class PalmaresLeaders extends Equatable {
  final PalmaresScopeHeader entete;
  final List<PalmaresRankedStudent> principale;
  final List<PalmaresLeaderGroup> parCycle;
  final List<PalmaresLeaderGroup> parNiveau;

  const PalmaresLeaders({
    required this.entete,
    this.principale = const [],
    this.parCycle = const [],
    this.parNiveau = const [],
  });

  @override
  List<Object?> get props => [entete, principale, parCycle, parNiveau];
}
