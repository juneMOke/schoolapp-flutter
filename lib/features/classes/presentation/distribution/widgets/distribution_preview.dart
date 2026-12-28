import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/distribution_plan.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_tones.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_columns.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/plan_notice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que « Appliquer » enregistrera, exactement.
class DistributionPreview extends StatelessWidget {
  final BoardLevel level;
  final CycleFamily family;
  final DistributionPlan plan;
  final bool changed;
  final bool busy;
  final VoidCallback onCancel;
  final VoidCallback onApply;

  const DistributionPreview({
    super.key,
    required this.level,
    required this.family,
    required this.plan,
    required this.changed,
    required this.busy,
    required this.onCancel,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final students = {for (final s in level.unplaced) s.id: s};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (changed)
          PlanNotice(icon: Icons.sync_rounded, text: l10n.clsRepPlanChanged),
        PlanNotice(
          icon: Icons.visibility_outlined,
          text: l10n.clsRepPreviewNotice(plan.gapAfter),
        ),
        ClassColumns(
          children: [
            for (final c in level.classes)
              _PreviewClass(
                classroom: c,
                tone: CycleTone.of(family).color,
                // Ouverte pendant l'enregistrement, le calcul l'ignore.
                load: plan.after[c.id] ?? c.load,
                students: [
                  for (final line in plan.lines)
                    if (line.to == c.id) ?students[line.studentId],
                ],
              ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
            boxShadow: AppElevation.shadowCard,
          ),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              KubaButton(
                label: l10n.clsRepCancel,
                tone: KubaButtonTone.outline,
                height: AppDimensions.minTouchTarget,
                onPressed: busy ? null : onCancel,
              ),
              KubaButton(
                label: l10n.clsRepApply,
                icon: Icons.check_rounded,
                height: AppDimensions.minTouchTarget,
                busy: busy,
                onPressed: onApply,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreviewClass extends StatelessWidget {
  final BoardClass classroom;
  final Color tone;
  final ClassLoad load;
  final List<BoardStudent> students;

  const _PreviewClass({
    required this.classroom,
    required this.tone,
    required this.load,
    required this.students,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduce = etReduceMotion(context);
    TextStyle count(ClassGender gender) => AppTypography.labelMedium.copyWith(
      color: gender.color,
      fontWeight: FontWeight.w600,
    );
    return ClassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          ClassHead(classroom: classroom, tone: tone, load: load),
          ClassSplitBar(load),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            children: [
              Text(
                l10n.clsRepGirls(load.girls),
                style: count(ClassGender.female),
              ),
              if (load.others > 0)
                Text(
                  l10n.clsRepOthersShort(load.others),
                  style: count(ClassGender.other),
                ),
              Text(l10n.clsRepBoys(load.boys), style: count(ClassGender.male)),
            ],
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (i, s) in students.indexed)
                EtRiseIn(
                  key: ValueKey(s.id),
                  delay: reduce ? Duration.zero : AppMotion.rowStagger * i,
                  duration: AppMotion.trackFill,
                  offset: const Offset(0, -AppDimensions.clsRepLetter),
                  child: Tooltip(
                    message: s.fullName,
                    child: PersonAvatar(
                      firstName: s.firstName,
                      lastName: s.lastName,
                      personId: s.id,
                      size: AppDimensions.clsRepAvatarSmall,
                      semanticLabel: s.fullName,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
