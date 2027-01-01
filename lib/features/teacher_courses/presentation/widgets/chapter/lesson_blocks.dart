import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_resize.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/lesson_block_visual.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/fraction_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un bloc en lecture, sauf un titre : il ouvre une section. [exercise] : le
/// rang de l'exercice dans la leçon.
class LessonBlockView extends StatelessWidget {
  final LessonBlock block;
  final int exercise;

  const LessonBlockView(this.block, {super.key, this.exercise = 1});

  static final _body = AppTypography.bodyLarge.copyWith(
    color: AppColors.textPrimary,
    height: 1.6,
  );

  @override
  Widget build(BuildContext context) => switch (block.type) {
    LessonBlockType.title ||
    LessonBlockType.paragraph => FractionText(block.text, style: _body),
    LessonBlockType.list => _list(context),
    LessonBlockType.keyPoint => _aside(
      context,
      fill: const LinearGradient(
        colors: [AppColors.crsNoticeFrom, AppColors.crsNoticeTo],
      ),
      edge: AppColors.crsNoticeBorder,
      badge: AppColors.orDoux,
      onBadge: AppColors.bleuProfond,
      ink: AppColors.warningInk,
    ),
    LessonBlockType.example => _aside(
      context,
      fill: const LinearGradient(
        colors: [AppColors.bleuArdoiseSoft, AppColors.bleuArdoiseSoft],
      ),
      edge: AppColors.border,
      badge: AppColors.bleuArdoise,
      onBadge: AppColors.textOnDark,
      ink: AppColors.bleuArdoise,
    ),
    LessonBlockType.situation => _aside(
      context,
      fill: const LinearGradient(
        colors: [AppColors.terreCuiteSoft, AppColors.terreCuiteSoft],
      ),
      edge: AppColors.crsNoticeBorder,
      badge: AppColors.terreCuite,
      onBadge: AppColors.textOnDark,
      ink: AppColors.terreCuite,
    ),
    LessonBlockType.exercise => LessonExercise(block, rank: exercise),
  };

  Widget _list(BuildContext context) {
    final min =
        AppDimensions.crsChItemMin * MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, box) {
        final items = block.items;
        final columns = (box.maxWidth ~/ min).clamp(
          1,
          items.length.clamp(1, 3),
        );
        return Column(
          spacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < items.length; i += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    for (var j = i; j < i + columns; j++)
                      Expanded(
                        child: j < items.length
                            ? _item(items[j])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _item(String text) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(
      color: AppColors.crsStat,
      borderRadius: AppRadius.brLg,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Container(
          margin: const EdgeInsets.only(top: AppSpacing.sm),
          width: AppDimensions.crsChBullet,
          height: AppDimensions.crsChBullet,
          decoration: const BoxDecoration(
            color: AppColors.orDoux,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: FractionText(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              height: 1.6,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _aside(
    BuildContext context, {
    required Gradient fill,
    required Color edge,
    required Color badge,
    required Color onBadge,
    required Color ink,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      gradient: fill,
      borderRadius: BorderRadius.circular(AppDimensions.crsChoiceRadius),
      border: Border.all(color: edge),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Container(
          width: AppDimensions.crsChAsideIcon,
          height: AppDimensions.crsChAsideIcon,
          decoration: BoxDecoration(color: badge, borderRadius: AppRadius.brMd),
          child: Icon(
            LessonBlockVisual.icon(block.type),
            size: AppDimensions.agendaActionIcon,
            color: onBadge,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LessonBlockVisual.label(
                  AppLocalizations.of(context)!,
                  block.type,
                ),
                style: AppTypography.labelLarge.copyWith(color: ink),
              ),
              FractionText(block.text, style: _body),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Un exercice ; l'œil montre la réponse, que l'élève ne reçoit jamais.
class LessonExercise extends StatefulWidget {
  final LessonBlock block;
  final int rank;

  const LessonExercise(this.block, {super.key, required this.rank});

  @override
  State<LessonExercise> createState() => _LessonExerciseState();
}

class _LessonExerciseState extends State<LessonExercise> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final answer = widget.block.answer;
    final label = AppTypography.labelLarge.copyWith(
      color: AppColors.bleuArdoise,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.crsChoiceRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.crsChExercise(widget.rank), style: label),
                FractionText(widget.block.text, style: LessonBlockView._body),
                if (answer != null)
                  EtResize(
                    duration: AppMotion.standard,
                    child: !_shown
                        ? const SizedBox(width: double.infinity)
                        : Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: AppSpacing.sm),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: const BoxDecoration(
                              color: AppColors.crsDoneSoft,
                              borderRadius: AppRadius.brMd,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.crsChAnswer,
                                  style: label.copyWith(
                                    color: AppColors.vertSavane,
                                  ),
                                ),
                                FractionText(
                                  answer,
                                  style: LessonBlockView._body,
                                ),
                              ],
                            ),
                          ),
                  ),
              ],
            ),
          ),
          if (answer != null)
            IconButton(
              tooltip: _shown ? l10n.crsChAnswerHide : l10n.crsChAnswerShow,
              onPressed: () => setState(() => _shown = !_shown),
              icon: Icon(
                _shown
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: AppDimensions.agendaActionIcon,
              ),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.bleuArdoise,
                backgroundColor: AppColors.crsJnSoft,
                minimumSize: const Size.square(AppDimensions.minTouchTarget),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.brMd,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
