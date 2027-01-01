import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_state.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';

/// Les filtres de la liste : « Incomplets » avant le scellement, « Non
/// remis » et « Remis » après (R11).
enum BulletinsFilter { tous, incomplets, nonRemis, remis }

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
  final bool exAequo;

  /// Les cours où il manque une note à ce provisoire.
  final List<String> coursManquants;

  /// Provisoire : notes manquantes (élève incomplet), ou aucune note.
  final int manquantes;
  final bool aucuneNote;

  /// On sait ce qui lui manque : sans préparation lue, un provisoire n'est
  /// dit ni complet ni incomplet.
  final bool verifie;

  const BulletinRow({
    required this.key,
    required this.nom,
    this.studentId,
    this.prenom,
    this.place,
    this.pourcentage,
    this.mention,
    this.bulletin,
    this.exAequo = false,
    this.coursManquants = const [],
    this.manquantes = 0,
    this.aucuneNote = false,
    this.verifie = true,
  });

  bool get scelle => bulletin != null;
  bool get classe => place != null;

  bool get remis => bulletin?.remis ?? false;

  /// « NOM POST-NOM Prénom ».
  String get fullName => [nom, ?prenom].join(' ');

  bool get incomplet => aucuneNote || manquantes > 0;
}

/// Les lignes de la liste, dans l'ordre du palmarès (place, puis les non
/// classés par nom), et ce qu'en garde chaque filtre.
abstract final class BulletinsRows {
  /// La ligne de [key], l'id du bulletin ou celui de l'élève : au scellement,
  /// la clé d'une ligne passe de l'un à l'autre.
  static BulletinRow? find(List<BulletinRow> rows, String? key) => key == null
      ? null
      : rows.where((r) => r.key == key).firstOrNull ??
            rows.where((r) => r.studentId == key).firstOrNull;

  /// Les lignes de la case choisie, scellée ou non.
  static List<BulletinRow> of(
    BulletinsState state,
    BulletinsCibleState cible,
  ) => switch (state.selected?.etat) {
    null => const [],
    BulletinUniteEtat.scellee => scelles(state.bulletins, cible.results),
    _ => provisoires(cible.results, cible.preparation),
  };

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
          exAequo: b.exAequo,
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
        _provisoire(e, preparation),
    ];
    return rows..sort(_byPlace);
  }

  static BulletinRow _provisoire(
    ClassResultsStudent e,
    BulletinsPreparation? preparation,
  ) {
    final p = preparation?.eleve(e.identite.studentId);
    return BulletinRow(
      key: e.identite.studentId,
      studentId: e.identite.studentId,
      nom: e.identite.family.toUpperCase(),
      prenom: e.identite.prenom,
      place: e.nonClasse ? null : e.place,
      pourcentage: e.nonClasse ? null : e.pourcentage,
      mention: e.mention,
      verifie: preparation != null,
      manquantes: p?.cases ?? 0,
      aucuneNote: p?.sansNote ?? false,
      exAequo: e.exAequo,
      coursManquants: [
        for (final id in p?.cours ?? const <String>[])
          ?preparation?.libelleDe(id),
      ],
    );
  }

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
        if (!r.remis) r,
    ],
    BulletinsFilter.remis => [
      for (final r in rows)
        if (r.remis) r,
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
