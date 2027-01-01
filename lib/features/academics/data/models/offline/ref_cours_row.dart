import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';

/// Ligne sqflite `ref_cours` — le cours au sens back : une **ligne de barème
/// enseignée dans UNE classe** (clé serveur `(classroom_id, ligne_bareme_id)`).
/// **Référence pure, lecture seule** (peuplée par le pull, par classe).
/// `classroomId` donne le roster (via `ref_classroom_members`, module Classe) ;
/// `ligneBaremeId` est le pont vers le poste de bulletin (calcul serveur).
class RefCoursRow extends Equatable {
  final String id;

  /// Compte propriétaire de la ligne (partition tablette partagée, cf.
  /// `core/offline/owner_scope.dart`), posé par le client au pull.
  final String ownerUid;

  final String classroomId;
  final String ligneBaremeId;
  final String? teacherId;

  /// Les périodes scolaires où la direction a déclaré le cours « sans examen ».
  final Set<String> sansExamen;

  /// L'instant (ISO) où la direction a arrêté le cours ; nul : il se donne.
  final String? arreteLe;
  final int? serverUpdatedAt;
  final int syncedAt;

  const RefCoursRow({
    required this.id,
    this.ownerUid = kUnscopedOwnerUid,
    required this.classroomId,
    required this.ligneBaremeId,
    this.teacherId,
    this.sansExamen = const {},
    this.arreteLe,
    this.serverUpdatedAt,
    required this.syncedAt,
  });

  static int? _asIntOrNull(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  factory RefCoursRow.fromMap(Map<String, Object?> map) => RefCoursRow(
    id: map['id'] as String,
    ownerUid: (map['owner_uid'] as String?) ?? kUnscopedOwnerUid,
    classroomId: map['classroom_id'] as String,
    ligneBaremeId: map['ligne_bareme_id'] as String,
    teacherId: map['teacher_id'] as String?,
    sansExamen: {
      for (final id in ((map['sans_examen'] as String?) ?? '').split(','))
        if (id.isNotEmpty) id,
    },
    arreteLe: map['arrete_le'] as String?,
    serverUpdatedAt: _asIntOrNull(map['server_updated_at']),
    syncedAt: _asIntOrNull(map['synced_at']) ?? 0,
  );

  Map<String, Object?> toMap() => <String, Object?>{
    'id': id,
    'owner_uid': ownerUid,
    'classroom_id': classroomId,
    'ligne_bareme_id': ligneBaremeId,
    'teacher_id': teacherId,
    'sans_examen': sansExamen.isEmpty ? null : sansExamen.join(','),
    'arrete_le': arreteLe,
    'server_updated_at': serverUpdatedAt,
    'synced_at': syncedAt,
  };

  @override
  List<Object?> get props => [
    id,
    ownerUid,
    classroomId,
    ligneBaremeId,
    teacherId,
    sansExamen,
    arreteLe,
    serverUpdatedAt,
    syncedAt,
  ];
}
