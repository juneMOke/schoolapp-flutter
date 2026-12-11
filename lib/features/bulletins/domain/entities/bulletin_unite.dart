import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';

/// Ce que scelle une case.
enum BulletinUniteKind {
  /// Une étape d'une classe au bulletin par étape (CPL) : « Étape n ».
  etape,

  /// Une période d'un semestre ou d'un trimestre (P1, P2…), dans une classe
  /// au bulletin par période : classée sur la période seule.
  periode,

  /// Le semestre ou le trimestre lui-même, après ses périodes : son examen.
  semestre,
}

/// Où en est une case pour la classe (spec B2).
enum BulletinUniteEtat {
  /// Toutes ses pièces sont émises (ou une partie : clôture à reprendre).
  scellee,

  /// Toutes les notes attendues sont saisies.
  prete,

  /// Des bulletins ont encore une note manquante.
  incomplete,

  /// Pas commencée, ou ses périodes ne sont pas encore scellées : on ne peut
  /// pas la choisir.
  aVenir,
}

/// Une case de l'écran : une étape, une période ou un semestre (trimestre).
/// [numero] compte de 1 dans l'ordre de l'année, à plat.
class BulletinUnite extends Equatable {
  final String id;
  final BulletinUniteKind kind;
  final int numero;

  /// Son rang dans l'année parmi les cases de même nature (n-ième
  /// sous-période, n-ième période) : il fait la clé de Résultats par classe.
  final int rangAnnee;

  /// Le rythme de la classe : `TRIMESTER`, `SEMESTER` ou `ETAPE`.
  final String rythme;

  /// Le nom donné par le serveur (grille ou période), s'il y en a un.
  final String? libelle;

  /// Le nom court de la grille (« P1 »), s'il y en a un.
  final String? code;
  final Scellement scellement;
  final int bulletinsScelles;

  /// La clôture qui tourne sur le serveur pour cette case, s'il y en a une.
  final ClotureEnCours? clotureEnCours;

  /// Voir [PeriodeScolaire.bulletinsIncomplets] : `null` pour une case à
  /// venir ou entièrement scellée.
  final int? bulletinsIncomplets;
  final int? elevesSansNote;

  /// Un semestre (trimestre) dont une période n'est pas encore scellée.
  final bool attendSesPeriodes;

  /// Le jour du scellement, si le serveur le donne.
  final DateTime? scelleLe;

  const BulletinUnite({
    required this.id,
    required this.kind,
    required this.numero,
    this.rangAnnee = 1,
    this.rythme = 'TRIMESTER',
    this.libelle,
    this.code,
    this.scellement = Scellement.aucun,
    this.bulletinsScelles = 0,
    this.clotureEnCours,
    this.bulletinsIncomplets,
    this.elevesSansNote,
    this.attendSesPeriodes = false,
    this.scelleLe,
  });

  /// Une étape du CPL : ses phrases parlent d'« étape n ».
  bool get etape => kind == BulletinUniteKind.etape;

  /// Le semestre (trimestre) : « avec l'examen ».
  bool get examen => kind == BulletinUniteKind.semestre;

  /// Étape ou période : la cible est une sous-période (`sousPeriodeId`).
  bool get sousPeriode => kind != BulletinUniteKind.semestre;

  BulletinCible cibleDe(String classroomId) =>
      BulletinCible(classroomId: classroomId, id: id, etape: sousPeriode);

  /// La clé de la même cible dans Résultats par classe (contrat Bulletins
  /// v1, « Désigner une cible ») : `{RYTHME}:SOUS_PERIODE:{n}` pour la n-ième
  /// sous-période de l'année, `{RYTHME}:PERIODE:{n}` pour la n-ième période.
  String get cibleKey =>
      '$rythme:${sousPeriode ? 'SOUS_PERIODE' : 'PERIODE'}:$rangAnnee';

  BulletinUniteEtat get etat {
    if (scellement.scelle) return BulletinUniteEtat.scellee;
    if (attendSesPeriodes) return BulletinUniteEtat.aVenir;
    final incomplets = bulletinsIncomplets;
    if (incomplets == null) return BulletinUniteEtat.aVenir;
    return incomplets == 0
        ? BulletinUniteEtat.prete
        : BulletinUniteEtat.incomplete;
  }

