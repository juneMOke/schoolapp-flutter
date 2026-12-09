import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';

/// Ce que scelle une case.
enum BulletinUniteKind {
  /// Une étape d'une classe au bulletin par étape (CPL) : « Étape n ».
  etape,

  /// Une période d'un semestre ou d'un trimestre (P1, P2…), dans une classe
  /// au bulletin par période : classée sur la période seule.
  periode,

  /// Le semestre ou le trimestre lui-même, après ses périodes.
  semestre,
}

/// Une case de l'écran : une étape, une période ou un semestre (trimestre).
/// [numero] compte de 1 dans l'ordre de l'année, à plat.
class BulletinUnite extends Equatable {
  final String id;
  final BulletinUniteKind kind;
  final int numero;

  /// Le nom donné par le serveur (grille ou période), s'il y en a un.
  final String? libelle;
  final Scellement scellement;
  final int bulletinsScelles;

  /// La clôture qui tourne sur le serveur pour cette case, s'il y en a une.
  final ClotureEnCours? clotureEnCours;

  const BulletinUnite({
    required this.id,
    required this.kind,
    required this.numero,
    this.libelle,
    this.scellement = Scellement.aucun,
    this.bulletinsScelles = 0,
    this.clotureEnCours,
  });

  /// Une étape du CPL : ses phrases parlent d'« étape n ».
  bool get etape => kind == BulletinUniteKind.etape;

  /// Étape ou période : la cible est une sous-période (`sousPeriodeId`).
  bool get sousPeriode => kind != BulletinUniteKind.semestre;

  BulletinCible cibleDe(String classroomId) =>
      BulletinCible(classroomId: classroomId, id: id, etape: sousPeriode);

  /// Les cases d'une classe, dans l'ordre où elles se clôturent : ses
  /// étapes à plat si elle a le bulletin par étape ; sinon, pour chaque
  /// semestre (trimestre), ses périodes puis lui-même (P1, P2, S1, P3…).
  static List<BulletinUnite> of(List<PeriodeScolaire> periodes) {
    final sorted = [...periodes]..sort((a, b) => a.ordre.compareTo(b.ordre));
    final parEtape = sorted.any((p) => p.unite.parEtape);
    final cases = <BulletinUnite>[];
    for (final p in sorted) {
      final sous = [...p.sousPeriodes]
        ..sort((a, b) => a.ordre.compareTo(b.ordre));
      for (final s in sous) {
        cases.add(
          BulletinUnite(
            id: s.id,
            kind: parEtape
                ? BulletinUniteKind.etape
                : BulletinUniteKind.periode,
            numero: cases.length + 1,
            libelle: s.intitule?.libelle,
            scellement: s.scellement,
            bulletinsScelles: s.bulletinsScelles,
            clotureEnCours: s.clotureEnCours,
          ),
        );
      }
      if (parEtape) continue;
      cases.add(
        BulletinUnite(
          id: p.id,
          kind: BulletinUniteKind.semestre,
          numero: cases.length + 1,
          libelle: p.libelle,
          scellement: p.scellement,
          bulletinsScelles: p.bulletinsScelles,
          clotureEnCours: p.clotureEnCours,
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
    libelle,
    scellement,
    bulletinsScelles,
    clotureEnCours,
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

  /// La case que le bandeau de clôture propose, pour la case choisie : une
  /// case partielle se reprend, sinon la prochaine seulement.
  BulletinUnite? aCloturer(String? selectedId) {
    final selected = where((u) => u.id == selectedId).firstOrNull;
    if (selected?.scellement == Scellement.partiel) return selected;
    return prochaine;
  }

  /// À l'ouverture : la dernière case scellée (les bulletins à imprimer),
  /// sinon la première.
  /// La case dont la clôture tourne sur le serveur, s'il y en a une.
  BulletinUnite? get enCours =>
      where((u) => u.clotureEnCours != null).firstOrNull;

  BulletinUnite? get parDefaut =>
      lastWhere((u) => u.scellement.scelle, orElse: () => first);
}
