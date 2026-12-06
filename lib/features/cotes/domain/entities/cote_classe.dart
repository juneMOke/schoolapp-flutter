import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

/// Toute l'année d'une classe, telle que la saisie la charge
/// (`GET /academics/cotes`) : le calendrier, l'arbre du barème et les élèves
/// actifs. Les cellules vivent à part ([CoteCellTable]) : elles changent à
/// chaque frappe, pas cette structure.
class CoteClasse extends Equatable {
  final String classroomId;
  final Decoupage decoupage;

  /// Par étape : chaque étape est un groupe à elle seule ([periodes]), sans
  /// semestre ni total de groupe.
  final UniteBulletin unite;
  final List<CotePeriode> periodes;
  final List<CoteRubrique> rubriques;
  final List<CoteEleve> eleves;

  const CoteClasse({
    required this.classroomId,
    required this.decoupage,
    this.unite = UniteBulletin.periode,
    required this.periodes,
    required this.rubriques,
    required this.eleves,
  });

  /// Les cours dans l'ordre du bulletin, sous-rubriques comprises.
  List<CoteCours> get allCours => [
    for (final rubrique in rubriques) ...rubrique.allCours,
  ];

  @override
  List<Object?> get props => [
    classroomId,
    decoupage,
    unite,
    periodes,
    rubriques,
    eleves,
  ];
}

/// Un semestre ou un trimestre. [locked] vaut pour son examen. [examen] dit
/// si la période a une colonne d'examen, et comment la grille la nomme.
class CotePeriode extends Equatable {
  final String id;
  final int ordre;
  final String libelle;
  final bool courant;
  final bool locked;
  final List<CoteSousPeriode> sousPeriodes;
  final ColonneExamen examen;

  const CotePeriode({
    required this.id,
    required this.ordre,
    required this.libelle,
    required this.courant,
    required this.locked,
    required this.sousPeriodes,
    this.examen = const ColonneExamen.inconnue(),
  });

  @override
  List<Object?> get props => [
    id,
    ordre,
    libelle,
    courant,
    locked,
    sousPeriodes,
    examen,
  ];
}

/// [intitule] : le nom que la grille donne à la colonne ; `null` d'un serveur
/// plus ancien, l'écran garde alors le sien. [evaluation] : l'éval de l'étape,
/// quand un cours de la classe en a une ; la colonne de la sous-période devient
/// alors son « total épreuves ».
class CoteSousPeriode extends Equatable {
  final String id;
  final int ordre;
  final bool locked;
  final IntituleColonne? intitule;
  final CoteEvalEtape? evaluation;

  const CoteSousPeriode({
    required this.id,
    required this.ordre,
    required this.locked,
    this.intitule,
    this.evaluation,
  });

  @override
  List<Object?> get props => [id, ordre, locked, intitule, evaluation];
}

/// L'éval d'une étape : une colonne à part, d'id dérivé par le serveur, que le
/// fil porte dans `evalSousPeriodeId`.
class CoteEvalEtape extends Equatable {
  final String id;
  final bool locked;
  final IntituleColonne? intitule;

  const CoteEvalEtape({required this.id, required this.locked, this.intitule});

  @override
  List<Object?> get props => [id, locked, intitule];
}

/// Un nœud de l'arbre du barème. [label] nul sur les grilles plates : le nœud
/// ne s'affiche pas, ses cours oui.
class CoteRubrique extends Equatable {
  final String id;
  final String? label;
  final bool produitSousTotal;
  final List<CoteRubrique> sousRubriques;
  final List<CoteCours> cours;

  const CoteRubrique({
    required this.id,
    this.label,
    this.produitSousTotal = false,
    this.sousRubriques = const [],
    this.cours = const [],
  });

  List<CoteCours> get allCours => [
    ...cours,
    for (final sous in sousRubriques) ...sous.allCours,
  ];

  @override
  List<Object?> get props => [
    id,
    label,
    produitSousTotal,
    sousRubriques,
    cours,
  ];
}

/// Un cours de la classe et son barème. `maxExamen == 0` : pas d'examen.
/// `maxEvalSousPeriode == 0` : pas d'éval d'étape ; sinon le serveur garantit
/// qu'il vaut `maxJournalier`, et l'étape est la moyenne des deux notes.
class CoteCours extends Equatable {
  final String coursId;
  final String branche;
  final int maxJournalier;
  final int maxExamen;
  final int maxEvalSousPeriode;

  const CoteCours({
    required this.coursId,
    required this.branche,
    required this.maxJournalier,
    required this.maxExamen,
    this.maxEvalSousPeriode = 0,
  });

  bool get hasExamen => maxExamen > 0;
  bool get hasEvalEtape => maxEvalSousPeriode > 0;

  @override
  List<Object?> get props => [
    coursId,
    branche,
    maxJournalier,
    maxExamen,
    maxEvalSousPeriode,
  ];
}

class CoteEleve extends Equatable {
  final String studentId;
  final String lastName;
  final String? middleName;
  final String firstName;

  const CoteEleve({
    required this.studentId,
    required this.lastName,
    this.middleName,
    required this.firstName,
  });

  /// « Nom Post-nom Prénom », l'ordre des listes de la classe.
  String get fullName => [
    lastName,
    middleName,
    firstName,
  ].where((part) => part != null && part.trim().isNotEmpty).join(' ');

  @override
  List<Object?> get props => [studentId, lastName, middleName, firstName];
}
