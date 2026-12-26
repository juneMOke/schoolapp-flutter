import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// Un refus nommé par le serveur (`{code, message}`).
class ResultsRefusal extends Equatable {
  final String code;
  final String? message;

  const ResultsRefusal({required this.code, this.message});

  @override
  List<Object?> get props => [code, message];
}

/// La préparation d'une classe pour la cible à clôturer (R18).
class ResultsClassReadiness extends Equatable {
  final String classroomId;
  final String classe;
  final double? saisiePercent;
  final int coursSansNote;
  final int elevesSansNote;
  final bool prete;
  final bool scellee;

  /// Les nombres du remplissage (v2). [elevesIncomplets] ne compte pas les
  /// élèves sans aucune note, à l'inverse de celui du remplissage.
  final ResultsFillState etat;
  final int notesManquantes;
  final int coursVides;
  final int coursIncomplets;
  final int elevesIncomplets;

  const ResultsClassReadiness({
    required this.classroomId,
    required this.classe,
    this.saisiePercent,
    this.coursSansNote = 0,
    this.elevesSansNote = 0,
    this.prete = false,
    this.scellee = false,
    this.etat = ResultsFillState.unknown,
    this.notesManquantes = 0,
    this.coursVides = 0,
    this.coursIncomplets = 0,
    this.elevesIncomplets = 0,
  });

  @override
  List<Object?> get props => [
    classroomId,
    classe,
    saisiePercent,
    coursSansNote,
    elevesSansNote,
    prete,
    scellee,
    etat,
    notesManquantes,
    coursVides,
    coursIncomplets,
    elevesIncomplets,
  ];
}

/// La dernière cible close, et si on peut la rouvrir.
class ResultsReopenable extends Equatable {
  final String cibleKey;
  final String code;
  final bool possible;
  final ResultsRefusal? refus;

  /// Les bulletins déjà remis aux familles (Bulletins v1, contrat §1.3) :
  /// la réouverture reste permise, la modale le dit.
  final int bulletinsRemis;

  const ResultsReopenable({
    required this.cibleKey,
    required this.code,
    this.possible = false,
    this.refus,
    this.bulletinsRemis = 0,
  });

  @override
  List<Object?> get props => [cibleKey, code, possible, refus, bulletinsRemis];
}

/// Un cours dont personne n'a l'examen, sur la période à clore.
class ResultsMissingExam extends Equatable {
  final String coursId;
  final String libelle;

  /// `null` : le serveur ne sait pas encore la nommer, rien à déclarer d'ici.
  final String? periodeScolaireId;

  const ResultsMissingExam({
    required this.coursId,
    required this.libelle,
    this.periodeScolaireId,
  });

  @override
  List<Object?> get props => [coursId, libelle, periodeScolaireId];
}

/// Une classe que la clôture refuserait : personne n'y a l'examen de ces
/// cours.
class ResultsMissingExams extends Equatable {
  final String classroomId;
  final String classe;
  final List<ResultsMissingExam> cours;

  const ResultsMissingExams({
    required this.classroomId,
    required this.classe,
    this.cours = const [],
  });

  @override
  List<Object?> get props => [classroomId, classe, cours];
}

/// Une ligne du bloc Clôture : un rythme (et son unité) de toute l'école.
class ResultsClosureLine extends Equatable {
  final String? cibleKey;
  final String? code;
  final String? libelle;
  final ResultsRythme rythme;
  final String uniteCloture;
  final List<ResultsCycleRef> cycles;
  final int classesPretes;
  final int classes;
  final double? saisiePercent;
  final int coursSansNote;
  final int elevesSansNote;
  final List<ResultsClassReadiness> classesDetail;
  final bool peutCloturer;
  final ResultsRefusal? refusCloture;

  /// Une clôture d'école qui tourne : l'écran reprend son suivi.
  final String? tacheEnCoursId;
  final ResultsReopenable? rouvrable;

  /// Vide si l'examen n'est pas exigé pour l'école.
  final List<ResultsMissingExams> examensManquants;

  /// Les cours déclarés « sans examen » sur la cible, dans les classes pas
  /// encore scellées : la déclaration s'y annule. Vide d'un serveur plus ancien.
  final List<ResultsMissingExams> examensDispenses;

  const ResultsClosureLine({
    this.cibleKey,
    this.code,
    this.libelle,
    required this.rythme,
    required this.uniteCloture,
    this.cycles = const [],
    this.classesPretes = 0,
    this.classes = 0,
    this.saisiePercent,
    this.coursSansNote = 0,
    this.elevesSansNote = 0,
    this.classesDetail = const [],
    this.peutCloturer = false,
    this.refusCloture,
    this.tacheEnCoursId,
    this.rouvrable,
    this.examensManquants = const [],
    this.examensDispenses = const [],
  });

  /// Toutes les cibles de ce rythme sont closes : rien à préparer.
  bool get allClosed => cibleKey == null;

