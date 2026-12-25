import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';

/// La première classe de [origin] : celle d'un niveau, d'un cycle, sinon de
/// l'école. Un périmètre inconnu retombe sur la première classe.
String? palmaresFirstClassroom(
  ResultsScopeCatalog catalog,
  ResultsQuestion? origin,
) {
  final id = origin?.scopeId;
  final levels = switch (origin?.scope) {
    ResultsScope.level => {id},
    ResultsScope.cycle => {
      for (final level in catalog.levels)
        if (level.parentId == id) level.id,
    },
    _ => const <String?>{},
  };
  final inScope = catalog.classrooms.where(
    (room) => levels.contains(room.parentId),
  );
  return (catalog.firstClassroom(inScope) ?? catalog.firstClassroom())?.id;
}
