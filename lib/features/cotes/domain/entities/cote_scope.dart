import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';

/// Ce que l'écran montre : une colonne, un groupe (semestre ou trimestre), ou
/// toute l'année. Un filtre local : aucun rechargement.
enum CotePortee { colonne, groupe, annee }

/// [periode] : une étape saisie (son « total épreuves » si la grille a une
/// éval d'étape) ; [evalEtape] : l'éval de l'étape ; [etape] : la moyenne des
/// deux, calculée ; [examen] ; [totalGroupe] : le total d'une période.
enum CoteColumnKind { periode, evalEtape, etape, examen, totalGroupe }

/// La portée et sa cible : l'id de la colonne, celui de la période, ou rien
/// pour l'année.
class CoteScope extends Equatable {
  final CotePortee portee;
  final String? cibleId;

  const CoteScope({required this.portee, this.cibleId});

  @override
  List<Object?> get props => [portee, cibleId];
}

/// Une colonne de la grille. [numero] : son rang dans l'année pour une
/// période (P1…P6 en continu), l'ordre du groupe pour un examen ou un total.
/// [intitule] : le nom donné par la grille, `null` d'un serveur plus ancien ou
/// pour un total.
class CoteColumn extends Equatable {
  final String id;
  final CoteColumnKind kind;
  final String periodeId;
  final int numero;
  final bool locked;

  /// Nombre de sous-périodes du groupe : le maximum d'un total en dépend.
  final int sousPeriodeCount;

  /// Faux quand le groupe n'a pas de colonne d'examen : son total ne compte
  /// alors que ses sous-périodes.
  final bool groupHasExamen;

  final IntituleColonne? intitule;

  /// Pour [CoteColumnKind.evalEtape] et [CoteColumnKind.etape] : l'id de la
  /// colonne « total épreuves » de la même étape.
  final String? sousPeriodeId;

  /// Pour une étape : l'id de son éval, quand la grille en a une.
  final String? evalId;

  /// Les sous-périodes qu'un total de groupe additionne.
  final List<String> sousPeriodeIds;

  const CoteColumn({
    required this.id,
    required this.kind,
    required this.periodeId,
    required this.numero,
    required this.locked,
    required this.sousPeriodeCount,
    this.groupHasExamen = true,
    this.intitule,
    this.sousPeriodeId,
    this.evalId,
    this.sousPeriodeIds = const [],
  });

  bool get isInput =>
      kind != CoteColumnKind.totalGroupe && kind != CoteColumnKind.etape;
  bool get isExamen => kind == CoteColumnKind.examen;
  bool get isEvalEtape => kind == CoteColumnKind.evalEtape;
  bool get isGroupTotal => kind == CoteColumnKind.totalGroupe;

  /// Une colonne calculée, en lecture seule.
  bool get isComputed => !isInput;

  /// La nature au fil d'une colonne saisissable.
  CoteNature get nature => switch (kind) {
    CoteColumnKind.examen => CoteNature.examen,
    CoteColumnKind.evalEtape => CoteNature.evalEtape,
    _ => CoteNature.sousPeriode,
  };

  /// Faux pour l'examen ou l'éval d'étape d'un cours qui n'en a pas, ou
  /// déclaré « sans examen » sur la période, et pour une note sortie du
  /// calcul avec l'arrêt du cours : pas de
  /// cellule, et rien dans les notes attendues ni dans les maxima.
  bool appliesTo(CoteCours cours) => switch (kind) {
    CoteColumnKind.examen => cours.hasExamenIn(periodeId),
    CoteColumnKind.evalEtape =>
      cours.hasEvalEtape && !cours.evalsHorsCalcul.contains(sousPeriodeId),
    CoteColumnKind.periode => !cours.epreuvesHorsCalcul.contains(id),
    CoteColumnKind.etape => !cours.etapeHorsCalcul(sousPeriodeId),
    CoteColumnKind.totalGroupe => true,
  };

  int maxFor(CoteCours cours) => switch (kind) {
    CoteColumnKind.periode || CoteColumnKind.etape => cours.maxJournalier,
    CoteColumnKind.evalEtape => cours.maxEvalSousPeriode,
    CoteColumnKind.examen => cours.maxExamenFor(periodeId),
    CoteColumnKind.totalGroupe =>
      (sousPeriodeCount - sousPeriodeIds.where(cours.etapeHorsCalcul).length) *
              cours.maxJournalier +
          (groupHasExamen ? cours.maxExamenFor(periodeId) : 0),
  };

  @override
  List<Object?> get props => [
    id,
    kind,
    periodeId,
    numero,
    locked,
    sousPeriodeCount,
    groupHasExamen,
    intitule,
    sousPeriodeId,
    evalId,
    sousPeriodeIds,
  ];
}
