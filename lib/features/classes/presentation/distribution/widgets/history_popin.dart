import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/movement_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mouvements du niveau, du plus récent au plus ancien, y compris ceux
/// d'un autre poste.
class HistoryPopin extends StatelessWidget {
  final String levelId;

  const HistoryPopin({super.key, required this.levelId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = context.select<ClassesBoardCubit, BoardLevel?>(
      (cubit) => cubit.state.board?.level(levelId),
    );
    return BlocBuilder<LevelMovementsCubit, LevelMovementsState>(
      builder: (context, state) {
        final movements = state.movements;
        final String? note = movements == null
            ? (state.failure == null ? null : l10n.clsRepHistoryError)
            : movements.isEmpty
            ? l10n.clsRepHistoryEmpty
            : null;
        return KubaPopin(
          overtitle: l10n.clsRepHistoryTitle,
          title: l10n.clsRepHistoryHead,
          body: note != null
              ? Text(note, style: AppTypography.bodyMedium)
              : movements == null || level == null
              ? const EteeloSkeletonBox(height: AppDimensions.minTouchTarget)
              : _Timeline(
                  texts: MovementTexts(l10n, level, movements),
                  movements: movements,
                ),
        );
      },
    );
  }
}

class _Timeline extends StatelessWidget {
  final MovementTexts texts;
  final List<ClassroomMovement> movements;

  const _Timeline({required this.texts, required this.movements});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, m) in movements.indexed)
        _Entry(texts: texts, movement: m, last: i == movements.length - 1),
    ],
  );
}

class _Entry extends StatelessWidget {
  final MovementTexts texts;
  final ClassroomMovement movement;
  final bool last;

  const _Entry({
    required this.texts,
    required this.movement,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refused = movement.syncState == RecordSyncState.failed;
    final tone = refused
        ? AppColors.error
        : movement.kind == MovementKind.undo || movement.isReverted
        ? AppColors.gestureNeutral
        : AppColors.gestureOk;
    final name = movement.authorName;
    final author = name == null || name.isEmpty
        ? 'none'
        : l10n.clsRepHistoryAuthor(name, movement.authorRole ?? 'none');
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Column(
            children: [
              const SizedBox(height: AppSpacing.xs),
              Container(
                width: AppDimensions.clsRepTimelineDot,
                height: AppDimensions.clsRepTimelineDot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: tone,
                    width: AppDimensions.finCollectCheckBorder,
                  ),
                ),
              ),
              if (!last)
                const Expanded(
                  child: VerticalDivider(width: 1, color: AppColors.border),
                ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.title(movement),
                    style: AppTypography.finance.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.clsRepHistoryMeta(
                      movementMoment(context, movement.movedAt),
                      author,
                    ),
                    style: muted,
                  ),
                  if (refused)
                    Text(
                      l10n.clsRepHistoryRefused(
                        l10n.clsRepServerRefusal(movement.syncError ?? ''),
                      ),
                      style: muted.copyWith(color: AppColors.error),
                    )
                  else if (movement.syncState == RecordSyncState.pending)
                    Text(l10n.clsRepHistoryPending, style: muted),
                  if (movement.isReverted)
                    Text(l10n.clsRepHistoryReverted, style: muted),
                  for (final line in texts.skipped(movement))
                    Text(
                      line,
                      style: muted.copyWith(color: AppColors.gestureWarn),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
