import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';

export 'package:school_app_flutter/core/components/results/results_mention.dart'
    show ResultsMention;
export 'package:school_app_flutter/core/components/results/results_motif.dart';

/// La mention d'un élève classé (D3), envoyée en code par le serveur ; le
/// libellé est un texte de la tablette.
/// La place de la classe parmi les classes de son niveau (rang compétition).
class ClassResultsLevelPlace extends Equatable {
  final int place;
  final bool exAequo;
  final int classes;
  final double? moyenneNiveau;

  const ClassResultsLevelPlace({
    required this.place,
    this.exAequo = false,
    required this.classes,
    this.moyenneNiveau,
  });

  @override
  List<Object?> get props => [place, exAequo, classes, moyenneNiveau];
}

/// L'identité d'un élève, affichée « NOM POST-NOM Prénom ».
class ClassResultsIdentity extends Equatable {
  final String studentId;
  final String nom;
  final String? postnom;
  final String? prenom;
  final ClassroomMemberGender? genre;

  const ClassResultsIdentity({
    required this.studentId,
    required this.nom,
    this.postnom,
    this.prenom,
    this.genre,
  });

  /// « NOM POST-NOM », la première ligne d'une ligne du classement.
  String get family => [nom, postnom].whereType<String>().join(' ');

  String get fullName => [family, prenom].whereType<String>().join(' ');

  @override
  List<Object?> get props => [studentId, nom, postnom, prenom, genre];
}

/// L'en-tête commun à la classe (§3) et à la fiche (§4).
class ClassResultsHeader extends Equatable {
  final String anneeScolaire;
  final String? academicYearId;
  final String classroomId;
  final String classe;
  final String? levelId;
  final String? niveau;
  final String? cycleId;
  final String? cycle;
  final ResultsRythme rythme;
  final String cibleKey;
  final String? cibleCode;
  final String cibleLibelle;
  final ResultsStatut cibleStatut;
  final bool provisoire;
  final List<ResultsMotif> motifs;
  final List<ResultsCibleOption> ciblesOffertes;
  final bool vide;
  final int seuil;
  final int effectif;
  final int elevesClasses;
  final double? moyenne;
  final double? tauxReussite;
  final int reussites;
  final int echecs;
  final ClassResultsLevelPlace? placeNiveau;
  final ResultsComparison? comparaison;
  final String? aujourdhui;
  final DateTime? situationAt;

  const ClassResultsHeader({
    required this.anneeScolaire,
    this.academicYearId,
    required this.classroomId,
    required this.classe,
    this.levelId,
    this.niveau,
    this.cycleId,
    this.cycle,
    required this.rythme,
    required this.cibleKey,
    this.cibleCode,
    required this.cibleLibelle,
    required this.cibleStatut,
    this.provisoire = false,
    this.motifs = const [],
    this.ciblesOffertes = const [],
    this.vide = false,
    this.seuil = ResultsHeader.defaultSeuil,
    this.effectif = 0,
    this.elevesClasses = 0,
    this.moyenne,
    this.tauxReussite,
    this.reussites = 0,
    this.echecs = 0,
    this.placeNiveau,
    this.comparaison,
    this.aujourdhui,
    this.situationAt,
  });

  int get nonClasses => effectif - elevesClasses;

  /// Les motifs qui rendent la cible provisoire (sans l'avis informatif).
  List<ResultsMotif> get blocking => [
    for (final m in motifs)
      if (!m.informative) m,
  ];

  ResultsMotif? get unreturnedExam {
    for (final m in motifs) {
      if (m.informative) return m;
    }
    return null;
  }

  ResultsCibleOption? option(String? key) {
    for (final option in ciblesOffertes) {
      if (option.cibleKey == key) return option;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    anneeScolaire,
    academicYearId,
    classroomId,
    classe,
    levelId,
    niveau,
    cycleId,
    cycle,
    rythme,
    cibleKey,
    cibleCode,
    cibleLibelle,
    cibleStatut,
    provisoire,
    motifs,
    ciblesOffertes,
    vide,
    seuil,
    effectif,
    elevesClasses,
    moyenne,
    tauxReussite,
    reussites,
    echecs,
    placeNiveau,
    comparaison,
    aujourdhui,
    situationAt,
  ];
}
