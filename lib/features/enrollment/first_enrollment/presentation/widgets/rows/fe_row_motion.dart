import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';

/// Le mouvement d'une ligne ou d'une carte de la liste (§6.2) : elle arrive
/// en cascade (M1), s'éclaire de la couleur du geste (M6, M7) et glisse hors
/// de la liste quand elle en sort (Q12).
class FeRowMotion extends StatelessWidget {
  final int index;
  final String enrollmentId;
  final FirstEnrollmentHighlight? highlight;

  /// Une autre question (page, liste, tri, critère) rejoue la cascade, une
  /// relecture non.
  final Object? replayKey;
  final Widget child;

  const FeRowMotion({
    super.key,
    required this.index,
    required this.enrollmentId,
    required this.highlight,
    required this.replayKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final highlight = this.highlight;
    return ResultsCascade.list(
      index: index,
      replayKey: replayKey,
      child: EteeloRowLeave(
        leaving: highlight?.leaving.contains(enrollmentId) ?? false,
        child: EteeloRowFlash(
          color: highlight?.colorOf(enrollmentId),
          trigger: highlight?.generation,
          child: child,
        ),
      ),
    );
  }
}
