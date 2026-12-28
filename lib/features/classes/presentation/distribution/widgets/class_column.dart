import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_tones.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/level_gestures.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_balance.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_columns.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drag.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drop.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe du niveau : son équilibre, ses élèves, et la zone où en déposer
/// un.
class ClassColumn extends StatelessWidget {
  final BoardLevel level;
  final BoardClass classroom;
  final CycleFamily family;
  final LevelGestures gestures;
  final String query;
  final bool showSuspended;
  final bool draggable;
  final bool busy;

  /// Ouverte depuis un autre onglet : elle se remarque.
  final bool highlighted;

  /// Les élèves qui viennent d'arriver, et l'annonce qui les éclaire.
  final Set<String> moved;
  final int flashId;

  /// Faux pour l'enseignant : il lit ses classes, sans geste ni comparaison
  /// avec celles qu'il ne voit pas.
  final bool complete;

  const ClassColumn({
    super.key,
    required this.level,
    required this.classroom,
    required this.family,
    required this.gestures,
    required this.query,
    required this.showSuspended,
    required this.draggable,
    required this.busy,
    required this.moved,
    required this.flashId,
    this.highlighted = false,
    this.complete = true,
  });

  bool get _single => level.classes.length == 1;

  @override
  Widget build(BuildContext context) => StudentDropZone(
    accepts: (drag) => draggable && !busy && drag.from != classroom.id,
    onDrop: (drag) =>
        gestures.move(drag.student, from: drag.from, to: classroom.id),
    builder: (context, incoming) => _panel(context, incoming?.student),
  );

  Widget _panel(BuildContext context, BoardStudent? incoming) {
    final l10n = AppLocalizations.of(context)!;
    final load = incoming == null
        ? classroom.load
        : classroom.load.plus(incoming.gender);
    final students = _shown();
    return ClassPanel(
      lit: incoming != null || highlighted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClassHead(
            classroom: classroom,
            tone: CycleTone.of(family).color,
            load: load,
            single: _single,
            lit: incoming != null,
            detail: ClassBalance(level: level, load: load, compare: complete),
          ),
          const SizedBox(height: AppSpacing.md),
          ClassSplitBar(load),
          const SizedBox(height: AppSpacing.md),
          if (incoming != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.tight),
              child: EteeloDashedContainer(
                backgroundColor: AppColors.surfaceRaised,
                borderColor: AppColors.orDoux,
                borderRadius: AppRadius.brMd,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  l10n.clsRepDropHere(l10n.clsRepLoad(load)),
                  textAlign: TextAlign.center,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.gestureWarn,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          if (students.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Text(
                query.trim().isEmpty
                    ? l10n.clsRepClassEmpty
                    : l10n.clsRepSearchNone,
                textAlign: TextAlign.center,
                style: AppTypography.finance.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            for (final (i, s) in students.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.tight),
              _student(l10n, s, students),
            ],
        ],
      ),
    );
  }

  /// Les filles, les garçons, les autres ; chaque groupe par ordre
  /// alphabétique.
  List<BoardStudent> _shown() {
    final kept = [
      for (final s in classroom.students)
        if ((showSuspended || !s.isSuspended) &&
            (query.trim().isEmpty || s.matches(query)))
          s,
    ];
    return [
      for (final gender in ClassGender.values)
        ...kept.where((s) => s.gender == gender),
    ];
  }

  Widget _student(
    AppLocalizations l10n,
    BoardStudent s,
    List<BoardStudent> shown,
  ) {
    // Le type de la carte ne dépend pas de l'enregistrement en cours :
    // remontée, elle perdrait le focus du clavier.
    final drags = draggable && !_single;
    final isMoved = moved.contains(s.id);
    final card = EtFlash(
      key: ValueKey(s.id),
      flashId: isMoved ? flashId : null,
      playOnMount: isMoved,
      tone: EtTone.warn,
      delay: Duration.zero,
      duration: AppMotion.treasuryCardGlow,
      borderRadius: AppRadius.brMd,
      child: StudentCard(
        student: s,
        draggable: drags && !s.isSuspended,
        found: query.trim().isNotEmpty,
        actions: [
          if (complete && !_single && !s.isSuspended)
            StudentAction(
              icon: Icons.swap_horiz_rounded,
              ink: CycleTone.of(family).color,
              tooltip: l10n.clsRepTransfer,
              label: l10n.clsRepTransferOf(s.fullName),
              enabled: !busy,
              focusNode: gestures.focus.of(s.id),
              onPressed: () => unawaited(
                gestures.pick(
                  s,
                  from: classroom.id,
                  shown: [
                    for (final other in shown)
                      if (!other.isSuspended) other.id,
                  ],
                ),
              ),
            ),
          if (complete && s.isSuspended)
            StudentAction(
              icon: Icons.person_add_alt_outlined,
              ink: AppColors.gestureOk,
              tooltip: l10n.clsRepReactivate,
              label: l10n.clsRepReactivateOf(s.fullName),
              onPressed: () => unawaited(gestures.reactivate(s, classroom)),
            )
          else if (complete)
            StudentAction(
              icon: Icons.person_remove_outlined,
              ink: AppColors.textSecondary,
              tooltip: l10n.clsRepSuspend,
              label: l10n.clsRepSuspendOf(s.fullName),
              onPressed: () => unawaited(gestures.suspend(s, classroom)),
            ),
        ],
      ),
    );
    return drags
        ? StudentDraggable(
            key: ValueKey(s.id),
            data: StudentDrag(s, classroom.id),
            enabled: !busy && !s.isSuspended,
            child: card,
          )
        : card;
  }
}