  /// Les cases des classes, dans l'ordre où elles se clôturent : ses
  /// étapes à plat si elle a le bulletin par étape ; sinon, pour chaque
  /// semestre (trimestre), ses périodes puis lui-même (P1, P2, S1, P3…).
  static List<BulletinUnite> of(List<PeriodeScolaire> periodes) {
    final sorted = [...periodes]..sort((a, b) => a.ordre.compareTo(b.ordre));
    final parEtape = sorted.any((p) => p.unite.parEtape);
    final rythme = parEtape
        ? 'ETAPE'
        : sorted.any((p) => p.decoupage == Decoupage.semestre)
        ? 'SEMESTER'
        : 'TRIMESTER';
    final cases = <BulletinUnite>[];
    var sousRang = 0;
    for (final (i, p) in sorted.indexed) {
      final sous = [...p.sousPeriodes]
        ..sort((a, b) => a.ordre.compareTo(b.ordre));
      for (final s in sous) {
        sousRang++;
        cases.add(
          BulletinUnite(
            id: s.id,
            kind: parEtape
                ? BulletinUniteKind.etape
                : BulletinUniteKind.periode,
            numero: cases.length + 1,
            rangAnnee: sousRang,
            rythme: rythme,
            libelle: s.intitule?.libelle,
            code: s.intitule?.libelleCourt,
            scellement: s.scellement,
            bulletinsScelles: s.bulletinsScelles,
            clotureEnCours: s.clotureEnCours,
            bulletinsIncomplets: s.bulletinsIncomplets,
            elevesSansNote: s.elevesSansNote,
            scelleLe: s.scelleLe,
          ),
        );
      }
      if (parEtape) continue;
      cases.add(
        BulletinUnite(
          id: p.id,
          kind: BulletinUniteKind.semestre,
          numero: cases.length + 1,
          rangAnnee: i + 1,
          rythme: rythme,
          libelle: p.libelle,
          scellement: p.scellement,
          bulletinsScelles: p.bulletinsScelles,
          clotureEnCours: p.clotureEnCours,
          bulletinsIncomplets: p.bulletinsIncomplets,
          elevesSansNote: p.elevesSansNote,
          attendSesPeriodes: sous.any((s) => !s.scellement.scelle),
          scelleLe: p.scelleLe,
        ),
      );
    }
    return cases;
  }

  @override
  List<Object?> get props => [
    id,
    kind,
    numero,
    rangAnnee,
    rythme,
    libelle,
    code,
    scellement,
    bulletinsScelles,
    clotureEnCours,
    bulletinsIncomplets,
    elevesSansNote,
    attendSesPeriodes,
    scelleLe,
  ];
}

/// Ce que l'écran peut clôturer, selon la règle convenue avec le serveur.
extension BulletinUnitesX on List<BulletinUnite> {
  bool get parEtape => isNotEmpty && first.etape;

  /// La prochaine case à clôturer : la première sans pièce. Étapes comme
  /// périodes se clôturent dans l'ordre (422 `STAGE_PREVIOUS_OPEN` sinon) ;
  /// une case partielle compte comme scellée pour l'ordre.
  BulletinUnite? get prochaine =>
      where((u) => !u.scellement.scelle).firstOrNull;

  /// La case que l'on peut sceller, pour la case choisie : une case
  /// partielle se reprend, sinon la prochaine seulement.
  BulletinUnite? aCloturer(String? selectedId) {
    final selected = where((u) => u.id == selectedId).firstOrNull;
    if (selected?.scellement == Scellement.partiel) return selected;
    return prochaine;
  }

  /// La case dont la clôture tourne sur le serveur, s'il y en a une.
  BulletinUnite? get enCours =>
      where((u) => u.clotureEnCours != null).firstOrNull;

  /// On peut choisir une case scellée, la prochaine, ou une case commencée
  /// après elle (pour voir ce qui manque) ; jamais une case à venir.
  bool choisissable(BulletinUnite unite) =>
      unite.id == prochaine?.id || unite.etat != BulletinUniteEtat.aVenir;

  /// À l'ouverture (B6) : la dernière case scellée, pour consulter et
  /// remettre ; sinon la prochaine à sceller ; sinon la première.
  BulletinUnite? get parDefaut =>
      where((u) => u.scellement.scelle).lastOrNull ?? prochaine ?? firstOrNull;
}
