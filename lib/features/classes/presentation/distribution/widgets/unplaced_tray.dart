import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/level_gestures.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_columns.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_card.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_drag.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les inscrits d'après la répartition : à placer un par un, ou d'un geste.
/// Rien ne se place tout seul à l'ouverture.
class UnplacedTray extends StatelessWidget {
  final BoardLevel level;
  final LevelGestures gestures;
  final String query;
  final bool draggable;
  final bool busy;

  const UnplacedTray({
    super.key,
    required this.level,
    required this.gestures,
    required this.query,
    required this.draggable,
    required this.busy,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final single = level.classes.length == 1;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final shown = query.trim().isEmpty
        ? level.unplaced
        : level.unplaced.where((s) => s.matches(query)).toList();
    final head = Row(
      spacing: AppSpacing.md,
      children: [
        Container(
          width: AppDimensions.clsRepLetter,
          height: AppDimensions.clsRepLetter,
          decoration: const BoxDecoration(
            color: AppColors.gestureWarnSoft,
            borderRadius: AppRadius.brMd,
          ),
          child: const Icon(
            Icons.person_add_alt_outlined,
            size: AppSpacing.lg,
            color: AppColors.gestureWarn,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.clsRepTrayTitle(level.unplaced.length),
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                single
                    ? l10n.clsRepTrayTextSingle
                    : draggable
                    ? l10n.clsRepTrayText
                    : l10n.clsRepTrayTextNarrow,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final all = KubaButton(
      label: l10n.clsRepPlaceAll,
      icon: Icons.auto_awesome_outlined,
      height: AppDimensions.minTouchTarget,
      busy: busy,
      onPressed: gestures.placeAll,
    );
    return EteeloDashedContainer(
      backgroundColor: AppColors.gestureWarnSoft.withValues(
        alpha: AppDimensions.clsRepDraggedOpacity,
      ),
      borderColor: AppColors.orDoux,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (narrow) ...[
            head,
            all,
          ] else
            Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(child: head),
                all,
              ],
            ),
          if (shown.isEmpty)
            Text(
              l10n.clsRepSearchNone,
              style: AppTypography.finance.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else
            ClassColumns(
              children: [for (final s in shown) _student(l10n, s, shown)],
            ),
        ],
      ),
    );
  }

  Widget _student(
    AppLocalizations l10n,
    BoardStudent s,
    List<BoardStudent> shown,
  ) {
    void pick() {
      if (busy) return;
      unawaited(
        gestures.pick(s, from: null, shown: [for (final o in shown) o.id]),
      );
    }

    final card = StudentCard(
      key: ValueKey(s.id),
      student: s,
      isNew: true,
      draggable: draggable,
      found: query.trim().isNotEmpty,
      actions: [
        Semantics(
          label: l10n.clsRepPlaceOf(s.fullName),
          button: true,
          excludeSemantics: true,
          enabled: !busy,
          onTap: busy ? null : pick,
          child: KubaButton(
            label: l10n.clsRepPlace,
            icon: Icons.person_add_alt_outlined,
            tone: KubaButtonTone.caution,
            dense: true,
            squared: true,
            height: AppDimensions.clsRepIconButton,
            focusNode: gestures.focus.of(s.id),
            // Éteint, il perdrait le focus.
            onPressed: pick,
          ),
        ),
      ],
    );
    return draggable
        ? StudentDraggable(
            key: ValueKey(s.id),
            data: StudentDrag(s, null),
            enabled: !busy,
            child: card,
          )
        : card;
  }
}
