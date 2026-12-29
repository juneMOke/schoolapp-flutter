import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_tones.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un niveau que personne n'a encore réparti : qui attend, où ils iront.
class ToDistributeCard extends StatelessWidget {
  final BoardLevel level;
  final CycleFamily family;
  final bool computing;
  final VoidCallback onPreview;

  const ToDistributeCard({
    super.key,
    required this.level,
    required this.family,
    required this.computing,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.xl,
    ),
    decoration: const BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
      boxShadow: AppElevation.shadowCard,
    ),
    child: AnimatedSwitcher(
      duration: etDuration(context, AppMotion.standard),
      child: computing
          ? _Computing(classes: level.classes.length)
          : _content(context),
    ),
  );

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = CycleTone.of(family);
    final load = level.load;
    final each = (load.total / level.classes.length).round();
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.clsRepDotsMax,
          ),
          child: Semantics(
            label: l10n.clsRepSplit(load),
            child: ExcludeSemantics(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.tight,
                runSpacing: AppSpacing.tight,
                children: [
                  for (final gender in ClassGender.values)
                    for (var i = 0; i < load.of(gender); i++)
                      GenderMark(gender, size: AppDimensions.clsRepGenderDot),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          child: Text(
            l10n.clsRepToPlaceTitle(load.total, level.classes.length),
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.financeInk,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.clsRepTextMax,
          ),
          child: Text(
            l10n.clsRepToPlaceText,
            textAlign: TextAlign.center,
            style: AppTypography.finance.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final c in level.classes)
              EteeloDashedContainer(
                backgroundColor: AppColors.surfaceRaised,
                borderColor: tone.color,
                borderRadius: AppRadius.brMd,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: MergeSemantics(
                  child: Semantics(
                    label: c.name,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.sm,
                      children: [
                        ClassLetter(
                          letter: c.letter,
                          color: tone.color,
                          size: AppDimensions.clsRepLetterSmall,
                        ),
                        Text(
                          l10n.clsRepApprox(each),
                          style: AppTypography.labelMedium.copyWith(
                            color: tone.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        KubaButton(
          label: l10n.clsRepPreviewAction,
          icon: Icons.auto_awesome_outlined,
          height: AppDimensions.minTouchTarget,
          onPressed: onPreview,
        ),
      ],
    );
  }
}

class _Computing extends StatefulWidget {
  final int classes;

  const _Computing({required this.classes});

  @override
  State<_Computing> createState() => _ComputingState();
}

class _ComputingState extends State<_Computing>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: AppMotion.spinnerCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (etReduceMotion(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          children: [
            RotationTransition(
              turns: _turn,
              child: const Icon(
                Icons.sync_rounded,
                size: AppDimensions.clsRepLetter,
                color: AppColors.terreCuite,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.clsRepComputing,
              textAlign: TextAlign.center,
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.financeInk,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.clsRepComputingDetail(widget.classes),
              textAlign: TextAlign.center,
              style: AppTypography.finance.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
