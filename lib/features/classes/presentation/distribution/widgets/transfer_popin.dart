import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_balancer.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/distribution_plan.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Choisir la classe d'un élève. Rend l'identifiant de la classe choisie.
///
/// Les effectifs suivent la lecture : l'effet annoncé est celui du moment.
class TransferPopin extends StatelessWidget {
  final String levelId;
  final String studentId;

  /// Sa classe ; nulle : il est à placer.
  final String? from;

  const TransferPopin({
    super.key,
    required this.levelId,
    required this.studentId,
    required this.from,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ClassesBoardCubit, ClassesBoardState>(
      buildWhen: (a, b) => a.board != b.board,
      builder: (context, state) {
        final level = state.board?.level(levelId);
        final found = level?.find(studentId);
        final student = found?.$1;
        // Il a bougé pendant que la fenêtre était ouverte.
        final gone = level == null || student == null || found!.$2?.id != from;
        return KubaPopin(
          overtitle: from == null
              ? l10n.clsRepPlaceTitle
              : l10n.clsRepTransferTitle,
          title: student?.fullName ?? l10n.clsRepHistoryStudentGone,
          body: gone
              ? Text(l10n.clsRepStudentMoved, style: AppTypography.bodyMedium)
              : _Choices(level: level, student: student, current: found.$2),
        );
      },
    );
  }
}

class _Choices extends StatelessWidget {
  final BoardLevel level;
  final BoardStudent student;
  final BoardClass? current;

  const _Choices({
    required this.level,
    required this.student,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recommended = ClassBalancer.recommend(
      DistributionPlan.loadsOf(level),
      student.gender,
      except: current?.id,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          switch (current) {
            final c? => l10n.clsRepTransferIn(c.name),
            null => l10n.clsRepPlaceIn,
          },
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        for (final c in level.classes)
          if (c.id != current?.id)
            _Choice(
              classroom: c,
              after: c.load.plus(student.gender),
              // Une seule classe : rien à recommander.
              recommended: c.id == recommended && level.classes.length > 1,
            ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  final BoardClass classroom;
  final ClassLoad after;
  final bool recommended;

  const _Choice({
    required this.classroom,
    required this.after,
    required this.recommended,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final before = l10n.clsRepLoad(classroom.load);
    final then = l10n.clsRepLoad(after);
    final figures = AppTypography.labelMedium;
    return Semantics(
      button: true,
      label: l10n.clsRepChoiceSemantics(
        classroom.name,
        before,
        then,
        recommended ? 'yes' : 'no',
      ),
      excludeSemantics: true,
      onTap: () => Navigator.of(context).pop(classroom.id),
      child: Material(
        color: recommended ? AppColors.gestureOkSoft : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: recommended ? AppColors.gestureOk : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).pop(classroom.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                ClassLetter(
                  letter: classroom.letter,
                  color: recommended
                      ? AppColors.gestureOk
                      : AppColors.bleuArdoise,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.tight,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            classroom.name,
                            style: AppTypography.finance.copyWith(
                              color: AppColors.financeInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (recommended)
                            TonedPill(
                              text: l10n.clsRepRecommended,
                              ink: AppColors.gestureOk,
                              fill: AppColors.surfaceRaised,
                            ),
                        ],
                      ),
                      ClassSplitBar(after, height: AppDimensions.clsRepBarThin),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      before,
                      style: figures.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(
                      l10n.clsRepAfterMove(then),
                      style: figures.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
