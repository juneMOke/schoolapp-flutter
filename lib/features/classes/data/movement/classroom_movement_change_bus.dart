import 'dart:async';

import 'package:school_app_flutter/core/offline/id_change_bus.dart';

/// Ce que le serveur a décidé d'un geste, quand ce n'est pas ce que l'écran
/// montrait : des élèves laissés de côté, ou le lot entier refusé.
class MovementVerdict {
  final String movementId;
  final String schoolLevelId;

  /// Élèves que le serveur a laissés dans une autre classe.
  final int skipped;

  /// Code du refus du lot entier.
  final String? refusal;

  const MovementVerdict({
    required this.movementId,
    required this.schoolLevelId,
    this.skipped = 0,
    this.refusal,
  });
}

/// Annonce les niveaux dont la répartition vient de changer sur ce poste :
/// geste local, accusé, refus, descente du flux.
class ClassroomMovementChangeBus extends IdChangeBus {
  final _verdicts = StreamController<MovementVerdict>.broadcast();

  Stream<MovementVerdict> get verdicts => _verdicts.stream;

  void announce(MovementVerdict verdict) {
    if (!_verdicts.isClosed) _verdicts.add(verdict);
  }

  @override
  Future<void> dispose() async {
    await _verdicts.close();
    await super.dispose();
  }
}
