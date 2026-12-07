import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';

/// Une case de l'écran : une étape (classe au bulletin par étape) ou une
/// période. [numero] compte de 1 dans l'ordre de l'année, à plat.
class BulletinUnite extends Equatable {
  final String id;
  final bool etape;
  final int numero;

  /// Le nom donné par le serveur (grille ou période), s'il y en a un.
  final String? libelle;
  final Scellement scellement;
  final int bulletinsScelles;

  const BulletinUnite({
    required this.id,
    required this.etape,
    required this.numero,
    this.libelle,
    this.scellement = Scellement.aucun,
    this.bulletinsScelles = 0,
  });

  BulletinCible cibleDe(String classroomId) =>
      BulletinCible(classroomId: classroomId, id: id, etape: etape);

  /// Les cases d'une classe : ses étapes à plat si elle a le bulletin par
  /// étape, sinon ses périodes.
  static List<BulletinUnite> of(List<PeriodeScolaire> periodes) {
    final sorted = [...periodes]..sort((a, b) => a.ordre.compareTo(b.ordre));
    if (!sorted.any((p) => p.unite.parEtape)) {
      return [
        for (final (i, p) in sorted.indexed)
          BulletinUnite(
            id: p.id,
            etape: false,
            numero: i + 1,
            libelle: p.libelle,
            scellement: p.scellement,
            bulletinsScelles: p.bulletinsScelles,
          ),
      ];
    }
    final etapes = [
      for (final p in sorted)
        ...([...p.sousPeriodes]..sort((a, b) => a.ordre.compareTo(b.ordre))),
    ];
    return [
      for (final (i, s) in etapes.indexed)
        BulletinUnite(
          id: s.id,
          etape: true,
          numero: i + 1,
          libelle: s.intitule?.libelle,
          scellement: s.scellement,
          bulletinsScelles: s.bulletinsScelles,
        ),
    ];
  }

  @override
  List<Object?> get props => [
    id,
    etape,
    numero,
    libelle,
    scellement,
    bulletinsScelles,
  ];
}

/// Ce que l'écran peut clôturer, selon la règle convenue avec le serveur.
extension BulletinUnitesX on List<BulletinUnite> {
  bool get parEtape => isNotEmpty && first.etape;

  /// La prochaine étape à clôturer : la première sans pièce. Les étapes se
  /// clôturent dans l'ordre (422 `STAGE_PREVIOUS_OPEN` sinon) ; une étape
  /// partielle compte comme scellée pour l'ordre.
  BulletinUnite? get prochaineEtape =>
      parEtape ? where((u) => !u.scellement.scelle).firstOrNull : null;

  /// La case que le bandeau de clôture propose, pour la case choisie :
  /// - une case partielle se reprend ;
  /// - par étape, la prochaine seulement ;
  /// - par période, toute période sans pièce (aucun ordre imposé en V1).
  BulletinUnite? aCloturer(String? selectedId) {
    final selected = where((u) => u.id == selectedId).firstOrNull;
    if (selected?.scellement == Scellement.partiel) return selected;
    if (parEtape) return prochaineEtape;
    return selected?.scellement == Scellement.aucun ? selected : null;
  }

  /// À l'ouverture : la dernière case scellée (les bulletins à imprimer),
  /// sinon la première.
  BulletinUnite? get parDefaut =>
      lastWhere((u) => u.scellement.scelle, orElse: () => first);
}
