import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';

/// Un cycle de l'école et ses niveaux, tels que l'assistant les propose.
class LevelGroupOption {
  final SchoolLevelGroup group;
  final List<SchoolLevel> levels;

  const LevelGroupOption({required this.group, required this.levels});
}

/// La classe proposée d'après l'an dernier (R9, contrat §2.3).
class LevelProposal {
  final SchoolLevelGroup group;
  final SchoolLevel level;

  const LevelProposal({required this.group, required this.level});
}

/// La règle de `LevelProgressionResolver.resolve` côté serveur, jouée sur la
/// structure de l'année : niveau suivant dans le cycle (`displayOrder`), sinon
/// premier niveau du cycle suivant. Une année non réussie garde le même niveau.
///
/// `null` quand rien ne se propose : pas de niveau précédent choisi dans la
/// liste de l'école, niveau inconnu de l'année, ou dernier niveau de l'école.
abstract final class LevelProposalResolver {
  static LevelProposal? propose({
    required List<LevelGroupOption> structure,
    required String? previousLevelId,
    required bool? validatedPreviousYear,
  }) {
    if (previousLevelId == null || previousLevelId.isEmpty) return null;
    final groups = [...structure]
      ..sort((a, b) => a.group.displayOrder.compareTo(b.group.displayOrder));
    for (var g = 0; g < groups.length; g++) {
      final levels = _sorted(groups[g].levels);
      final index = levels.indexWhere((l) => l.id == previousLevelId);
      if (index < 0) continue;
      final current = levels[index];
      // Sans réponse sur l'année, on ne devine pas un redoublement.
      if (validatedPreviousYear == false) {
        return LevelProposal(group: groups[g].group, level: current);
      }
      if (validatedPreviousYear == null) return null;
      final next = levels
          .where((l) => l.displayOrder > current.displayOrder)
          .firstOrNull;
      if (next != null) {
        return LevelProposal(group: groups[g].group, level: next);
      }
      final later = groups
          .where(
            (o) =>
                o.group.displayOrder > groups[g].group.displayOrder &&
                o.levels.isNotEmpty,
          )
          .firstOrNull;
      if (later == null) return null;
      return LevelProposal(
        group: later.group,
        level: _sorted(later.levels).first,
      );
    }
    return null;
  }

  static List<SchoolLevel> _sorted(List<SchoolLevel> levels) =>
      [...levels]..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
}
