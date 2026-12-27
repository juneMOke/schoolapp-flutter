import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';

/// Où en est une ligne qui quitte « À pointer ».
enum _Departure { leaving, gone, collapsing }

/// Ce que la file d'arrivée montre encore d'un pointage déjà écrit : la ligne
/// balayée par son voile, puis sa place vide. Rien n'attend ce mouvement —
/// le geste est en base avant qu'il commence, et « Annuler » l'interrompt.
///
/// Les places ne se referment que lorsque plus aucune ligne ne part : pointer
/// plusieurs agents d'affilée ne fait pas glisser la liste sous le doigt.
class ArrivalsMotion {
  final _statuses = <String, PresenceStatus>{};
  final _stages = <String, _Departure>{};
  final _landed = <String>{};
  final _gestured = <String>{};
  final _busy = <String>{};

  /// Le statut posé sur une ligne encore affichée ; `null` : ligne normale.
  PresenceStatus? departureOf(String id) => _statuses[id];

  bool isDeparting(String id) => _stages.containsKey(id);

  bool isCollapsing(String id) => _stages[id] == _Departure.collapsing;

  /// La ligne n'est pas encore partie : l'autre panneau l'attend.
  bool isOnItsWay(String id) => _stages[id] == _Departure.leaving;

  /// L'agent vient d'arriver dans l'autre panneau : son fond luit.
  bool hasLanded(String id) => _landed.contains(id);

  /// Exécute un geste de la file ; `false` : abandonné. Un second appui sur le même agent, le temps
  /// que le premier s'écrive, est ignoré.
  Future<void> point(String id, Future<bool> Function() gesture) async {
    if (!_busy.add(id)) return;
    _gestured.add(id);
    try {
      if (!await gesture()) _gestured.remove(id);
    } finally {
      _busy.remove(id);
    }
  }

  /// Suit une relecture. Seul un geste fait ici anime sa ligne ; un pointage
  /// venu d'un autre poste, ou « Tous présents », la retire sans voile.
  void follow(StaffDayRegister register, {required bool reduced}) {
    final now = {for (final row in register.all) row.member.id: row.status};
    for (final id in _stages.keys.toList()) {
      if (!(now[id]?.isMarked ?? false)) _forget(id);
    }
    for (final id in _gestured.toList()) {
      final status = now[id];
      if (status == null || !status.isMarked) continue;
      _gestured.remove(id);
      if (reduced) continue;
      _statuses[id] = status;
      _stages[id] = _Departure.leaving;
    }
  }

  /// La ligne a fini de partir.
  void onGone(String id) {
    if (!_stages.containsKey(id)) return;
    _stages[id] = _Departure.gone;
    _landed.add(id);
    if (_stages.containsValue(_Departure.leaving)) return;
    _stages.updateAll((_, _) => _Departure.collapsing);
  }

  /// Sa place s'est refermée.
  void onCollapsed(String id) {
    if (!isCollapsing(id)) return;
    _stages.remove(id);
    _statuses.remove(id);
  }

  /// Un autre jour, un autre filtre, un autre onglet : rien ne se termine.
  void reset() {
    _statuses.clear();
    _stages.clear();
    _landed.clear();
    _gestured.clear();
  }

  void _forget(String id) {
    _stages.remove(id);
    _statuses.remove(id);
    _landed.remove(id);
  }
}
