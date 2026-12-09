import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';

/// La portée d'un palmarès : l'année, une période, ou une étape.
enum PalmaresPortee {
  annee('ANNEE'),
  periode('PERIODE'),
  sousPeriode('SOUS_PERIODE');

  final String wire;

  const PalmaresPortee(this.wire);

  static PalmaresPortee? tryParse(String? value) =>
      values.where((p) => p.name == value).firstOrNull;
}

/// Ce que l'écran et le PDF demandent : les mêmes paramètres, toujours.
class PalmaresQuery extends Equatable {
  final String classroomId;
  final PalmaresPortee portee;

  /// La période ou l'étape ; `null` pour l'année.
  final String? id;

  /// La cible du tableau de bord (clé opaque, §5.3 du contrat) : posée, elle
  /// remplace portée et id — le serveur refuse les deux ensemble.
  final String? cibleKey;

  const PalmaresQuery({
    required this.classroomId,
    this.portee = PalmaresPortee.annee,
    this.id,
    this.cibleKey,
  });

  Map<String, dynamic> toQuery() => cibleKey != null
      ? {'classroomId': classroomId, 'cibleKey': cibleKey}
      : {
          'classroomId': classroomId,
          'portee': portee.wire,
          if (portee != PalmaresPortee.annee && id != null) 'id': id,
        };

  @override
  List<Object?> get props => [classroomId, portee, id, cibleKey];
}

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

class PalmaresEntete extends Equatable {
  final String classe;
  final String? titulaire;
  final String anneeScolaire;
  final String porteeLibelle;
  final int effectif;
  final int classes;

  const PalmaresEntete({
    required this.classe,
    required this.anneeScolaire,
    required this.porteeLibelle,
    required this.effectif,
    required this.classes,
    this.titulaire,
  });

  @override
  List<Object?> get props => [
    classe,
    titulaire,
    anneeScolaire,
    porteeLibelle,
    effectif,
    classes,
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

class PalmaresBranche extends Equatable {
  final String ligneId;
  final String libelle;
  final String libelleCourt;
  final double max;

  const PalmaresBranche({
    required this.ligneId,
    required this.libelle,
    required this.libelleCourt,
    required this.max,
  });

  @override
  List<Object?> get props => [ligneId, libelle, libelleCourt, max];
}

/// Une ligne du palmarès. Non classé : ni place, ni total, ni pourcentage.
/// [totaux] : par `ligneId` ; une branche sans note y vaut `null`.
class PalmaresEleve extends Equatable {
  final String studentId;
  final String nom;
  final String? postnom;
  final String prenom;
  final ClassroomMemberGender? genre;
  final Map<String, double?> totaux;
  final double? total;
  final double? pourcentage;
  final int? place;
  final bool exAequo;
  final bool nonClasse;

  const PalmaresEleve({
    required this.studentId,
    required this.nom,
    required this.prenom,
    required this.totaux,
    this.postnom,
    this.genre,
    this.total,
    this.pourcentage,
    this.place,
    this.exAequo = false,
    this.nonClasse = false,
  });

  @override
  List<Object?> get props => [
    studentId,
    nom,
    postnom,
    prenom,
    genre,
    totaux,
    total,
    pourcentage,
    place,
    exAequo,
    nonClasse,
  ];
}
