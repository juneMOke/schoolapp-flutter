import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/distribution_plan.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/plan_notice.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/student_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les transferts qui ramènent l'équilibre, à lire avant de les appliquer.
///
/// Elle se ferme avec le calcul : appliqué, ou devenu sans objet.
class RebalancePopin extends StatelessWidget {
  final String levelId;
  final VoidCallback onApply;

  const RebalancePopin({
    super.key,
    required this.levelId,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClassesBoardCubit, ClassesBoardState>(
        buildWhen: (a, b) => a.board?.level(levelId) != b.board?.level(levelId),
        builder: (context, board) =>
            _follow(context, board.board?.level(levelId)),
      );

  Widget _follow(BuildContext context, BoardLevel? level) =>
      BlocConsumer<ClassDistributionCubit, ClassDistributionState>(
        listenWhen: (a, b) => a.plan != null && b.plan == null,
        // Fermée à la main, elle est déjà sortie : ne pas quitter la page.
        listener: (context, _) {
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.of(context).pop();
          }
        },
        // Fermé, le dernier calcul reste peint le temps de la sortie.
        buildWhen: (_, state) => state.plan != null,
        builder: (context, state) {
          final plan = state.plan;
          return plan == null
              ? const SizedBox.shrink()
              : _popin(context, state, plan, level);
        },
      );

  Widget _popin(
    BuildContext context,
    ClassDistributionState state,
    DistributionPlan plan,
    BoardLevel? level,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final count = plan.lines.length;
    void close() => Navigator.of(context).pop();
    return KubaPopin(
      width: AppDimensions.clsRepRebalanceWidth,
      overtitle: l10n.clsRepRebalanceTitle,
      title: count == 0
          ? l10n.clsRepRebalanceNone
          : l10n.clsRepRebalanceCount(count),
      locked: state.isBusy,
      onSubmit: count == 0 ? close : onApply,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (state.planChanged)
            PlanNotice(icon: Icons.sync_rounded, text: l10n.clsRepPlanChanged),
          if (_failureText(l10n, state.planFailure) case final text?)
            PlanNotice(icon: Icons.error_outline_rounded, text: text),
          Text(
            count == 0
                ? l10n.clsRepRebalanceNoneText
                : l10n.clsRepRebalanceText,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (level != null)
            for (final line in plan.lines) _Move(level: level, line: line),
        ],
      ),
      actions: count == 0
          ? [KubaButton(label: l10n.clsRepClose, onPressed: close)]
          : [
              KubaButton(
                label: l10n.clsRepCancel,
                tone: KubaButtonTone.outline,
                onPressed: state.isBusy ? null : close,
              ),
              KubaButton(
                label: l10n.clsRepRebalanceApply(count),
                icon: Icons.check_rounded,
                busy: state.isBusy,
                onPressed: onApply,
              ),
            ],
    );
  }
}

String? _failureText(AppLocalizations l10n, DistributionNotice? notice) =>
    switch (notice) {
      GestureRefused(:final refusal) => l10n.clsRepRefusal(refusal),
      GestureFailed(:final failure) => l10n.clsRepFailure(failure),
      _ => null,
    };

class _Move extends StatelessWidget {
  final BoardLevel level;
  final MovementLine line;

  const _Move({required this.level, required this.line});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = level.find(line.studentId)?.$1;
    final from = level.classroom(line.from), to = level.classroom(line.to);
    if (student == null || from == null || to == null) {
      return const SizedBox.shrink();
    }
    final byLetter = level.lettersTell;
    final letters = AppTypography.labelLarge.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w700,
    );
    return Semantics(
      label: l10n.clsRepRebalanceMove(student.fullName, from.name, to.name),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brMd,
          border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
        ),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            PersonAvatar(
              firstName: student.firstName,
              lastName: student.lastName,
              personId: student.id,
              size: AppDimensions.clsRepAvatar,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StudentName(student),
                  if (!byLetter)
                    Text(
                      l10n.clsRepRebalanceNames(from.name, to.name),
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (student.placement == StudentPlacement.manual)
                    Text(
                      l10n.clsRepByHand,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            GenderMark(student.gender),
            if (byLetter) ...[
              Text(from.letter, style: letters),
              const Icon(
                Icons.arrow_forward_rounded,
                size: AppSpacing.md,
                color: AppColors.textMuted,
              ),
              Text(
                to.letter,
                style: letters.copyWith(color: AppColors.financeInk),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
