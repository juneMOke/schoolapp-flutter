import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/direction_touch.dart';
import 'package:school_app_flutter/core/helpers/date_only_json_helper.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academics/data/models/offline/suivi/evaluation_gesture_models.dart';

/// Ligne sqflite `evaluation` — **régime A** (insert-only, uuid client honoré).
///
/// Le FAIT « évaluation » est immuable après création (le serveur applique
/// `ON CONFLICT (id) DO NOTHING`). `evalDate` en epoch ms ; `maxPoints` REAL ;
/// `poids` > 0. Un seul rattachement temporel est renseigné selon le `type` :
/// `sousPeriodeId` (INTERRO/DEVOIR) ou `periodeScolaireId` (EXAMEN).
///
/// Depuis la v219, la fiche et l'annonce changent après la création : un geste
/// en attente est lu ici **par-dessus** les valeurs du serveur, qui restent
/// dans leurs colonnes. [toMap] n'écrit que les valeurs propres de la ligne —
/// ne jamais réécrire une ligne relue de la base.
class EvaluationRow extends Equatable {
  final String id;
  final String coursId;
  final String type;

  /// epoch ms.
  final int evalDate;
  final double maxPoints;
  final int poids;
  final String? sousPeriodeId;
  final String? periodeScolaireId;

  /// Horloge client (epoch ms). Pour le régime A, sert la traçabilité et la
  /// garde de réalignement post-ACK (pas d'arbitrage LWW — le fait est immuable).
  final int updatedAt;

  /// Temps de visibilité serveur (epoch ms). Nul tant que non synchronisé ;
  /// posé au pull / à l'ACK. Non-curseur (le curseur vit dans `sync_meta`).
  final int? serverUpdatedAt;
  final String syncStatus;
  final int? syncedAt;

  /// Couverture de chapitres (intra-agrégat, régime A donc immuable après
  /// création), sérialisée en JSON (`chapitre_ids_json`, défaut `'[]'`).
  final String chapitreIdsJson;

  /// Code du backstop `422` terminal (`PERIOD_CLOSED`/`EXAM_NOT_ALLOWED`/
  /// `MAX_REACHED`) ayant rejeté la création — `null` tant qu'aucun rejet.
  final String? rejectionCode;

  /// Titre calculé par la tablette à la création (« Interrogation 3 —
  /// Proportionnalité ») et stocké tel quel ; nul pour l'historique, qui se
  /// replie sur le nom dérivé.
  final String? titre;

  /// Pas encore annoncée : invisible des parents.
  final bool brouillon;

  /// Heure du serveur, nulle pour un brouillon et pour l'historique.
  final int? annonceLe;

  /// L'évaluation dont celle-ci reprend le sujet dans une autre classe.
  final String? sourceEvaluationId;
  final bool variante;

  /// Une fiche, une annonce attendent leur envoi (lecture seule).
  final bool cadrePending;
  final bool annoncePending;

  /// Dernier refus d'un geste, tant que l'enseignant ne l'a pas lu.
  final String? cadreRejectionCode;
  final String? annonceRejectionCode;

  /// Le dernier geste de la direction, tel que le serveur l'a dit.
  final DirectionTouch? direction;

  const EvaluationRow({
    required this.id,
    required this.coursId,
    required this.type,
    required this.evalDate,
    required this.maxPoints,
    required this.poids,
    this.sousPeriodeId,
    this.periodeScolaireId,
    required this.updatedAt,
    this.serverUpdatedAt,
    this.syncStatus = 'PENDING_SYNC',
    this.syncedAt,
    this.chapitreIdsJson = '[]',
    this.rejectionCode,
    this.titre,
    this.brouillon = false,
    this.annonceLe,
    this.sourceEvaluationId,
    this.variante = false,
    this.cadrePending = false,
    this.annoncePending = false,
    this.cadreRejectionCode,
    this.annonceRejectionCode,
    this.direction,
  });

