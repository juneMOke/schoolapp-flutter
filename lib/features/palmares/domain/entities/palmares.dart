import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';

export 'palmares_query.dart';

/// Le palmarès d'une classe, calculé par le serveur (`GET /academics/palmares`).
class Palmares extends Equatable {
  final PalmaresEntete entete;
  final List<PalmaresPartie> parties;
  final double maxTotal;
  final List<PalmaresEleve> eleves;

  const Palmares({
    required this.entete,
    required this.parties,
    required this.maxTotal,
    required this.eleves,
  });

  /// Les branches à plat, dans l'ordre des parties : l'ordre des colonnes.
  List<PalmaresBranche> get branches => [
    for (final partie in parties) ...partie.branches,
  ];

  @override
  List<Object?> get props => [entete, parties, maxTotal, eleves];
}

/// L'en-tête de la grille. Les champs v1 (cible, statut, chiffres) sont
/// facultatifs : un serveur d'avant la v1 ne les envoie pas.
class PalmaresEntete extends Equatable {
  final String classe;
  final String? titulaire;
  final String anneeScolaire;
  final String porteeLibelle;
  final int effectif;

  /// Le nombre d'élèves **classés** (nom historique du contrat).
  final int classes;
  final String? classroomId;
  final String? cibleKey;
  final String? cibleCode;
  final ResultsStatut? cibleStatut;
  final List<ResultsCibleOption> ciblesOffertes;
  final String? levelId;
  final String? niveau;
  final bool provisoire;
  final List<ResultsMotif> motifs;
  final int seuil;
  final double? moyenneClasse;
  final int reussites;
  final String? aujourdhui;
  final DateTime? situationAt;

  const PalmaresEntete({
    required this.classe,
    required this.anneeScolaire,
    required this.porteeLibelle,
    required this.effectif,
    required this.classes,
    this.titulaire,
    this.classroomId,
    this.cibleKey,
    this.cibleCode,
    this.cibleStatut,
    this.ciblesOffertes = const [],
    this.levelId,
    this.niveau,
    this.provisoire = false,
    this.motifs = const [],
    this.seuil = ResultsHeader.defaultSeuil,
    this.moyenneClasse,
    this.reussites = 0,
    this.aujourdhui,
    this.situationAt,
  });

  @override
  List<Object?> get props => [
    classe,
    titulaire,
    anneeScolaire,
    porteeLibelle,
    effectif,
    classes,
    classroomId,
    cibleKey,
    cibleCode,
    cibleStatut,
    ciblesOffertes,
    levelId,
    niveau,
    provisoire,
    motifs,
    seuil,
    moyenneClasse,
    reussites,
    aujourdhui,
    situationAt,
  ];
}

/// Une partie du palmarès (« Partie française », « English section ») : une
/// rubrique racine de la grille.
class PalmaresPartie extends Equatable {
  final String id;
  final String libelle;
  final List<PalmaresBranche> branches;

  const PalmaresPartie({
    required this.id,
    required this.libelle,
    required this.branches,
  });

  @override
  List<Object?> get props => [id, libelle, branches];
}

/// Une branche de la grille. [max] est celui de la classe (le plus grand des
/// maxima de ses élèves) : l'en-tête « /80 ».
class PalmaresBranche extends Equatable {
  final String ligneId;
  final String libelle;
  final String libelleCourt;
  final double max;

  /// Moyenne des % des classés qui ont la branche ; `null` sans aucun.
  final double? moyenneClasse;
  final int? sousLaMoitie;

  /// Moyenne de leurs points, pour l'affichage « Notes ».
  final double? moyennePoints;

  const PalmaresBranche({
    required this.ligneId,
    required this.libelle,
    required this.libelleCourt,
    required this.max,
    this.moyenneClasse,
    this.sousLaMoitie,
    this.moyennePoints,
  });

  @override
  List<Object?> get props => [
    ligneId,
    libelle,
    libelleCourt,
    max,
    moyenneClasse,
    sousLaMoitie,
    moyennePoints,
  ];
}

/// Une case de la grille : le total de l'élève sur **son** maximum (§1 de
/// Résultats par classe). Rien de compté : tout à `null`.
class PalmaresCase extends Equatable {
  final double? total;
  final double? max;
  final double? pourcentage;

  /// Le point or (P12) : le plus grand % de la branche parmi les classés.
  final bool meilleure;

  const PalmaresCase({
    this.total,
    this.max,
    this.pourcentage,
    this.meilleure = false,
  });

  bool get counted => total != null;

  @override
  List<Object?> get props => [total, max, pourcentage, meilleure];
}

/// Une ligne du palmarès. Non classé : ni place, ni total, ni pourcentage.
/// [totaux] : par `ligneId` ; une branche sans note y vaut `null`.
/// [cases] : la même chose avec le maximum et le % de l'élève (v1).
class PalmaresEleve extends Equatable {
  final String studentId;
  final String nom;
  final String? postnom;
  final String prenom;
  final ClassroomMemberGender? genre;
  final Map<String, double?> totaux;
  final Map<String, PalmaresCase> cases;
  final double? total;

  /// La somme des maxima de l'élève : son total s'écrit `343 /440`.
  final double? max;
  final double? pourcentage;
  final int? place;
  final bool exAequo;
  final bool nonClasse;
  final ResultsMention? mention;
  final PalmaresDecision? decision;

  const PalmaresEleve({
    required this.studentId,
    required this.nom,
    required this.prenom,
    required this.totaux,
    this.cases = const {},
    this.postnom,
    this.genre,
    this.total,
    this.max,
    this.pourcentage,
    this.place,
    this.exAequo = false,
    this.nonClasse = false,
    this.mention,
    this.decision,
  });

  PalmaresCase caseOf(String ligneId) =>
      cases[ligneId] ?? PalmaresCase(total: totaux[ligneId]);

  @override
  List<Object?> get props => [
    studentId,
    nom,
    postnom,
    prenom,
    genre,
    totaux,
    cases,
    total,
    max,
    pourcentage,
    place,
    exAequo,
    nonClasse,
    mention,
    decision,
  ];
}
