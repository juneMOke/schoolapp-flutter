import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_tones.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/level_card_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un niveau dans la grille : où il en est, et l'effectif de ses classes.
class LevelCard extends StatelessWidget {
  final BoardLevel level;
  final CycleFamily family;
  final bool complete;
  final VoidCallback onOpen;

  const LevelCard({
    super.key,
    required this.level,
    required this.family,
    required this.onOpen,
    this.complete = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final edge = complete
        ? LevelStatusTone.of(level.distribution).edge
        : CycleTone.of(family).color;
    return EtHoverLift(
      borderRadius: AppRadius.brLg,
      builder: (context, hovered) => EtPressable(
        onTap: onOpen,
        borderRadius: AppRadius.brLg,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.clsRepCardMinHeight,
          ),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            border: Border.all(
              color: hovered ? AppColors.borderStrong : AppColors.border,
            ),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                width: AppDimensions.clsRepCardEdge,
                child: ColoredBox(color: edge),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _head(l10n),
                    if (complete) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: LevelStatusPill(level),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    ..._body(l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n) {
    final tone = CycleTone.of(family);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Container(
          width: AppDimensions.clsRepMedallion,
          height: AppDimensions.clsRepMedallion,
          decoration: BoxDecoration(
            color: tone.soft,
            borderRadius: AppRadius.brMd,
          ),
          child: Icon(tone.icon, size: AppSpacing.lg, color: tone.color),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                level.name,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                l10n.clsRepLevelMeta(
                  l10n.clsRepCycle(family, level.cycleName),
                  level.load.total,
                  level.classes.length,
                ),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.arrow_forward_rounded,
          size: AppSpacing.lg,
          color: AppColors.textMuted,
        ),
      ],
    );
  }

  List<Widget> _body(AppLocalizations l10n) {
    final waiting = level.unplaced.length;
    final tone = CycleTone.of(family).color;
    if (level.classes.isEmpty ||
        level.distribution == LevelDistribution.toDistribute) {
      return [
        WaitingFaces(
          students: level.unplaced,
          label: l10n.clsRepUnplaced(waiting),
        ),
        const SizedBox(height: AppSpacing.sm),
        ClassSplitBar(level.load, height: AppDimensions.clsRepBarThin),
      ];
    }
    return [
      if (level.classes.length == 1 && complete) ...[
        if (waiting == 0)
          Text(
            l10n.clsRepSingleHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        ClassSplitBar(level.placedLoad, height: AppDimensions.clsRepBarThin),
      ] else
        for (final c in level.classes) LevelClassLine(c, tone),
      if (waiting > 0)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(
            l10n.clsRepNewToPlace(waiting),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.gestureWarn,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ];
  }
}