  static int? _asIntOrNull(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static double? _asDoubleOrNull(Object? v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  /// Encode une liste d'ids de chapitres en JSON (pour [chapitreIdsJson]).
  static String encodeChapitreIds(List<String> ids) => jsonEncode(ids);

  factory EvaluationRow.fromMap(Map<String, Object?> stored) {
    final fiche = EvaluationGestureValues.decode(stored['cadre_pending']);
    final annonce = EvaluationGestureValues.decode(stored['annonce_pending']);
    if (fiche == null && annonce == null) return EvaluationRow._read(stored);
    return EvaluationRow._read(
      {
        ...stored,
        if (fiche != null) ..._ficheColumns(fiche),
        if (annonce != null) 'brouillon': annonce['annoncee'] == true ? 0 : 1,
      },
      cadrePending: fiche != null,
      annoncePending: annonce != null,
    );
  }

  /// La fiche en attente, dans les colonnes qu'elle recouvre.
  static Map<String, Object?> _ficheColumns(Map<String, dynamic> fiche) => {
    'type': fiche['type'],
    'eval_date': _dayMs(fiche['date'] as String),
    'poids': fiche['poids'],
    'sous_periode_id': fiche['sousPeriodeId'],
    'periode_scolaire_id': fiche['periodeScolaireId'],
    'titre': fiche['titre'],
    'chapitre_ids_json': jsonEncode(fiche['chapitreIds'] ?? const []),
  };

  static int _dayMs(String iso) {
    final day = DateOnlyJsonHelper.fromJson(iso);
    return DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch;
  }

  factory EvaluationRow._read(
    Map<String, Object?> map, {
    bool cadrePending = false,
    bool annoncePending = false,
  }) => EvaluationRow(
    id: map['id'] as String,
    coursId: map['cours_id'] as String,
    type: map['type'] as String,
    evalDate: _asIntOrNull(map['eval_date']) ?? 0,
    // Un maximum ajusté par le sujet, pas encore accusé, est celui qui vaut
    // sur la tablette (détail, saisie) ; `max_points` garde celui du serveur.
    maxPoints:
        _asDoubleOrNull(map['sujet_max_points']) ??
        _asDoubleOrNull(map['max_points']) ??
        0,
    poids: _asIntOrNull(map['poids']) ?? 0,
    sousPeriodeId: map['sous_periode_id'] as String?,
    periodeScolaireId: map['periode_scolaire_id'] as String?,
    updatedAt: _asIntOrNull(map['updated_at']) ?? 0,
    serverUpdatedAt: _asIntOrNull(map['server_updated_at']),
    syncStatus: (map['sync_status'] as String?) ?? 'PENDING_SYNC',
    syncedAt: _asIntOrNull(map['synced_at']),
    chapitreIdsJson: (map['chapitre_ids_json'] as String?) ?? '[]',
    rejectionCode: map['rejection_code'] as String?,
    titre: map['titre'] as String?,
    brouillon: _asIntOrNull(map['brouillon']) == 1,
    annonceLe: _asIntOrNull(map['annonce_le']),
    sourceEvaluationId: map['source_evaluation_id'] as String?,
    variante: _asIntOrNull(map['variante']) == 1,
    cadrePending: cadrePending,
    annoncePending: annoncePending,
    cadreRejectionCode: map['cadre_rejection_code'] as String?,
    annonceRejectionCode: map['annonce_rejection_code'] as String?,
    direction: DirectionTouch.of(
      gesture: map['direction_gesture'],
      by: map['direction_by'],
      at: map['direction_at'],
    ),
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'cours_id': coursId,
    'type': type,
    'eval_date': evalDate,
    'max_points': maxPoints,
    'poids': poids,
    'sous_periode_id': sousPeriodeId,
    'periode_scolaire_id': periodeScolaireId,
    'updated_at': updatedAt,
    'server_updated_at': serverUpdatedAt,
    'sync_status': syncStatus,
    'synced_at': syncedAt,
    'chapitre_ids_json': chapitreIdsJson,
    'rejection_code': rejectionCode,
    'titre': titre,
    'brouillon': brouillon ? 1 : 0,
    'annonce_le': annonceLe,
    'source_evaluation_id': sourceEvaluationId,
    'variante': variante ? 1 : 0,
    'direction_gesture': direction?.gesture.apiValue,
    'direction_by': direction?.by,
    'direction_at': direction?.at.toUtc().toIso8601String(),
  };

  SyncState get syncState => SyncState.fromDbValue(syncStatus);

  /// Ids de chapitres couverts, décodés tolérant : JSON illisible ou entrées
  /// non-string → liste vide (jamais de crash sur une ligne mal formée).
  List<String> get chapitreIds {
    try {
      final decoded = jsonDecode(chapitreIdsJson);
      if (decoded is! List) return const [];
      return decoded.whereType<String>().toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  List<Object?> get props => [
    id,
    coursId,
    type,
    evalDate,
    maxPoints,
    poids,
    sousPeriodeId,
    periodeScolaireId,
    updatedAt,
    serverUpdatedAt,
    syncStatus,
    syncedAt,
    chapitreIdsJson,
    rejectionCode,
    titre,
    brouillon,
    annonceLe,
    sourceEvaluationId,
    variante,
    cadrePending,
    annoncePending,
    cadreRejectionCode,
    annonceRejectionCode,
    direction,
  ];
}
