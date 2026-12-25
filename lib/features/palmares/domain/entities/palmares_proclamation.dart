import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// Une ligne de la liste de proclamation (D5). Non classé : ni place, ni %,
/// ni mention, ni décision.
class PalmaresLine extends Equatable {
  final ClassResultsIdentity eleve;
  final bool nonClasse;
  final int? place;
  final bool exAequo;
  final double? pourcentage;

  /// `null` sous le seuil (groupe « Sous le seuil ») ou non classé.
  final ResultsMention? mention;
  final PalmaresDecision? decision;

  const PalmaresLine({
    required this.eleve,
    this.nonClasse = false,
    this.place,
    this.exAequo = false,
    this.pourcentage,
    this.mention,
    this.decision,
  });

  @override
  List<Object?> get props => [
    eleve,
    nonClasse,
    place,
    exAequo,
    pourcentage,
    mention,
    decision,
  ];
}

/// Le bloc d'une classe (P10) : ses chiffres, son statut, sa liste. Les
/// élèves arrivent triés (classés par place puis nom, non classés ensuite).
class PalmaresClassBlock extends Equatable {
  final String classroomId;
  final String classe;
  final String? levelId;
  final String? niveau;
  final String? cycleId;
  final String? cycle;
  final bool provisoire;
  final List<ResultsMotif> motifs;
  final int effectif;
  final int elevesClasses;
  final int nonClasses;

  /// Moyenne arithmétique des % des classés ; `null` sans élève classé.
  final double? moyenneClasse;

  /// Classés à 50,00 % ou plus.
  final int reussites;
  final bool vide;
  final List<PalmaresLine> eleves;

  const PalmaresClassBlock({
    required this.classroomId,
    required this.classe,
    this.levelId,
    this.niveau,
    this.cycleId,
    this.cycle,
    this.provisoire = false,
    this.motifs = const [],
    this.effectif = 0,
    this.elevesClasses = 0,
    this.nonClasses = 0,
    this.moyenneClasse,
    this.reussites = 0,
    this.vide = false,
    this.eleves = const [],
  });

  List<PalmaresLine> get classes => [
    for (final line in eleves)
      if (!line.nonClasse) line,
  ];

  List<PalmaresLine> get unranked => [
    for (final line in eleves)
      if (line.nonClasse) line,
  ];

  @override
  List<Object?> get props => [
    classroomId,
    classe,
    levelId,
    niveau,
    cycleId,
    cycle,
    provisoire,
    motifs,
    effectif,
    elevesClasses,
    nonClasses,
    moyenneClasse,
    reussites,
    vide,
    eleves,
  ];
}

/// `GET /academics/palmares/proclamation` : l'onglet Par classe et le
/// bandeau de la page (frise, listes, statut).
class PalmaresProclamation extends Equatable {
  final PalmaresScopeHeader entete;
  final List<ResultsFrise> frises;
  final List<PalmaresClassBlock> blocs;

  /// Les classes du niveau et leur état sur la même étape (contrat lot 5
  /// §1) ; vide hors d'une classe.
  final List<ClassResultsLevelClass> classesNiveau;

  const PalmaresProclamation({
    required this.entete,
    this.frises = const [],
    this.blocs = const [],
    this.classesNiveau = const [],
  });

  PalmaresClassBlock? block(String classroomId) {
    for (final b in blocs) {
      if (b.classroomId == classroomId) return b;
    }
    return null;
  }

  @override
  List<Object?> get props => [entete, frises, blocs, classesNiveau];
}
