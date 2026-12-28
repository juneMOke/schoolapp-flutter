import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un mouvement, en une phrase de l'historique.
class MovementTexts {
  final AppLocalizations l10n;
  final BoardLevel level;
  final Map<String, ClassroomMovement> _byId;

  MovementTexts(this.l10n, this.level, List<ClassroomMovement> movements)
    : _byId = {for (final m in movements) m.id: m};

  String title(ClassroomMovement movement) {
    final lines = _counted(movement);
    return switch (movement.kind) {
      MovementKind.distribution => l10n.clsRepHistoryDistribution(
        lines.length,
        {for (final l in lines) l.to}.length,
      ),
      MovementKind.autoPlacement => l10n.clsRepPlacedAll(lines.length),
      MovementKind.rebalance => l10n.clsRepRebalanced(lines.length),
      MovementKind.placement || MovementKind.transfer => _one(movement),
      MovementKind.undo => switch (_byId[movement.revertsId]) {
        final undone? => l10n.clsRepHistoryUndo(title(undone)),
        null => l10n.clsRepHistoryUndoUnknown,
      },
    };
  }

  /// Ce que le serveur a fait ; la demande entière s'il n'a rien retenu.
  List<MovementLine> _counted(ClassroomMovement movement) {
    final done = movement.effective.toList(growable: false);
    return done.isEmpty ? movement.lines : done;
  }

  String _one(ClassroomMovement movement) {
    final line = movement.lines.firstOrNull;
    final student = line == null ? null : level.find(line.studentId)?.$1;
    final name = student?.fullName ?? l10n.clsRepHistoryStudentGone;
    final to = level.classroom(line?.to)?.name ?? l10n.clsRepHistoryClassGone;
    final gender = student?.gender.name ?? '';
    return movement.kind == MovementKind.placement
        ? l10n.clsRepPlaced(gender, name, to)
        : l10n.clsRepTransferred(gender, name, to);
  }

  /// Une phrase par motif : combien d'élèves, et pourquoi.
  List<String> skipped(ClassroomMovement movement) {
    final reasons = <String, int>{};
    for (final line in movement.lines.where((l) => l.isSkipped)) {
      reasons.update(line.outcome!, (n) => n + 1, ifAbsent: () => 1);
    }
    return [
      for (final MapEntry(key: code, value: n) in reasons.entries)
        l10n.clsRepHistorySkipped(n, l10n.clsRepSkipReason(code)),
    ];
  }
}
