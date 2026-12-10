import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';

/// Ce que le pointeur survole dans la grille (spec §4.10) : la ligne d'un
/// élève et la colonne d'une branche. Partagé par la partie figée et la
/// partie qui défile, pour qu'une ligne s'éclaire d'un bout à l'autre.
/// Sans souris (tablette), rien n'est jamais survolé.
class PalmaresGridHover extends ChangeNotifier {
  String? _row;
  String? _column;

  String? get row => _row;
  String? get column => _column;

  void enterRow(String id) => _set(id, _column);

  void exitRow(String id) {
    if (_row == id) _set(null, _column);
  }

  void enterColumn(String id) => _set(_row, id);

  void exitColumn(String id) {
    if (_column == id) _set(_row, null);
  }

  void _set(String? row, String? column) {
    if (row == _row && column == _column) return;
    _row = row;
    _column = column;
    notifyListeners();
  }
}

/// Publie le survol de la grille à ses cases.
class PalmaresGridHoverScope extends InheritedNotifier<PalmaresGridHover> {
  const PalmaresGridHoverScope({
    super.key,
    required PalmaresGridHover hover,
    required super.child,
  }) : super(notifier: hover);

  /// Le survol, en s'y abonnant (la case se redessine quand il change).
  static PalmaresGridHover? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<PalmaresGridHoverScope>()
      ?.notifier;

  /// Le survol, sans s'y abonner (pour le signaler seulement).
  static PalmaresGridHover? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PalmaresGridHoverScope>()?.notifier;
}

/// Une ligne de la grille : elle arrive en cascade (au plus 15, rejouée
/// quand le tri change) et signale qu'on la survole. [builder] reçoit
/// `true` tant que le pointeur est sur la ligne, d'un côté ou de l'autre.
class PalmaresGridRowFrame extends StatelessWidget {
  final String studentId;
  final int index;
  final Object? replayKey;
  final Widget Function(bool hovered) builder;

  const PalmaresGridRowFrame({
    super.key,
    required this.studentId,
    required this.index,
    required this.replayKey,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final hover = PalmaresGridHoverScope.of(context);
    return ResultsCascade(
      index: index,
      replayKey: replayKey,
      child: MouseRegion(
        onEnter: (_) => hover?.enterRow(studentId),
        onExit: (_) => hover?.exitRow(studentId),
        child: builder(hover?.row == studentId),
      ),
    );
  }
}

/// La colonne d'une branche : signale qu'on la survole (en-tête ou case).
class PalmaresGridColumnRegion extends StatelessWidget {
  final String ligneId;
  final Widget child;

  const PalmaresGridColumnRegion({
    super.key,
    required this.ligneId,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final hover = PalmaresGridHoverScope.read(context);
    return MouseRegion(
      onEnter: (_) => hover?.enterColumn(ligneId),
      onExit: (_) => hover?.exitColumn(ligneId),
      child: child,
    );
  }
}