  /// L'étape n'a commencé dans aucune classe. Sans case attendue, le serveur
  /// la dit remplie à 100 % et toutes les classes prêtes : rien à montrer.
  bool get notStarted =>
      classesDetail.isNotEmpty &&
      classesDetail.every((c) => c.etat == ResultsFillState.upcoming);

  List<ResultsClassReadiness> get lateClasses => [
    for (final c in classesDetail)
      if (!c.prete && !c.scellee) c,
  ];

  /// Les classes que la clôture prendrait : ni scellées, ni refusées faute
  /// d'examen.
  List<ResultsClassReadiness> get closableClasses {
    final refused = {for (final c in examensManquants) c.classroomId};
    return [
      for (final c in classesDetail)
        if (!c.scellee && !refused.contains(c.classroomId)) c,
    ];
  }

  /// Les mêmes nombres que le Remplissage (A3).
  int get coursesToComplete =>
      classesDetail.fold(0, (n, c) => n + c.coursVides + c.coursIncomplets);

  /// Ceux à qui il manque des notes, élèves sans aucune note compris.
  int get incompleteStudents => partialStudents + elevesSansNote;

  /// Ceux à qui il manque des notes sans qu'elles manquent toutes : ils
  /// restent classés, leurs cases vides comptent 0.
  int get partialStudents =>
      classesDetail.fold(0, (n, c) => n + c.elevesIncomplets);

  @override
  List<Object?> get props => [
    cibleKey,
    code,
    libelle,
    rythme,
    uniteCloture,
    cycles,
    classesPretes,
    classes,
    saisiePercent,
    coursSansNote,
    elevesSansNote,
    classesDetail,
    peutCloturer,
    refusCloture,
    tacheEnCoursId,
    rouvrable,
    examensManquants,
    examensDispenses,
  ];
}

enum ResultsClosureGesture { cloture, reouverture }

/// Une ligne d'historique (D14).
class ResultsClosureEvent extends Equatable {
  final ResultsClosureGesture geste;
  final String? cibleKey;
  final String code;
  final List<String> cycles;
  final String? auteur;
  final DateTime? le;
  final String? motif;

  const ResultsClosureEvent({
    required this.geste,
    this.cibleKey,
    required this.code,
    this.cycles = const [],
    this.auteur,
    this.le,
    this.motif,
  });

  @override
  List<Object?> get props => [geste, cibleKey, code, cycles, auteur, le, motif];
}

/// `GET /tableau-de-bord/cloture` : toujours toute l'école.
class ResultsClosureBoard extends Equatable {
  final DateTime? situationAt;
  final List<ResultsClosureLine> lignes;
  final bool toutesCloturees;
  final List<ResultsClosureEvent> historique;

  const ResultsClosureBoard({
    this.situationAt,
    this.lignes = const [],
    this.toutesCloturees = false,
    this.historique = const [],
  });

  ResultsClosureLine? lineOf(String? cibleKey) {
    for (final line in lignes) {
      if (line.cibleKey == cibleKey) return line;
    }
    return null;
  }

  @override
  List<Object?> get props => [situationAt, lignes, toutesCloturees, historique];
}

enum ResultsTaskStatut { enCours, terminee, echouee }

enum ResultsClassOutcome { scellee, dejaScellee, refusee, aFaire }

class ResultsClassResult extends Equatable {
  final String classroomId;
  final String classe;
  final ResultsClassOutcome statut;
  final ResultsRefusal? erreur;

  const ResultsClassResult({
    required this.classroomId,
    required this.classe,
    required this.statut,
    this.erreur,
  });

  @override
  List<Object?> get props => [classroomId, classe, statut, erreur];
}

/// La tâche d'école de §4.3, suivie au rythme de `Retry-After`.
class ResultsClosureTask extends Equatable {
  final String id;
  final String? cibleKey;
  final ResultsTaskStatut statut;
  final int classes;
  final int faites;
  final int scellees;
  final int dejaScellees;
  final int refusees;
  final List<ResultsClassResult> resultats;
  final ResultsRefusal? erreur;

  /// Le délai avant la prochaine lecture (`Retry-After`).
  final Duration relance;

  const ResultsClosureTask({
    required this.id,
    this.cibleKey,
    required this.statut,
    this.classes = 0,
    this.faites = 0,
    this.scellees = 0,
    this.dejaScellees = 0,
    this.refusees = 0,
    this.resultats = const [],
    this.erreur,
    this.relance = const Duration(seconds: 2),
  });

  List<ResultsClassResult> get refused => [
    for (final r in resultats)
      if (r.statut == ResultsClassOutcome.refusee) r,
  ];

  @override
  List<Object?> get props => [
    id,
    cibleKey,
    statut,
    classes,
    faites,
    scellees,
    dejaScellees,
    refusees,
    resultats,
    erreur,
    relance,
  ];
}
