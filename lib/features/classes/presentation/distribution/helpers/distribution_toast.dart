import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_author.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dit [notice] une fois ; [board] sert à nommer l'élève, la classe et le
/// niveau.
void showDistributionNotice(
  BuildContext context,
  DistributionNotice notice,
  ClassesBoard? board,
) {
  final l10n = AppLocalizations.of(context)!;
  String levelName(String id) =>
      board?.level(id)?.name ?? l10n.clsRepLevelUnknown;
  switch (notice) {
    case GestureDone():
      final cubit = context.read<ClassDistributionCubit>();
      final author = distributionAuthor(context);
      _toast(
        context,
        _doneText(l10n, notice, board?.level(notice.levelId)),
        onUndo: () => unawaited(cubit.undo(notice.movementId, author: author)),
      );
    case GestureUndone(:final restored, :final kept):
      _toast(
        context,
        [
          l10n.clsRepUndone(restored),
          if (kept > 0) l10n.clsRepUndoneKept(kept),
        ].join('\n'),
      );
    case GestureRefused(:final refusal):
      AppSnackBar.showWarning(context, l10n.clsRepRefusal(refusal));
    case GestureFailed(:final failure):
      AppSnackBar.showError(context, l10n.clsRepFailure(failure));
    case PlanChanged(:final closed):
      // Refait, il se dit au-dessus du calcul.
      if (closed) AppSnackBar.showWarning(context, l10n.clsRepPlanClosed);
    case StudentMovedAway():
      AppSnackBar.showWarning(context, l10n.clsRepStudentMoved);
    case StudentSuspended():
      AppSnackBar.showWarning(context, l10n.clsRepTransferSuspended);
    case ServerVerdict(:final levelId, :final skipped, :final refusal):
      AppSnackBar.showWarning(
        context,
        refusal != null
            ? l10n.clsRepVerdictRefused(
                levelName(levelId),
                l10n.clsRepServerRefusal(refusal),
              )
            : l10n.clsRepVerdictSkipped(levelName(levelId), skipped),
      );
  }
}

String _doneText(AppLocalizations l10n, GestureDone done, BoardLevel? level) {
  final student = done.studentId == null ? null : level?.find(done.studentId!);
  final name = student?.$1.fullName ?? l10n.clsRepHistoryStudentGone;
  final gender = student?.$1.gender.name ?? '';
  final to =
      level?.classroom(done.classroomId)?.name ?? l10n.clsRepHistoryClassGone;
  return switch (done.kind) {
    MovementKind.distribution => l10n.clsRepApplied(
      done.count,
      done.classCount,
    ),
    MovementKind.autoPlacement => l10n.clsRepPlacedAll(done.count),
    MovementKind.rebalance => l10n.clsRepRebalanced(done.count),
    MovementKind.placement => l10n.clsRepPlaced(gender, name, to),
    MovementKind.transfer => l10n.clsRepTransferred(gender, name, to),
    MovementKind.undo => l10n.clsRepUndone(done.count),
  };
}

void _toast(BuildContext context, String text, {VoidCallback? onUndo}) {
  final screen = MediaQuery.sizeOf(context).width - 2 * AppSpacing.lg;
  ScaffoldMessenger.of(context)
    // « Annuler » reste toujours sur le dernier geste.
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: screen.clamp(0.0, AppDimensions.clsRepToastWidth),
        duration: AppSnackBar.undoDuration,
        persist: false,
        backgroundColor: AppColors.financeInk,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brCard),
        content: Semantics(
          liveRegion: true,
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                size: AppSpacing.sectionGap,
                color: AppColors.finDashTileCdf,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  text,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: AppLocalizations.of(context)!.clsRepUndo,
                textColor: AppColors.orDoux,
                onPressed: onUndo,
              ),
      ),
    );
}
