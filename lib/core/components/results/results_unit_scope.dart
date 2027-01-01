import 'package:flutter/widgets.dart';

/// Le mot de l'unité de l'année : une école en étapes (CPL) ne lit jamais
/// « période ». Posé par chaque page Résultats, lu par ses textes ; sans lui,
/// ou en rythmes mixtes, c'est « période ».
class ResultsUnitScope extends InheritedWidget {
  final bool stages;

  const ResultsUnitScope({
    super.key,
    required this.stages,
    required super.child,
  });

  /// Une fenêtre s'ouvre hors de la page : elle emporte le mot avec elle.
  static Widget carry(BuildContext context, Widget child) =>
      ResultsUnitScope(stages: stagesOf(context), child: child);

  static bool stagesOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ResultsUnitScope>()?.stages ??
      false;

  /// La valeur du `select` des textes.
  static String of(BuildContext context) => word(stages: stagesOf(context));

  static String word({required bool stages}) => stages ? 'etape' : 'periode';

  @override
  bool updateShouldNotify(ResultsUnitScope old) => old.stages != stages;
}
