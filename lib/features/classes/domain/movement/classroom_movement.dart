import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// Ce qu'un geste de répartition a fait.
enum MovementKind {
  /// Répartir un niveau : première répartition.
  distribution('DISTRIBUTION'),

  /// Placer automatiquement les nouveaux inscrits.
  autoPlacement('AUTO_PLACEMENT'),

  /// Placer un élève à la main.
  placement('PLACEMENT'),

  /// Déplacer un élève d'une classe à une autre.
  transfer('TRANSFER'),

  /// Appliquer un rééquilibrage.
  rebalance('REBALANCE'),

  /// Annuler un mouvement.
  undo('UNDO');

  const MovementKind(this.wire);

  final String wire;

  static MovementKind? fromWire(String? value) {
    for (final kind in values) {
      if (kind.wire == value) return kind;
    }
    return null;
  }

  /// Le `placement` que le serveur posera sur l'appartenance ; l'annulation
  /// rend à l'élève ce qu'il était, que la tablette ne connaît pas.
  StudentPlacement? get placementOf => switch (this) {
    MovementKind.distribution => StudentPlacement.distribution,
    MovementKind.autoPlacement => StudentPlacement.autoPlacement,
    MovementKind.placement || MovementKind.transfer => StudentPlacement.manual,
    MovementKind.rebalance => StudentPlacement.rebalance,
    MovementKind.undo => null,
  };
}

/// Comment un élève est arrivé dans sa classe.
enum StudentPlacement {
  distribution('DISTRIBUTION'),

  /// « Nouvel inscrit ».
  autoPlacement('AUTO_PLACEMENT'),

  /// « Placé à la main ».
  manual('MANUAL'),
  rebalance('REBALANCE');

  const StudentPlacement(this.wire);

  final String wire;

  static StudentPlacement? fromWire(String? value) {
    for (final placement in values) {
      if (placement.wire == value) return placement;
    }
    return null;
  }
}

/// Un élève d'un mouvement. [from] nul : il n'avait pas de classe ; [to] nul :
/// l'annulation le rend sans classe.
class MovementLine extends Equatable {
  static const applied = 'APPLIED';

  /// Écartée sur ce poste, avant l'envoi : l'inscription de l'élève a été
  /// refusée. Le serveur ne connaît pas ce motif.
  static const enrollmentRefused = 'ENROLLMENT_REFUSED';

  final String studentId;
  final String? from;
  final String? to;

  /// `APPLIED`, la raison d'une ligne passée, ou nul tant qu'on ne sait pas.
  final String? outcome;

  const MovementLine({
    required this.studentId,
    this.from,
    this.to,
    this.outcome,
  });

  bool get isSkipped => outcome != null && outcome != applied;

  @override
  List<Object?> get props => [studentId, from, to, outcome];
}

/// Une entrée de l'historique d'un niveau.
class ClassroomMovement extends Equatable {
  final String id;
  final String academicYearId;
  final String schoolLevelId;
  final MovementKind kind;
  final String? revertsId;
  final DateTime movedAt;
  final String? authorId;
  final String? authorName;
  final String? authorRole;
  final List<MovementLine> lines;
  final RecordSyncState syncState;

  /// Code du refus, si le serveur a refusé le lot entier.
  final String? syncError;

  /// Un autre mouvement l'a déjà annulé.
  final bool isReverted;

  /// Un transfert fait avant la v2, repris par le serveur dans l'historique : il
  /// s'y lit, mais ne s'annule pas.
  bool get isImported =>
      kind == MovementKind.transfer &&
      syncState == RecordSyncState.synced &&
      authorRole == null;

  const ClassroomMovement({
    required this.id,
    required this.academicYearId,
    required this.schoolLevelId,
    required this.kind,
    required this.movedAt,
    required this.lines,
    this.revertsId,
    this.authorId,
    this.authorName,
    this.authorRole,
    this.syncState = RecordSyncState.synced,
    this.syncError,
    this.isReverted = false,
  });

  /// Les élèves dont la classe a vraiment changé.
  Iterable<MovementLine> get effective => lines.where((l) => !l.isSkipped);

  @override
  List<Object?> get props => [
    id,
    academicYearId,
    schoolLevelId,
    kind,
    revertsId,
    movedAt,
    authorId,
    authorName,
    authorRole,
    lines,
    syncState,
    syncError,
    isReverted,
  ];
}
