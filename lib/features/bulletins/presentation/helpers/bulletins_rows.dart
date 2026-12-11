import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// Les filtres de la liste : « Incomplets » avant le scellement, « Non
/// remis » et « Remis ou envoyés » après (spec B15).
enum BulletinsFilter { tous, incomplets, nonRemis, remisOuEnvoyes }

/// Une ligne de la liste : un bulletin scellé, ou le bulletin provisoire
/// d'un élève (place et pourcentage de Résultats par classe).
class BulletinRow {
  /// L'id du bulletin s'il est scellé, sinon celui de l'élève.
  final String key;
  final String? studentId;
  final String nom;
  final String? prenom;
  final int? place;
  final double? pourcentage;
  final ResultsMention? mention;
  final BulletinScelle? bulletin;

  /// Provisoire : notes manquantes (élève incomplet), ou aucune note.
  final int manquantes;
  final bool aucuneNote;

  const BulletinRow({
    required this.key,
    required this.nom,
    this.studentId,
    this.prenom,
    this.place,
    this.pourcentage,
    this.mention,
    this.bulletin,
    this.manquantes = 0,
    this.aucuneNote = false,
  });

  bool get scelle => bulletin != null;
  bool get classe => place != null;

  BulletinRemise get remise => bulletin?.remise ?? BulletinRemise.nonRemis;

  bool get incomplet => aucuneNote || manquantes > 0;
}

/// Les lignes de la liste, dans l'ordre du palmarès (place, puis les non
/// classés par nom), et ce qu'en garde chaque filtre.
abstract final class BulletinsRows {
  /// Une case scellée : ses bulletins, mention et prénom pris aux résultats.
  static List<BulletinRow> scelles(
    List<BulletinScelle> bulletins,
    ClassResults? results,
  ) {
    final byId = {
      for (final e in results?.eleves ?? const <ClassResultsStudent>[])
        e.identite.studentId: e,
    };
    final rows = [
      for (final b in bulletins)
        BulletinRow(
          key: b.id,
          studentId: b.studentId,
          nom: [
            b.nom.toUpperCase(),
            b.postNom?.toUpperCase(),
          ].whereType<String>().where((p) => p.isNotEmpty).join(' '),
          prenom: b.prenom,
          place: b.rang,
          pourcentage: b.rang == null ? null : b.pourcentage,
          mention: byId[b.studentId]?.mention,
          bulletin: b,
        ),
    ];
    return rows..sort(_byPlace);
  }

  /// Une case non scellée : les élèves de Résultats par classe, provisoires,
  /// avec ce qui leur manque.
  static List<BulletinRow> provisoires(
    ClassResults? results,
    BulletinsPreparation? preparation,
  ) {
    final rows = [
      for (final e in results?.eleves ?? const <ClassResultsStudent>[])
        _provisoire(e, preparation?.eleve(e.identite.studentId)),
    ];
    return rows..sort(_byPlace);
  }

  static BulletinRow _provisoire(ClassResultsStudent e, PreparationEleve? p) =>
      BulletinRow(
        key: e.identite.studentId,
        studentId: e.identite.studentId,
        nom: e.identite.family.toUpperCase(),
        prenom: e.identite.prenom,
        place: e.nonClasse ? null : e.place,
        pourcentage: e.nonClasse ? null : e.pourcentage,
        mention: e.mention,
        manquantes: p?.cours.length ?? 0,
        aucuneNote: p?.sansNote ?? false,
      );

  static List<BulletinRow> filter(
    List<BulletinRow> rows,
    BulletinsFilter filter,
  ) => switch (filter) {
    BulletinsFilter.tous => rows,
    BulletinsFilter.incomplets => [
      for (final r in rows)
        if (r.incomplet) r,
    ],
    BulletinsFilter.nonRemis => [
      for (final r in rows)
        if (r.remise == BulletinRemise.nonRemis) r,
    ],
    BulletinsFilter.remisOuEnvoyes => [
      for (final r in rows)
        if (r.remise != BulletinRemise.nonRemis) r,
    ],
  };

  static int _byPlace(BulletinRow a, BulletinRow b) {
    final pa = a.place;
    final pb = b.place;
    if (pa != null && pb != null && pa != pb) return pa.compareTo(pb);
    if (pa != null && pb != null) return a.nom.compareTo(b.nom);
    if (pa != null) return -1;
    if (pb != null) return 1;
    return a.nom.compareTo(b.nom);
  }
}
