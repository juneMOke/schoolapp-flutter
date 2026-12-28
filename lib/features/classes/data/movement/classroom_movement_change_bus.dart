import 'dart:async';

import 'package:school_app_flutter/core/offline/id_change_bus.dart';

/// Ce que le serveur a décidé d'un geste, quand ce n'est pas ce que l'écran
/// montrait : des élèves laissés de côté, ou le lot entier refusé.
class MovementVerdict {
  final String movementId;
  final String schoolLevelId;

  /// Élèves que le serveur a laissés dans une autre classe.
  final int skipped;

  /// Élèves écartés avant l'envoi : leur inscription a été refusée.
  final int enrollmentRefused;

  /// Code du refus du lot entier.
  final String? refusal;

  /// L'école du geste ; `null` : inconnue.
  final String? schoolId;

  const MovementVerdict({
    required this.movementId,
    required this.schoolLevelId,
    this.skipped = 0,
    this.enrollmentRefused = 0,
    this.refusal,
    this.schoolId,
  });
}

/// Annonce les niveaux dont la répartition vient de changer sur ce poste :
/// geste local, accusé, refus, descente du flux.
class ClassroomMovementChangeBus extends IdChangeBus {
  final _verdicts = StreamController<MovementVerdict>.broadcast();

  /// Rendus pendant qu'aucun onglet des classes n'était ouvert : le premier
  /// qui s'ouvre les dit.
  final _unread = <MovementVerdict>[];
  final String? Function() _schoolId;

  ClassroomMovementChangeBus({String? Function()? schoolId})
    : _schoolId = schoolId ?? (() => null);

  Stream<MovementVerdict> get verdicts => Stream.multi((listener) {
    final here = _schoolId();
    final mine = [
      for (final verdict in _unread)
        if (verdict.schoolId == null || verdict.schoolId == here) verdict,
    ];
    _unread.removeWhere(mine.contains);
    mine.forEach(listener.add);
    final live = _verdicts.stream.listen(listener.add, onDone: listener.close);
    listener.onCancel = live.cancel;
  });

  void announce(MovementVerdict verdict) {
    if (_verdicts.isClosed) return;
    _verdicts.hasListener ? _verdicts.add(verdict) : _unread.add(verdict);
  }

  @override
  Future<void> dispose() async {
    await _verdicts.close();
    await super.dispose();
  }
}
