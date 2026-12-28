import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_cycle_classes.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cycle : sa barre à l'échelle du plus grand, et ses classes en dessous.
class ClassDashCycleRow extends StatelessWidget {
  final ClassDashCycle cycle;

  /// La longueur de la barre, le plus grand cycle valant 1.
  final double share;
  final int percent;
  final bool open;
  final VoidCallback onToggle;
  final VoidCallback onChart;
  final VoidCallback onFilter;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashCycleRow({
    super.key,
    required this.cycle,
    required this.share,
    required this.percent,
    required this.open,
    required this.onToggle,
    required this.onChart,
    required this.onFilter,
    required this.onClass,
  });

  @override
  Widget build(BuildContext context) {
    final style = ClassDashCycleStyle.of(cycle.family);
    final narrow = classDashNarrow(context);
    return AnimatedContainer(
      duration: etDuration(context, AppMotion.chevronTurn),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: open
            ? Color.alphaBlend(
                style.soft.withValues(alpha: AppDimensions.clsDashFade),
                AppColors.surfaceRaised,
              )
            : AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: open ? style.tone : AppColors.finCollectSwitch,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: open,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gridGap,
                    vertical: AppSpacing.md,
                  ),
                  child: narrow ? _narrow(context) : _wide(context),
                ),
              ),
            ),
            EteeloDisclosure(
              open: open,
              child: ClassDashCycleClasses(
                cycle: cycle,
                onChart: onChart,
                onFilter: onFilter,
                onClass: onClass,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wide(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scaler = MediaQuery.textScalerOf(context);
    return Row(
      children: [
        SizedBox(
          width: scaler.scale(AppDimensions.clsDashCycleName),
          child: _name(context),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final counts = scaler.scale(AppDimensions.clsDashCycleCounts);
              return Row(
                spacing: AppSpacing.sm,
                children: [
                  SizedBox(
                    width: (box.maxWidth - counts - AppSpacing.sm) * share,
                    child: ClassDashSplitBar(
                      load: cycle.load,
                      height: AppDimensions.clsDashCycleBar,
                    ),
                  ),
                  Expanded(child: ClassDashCounts(load: cycle.load)),
                ],
              );
            },
          ),
        ),
        SizedBox(
          width: scaler.scale(AppDimensions.clsDashCycleTotal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _total(),
              Text(
                l10n.clsDashInactiveCount(cycle.inactive),
                textAlign: TextAlign.end,
                style: AppTypography.bodySmall.copyWith(
                  color: cycle.inactive == 0
                      ? AppColors.textMutedAa
                      : AppColors.warningInk,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        _chevron(context),
      ],
    );
  }

  Widget _narrow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(child: _name(context)),
            _total(),
            _chevron(context),
          ],
        ),
        ClassDashSplitBar(
          load: cycle.load,
          height: AppDimensions.clsDashCycleBar,
          share: share,
        ),
        Text(
          ClassDashTexts.counts(cycle.load, cycle.inactive, l10n),
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
      ],
    );
  }

  Widget _name(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = ClassDashCycleStyle.of(cycle.family);
    final duration = etDuration(context, AppMotion.chevronTurn);
    return Row(
      spacing: AppSpacing.sm + AppSpacing.xs / 2,
      children: [
        AnimatedRotation(
          turns: open ? _iconTilt : 0,
          duration: duration,
          curve: AppMotion.glide,
          child: AnimatedContainer(
            duration: duration,
            width: AppDimensions.clsDashCycleIcon,
            height: AppDimensions.clsDashCycleIcon,
            decoration: BoxDecoration(
              color: open ? style.tone : style.soft,
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(
              style.icon,
              size: AppDimensions.detailMiniIconSize,
              color: open ? AppColors.textOnDark : style.tone,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ClassDashCycleStyle.nameOf(cycle.family, cycle.name, l10n),
                style: AppTypography.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.financeInk,
                ),
              ),
              Text(
                l10n.clsDashCycleMeta(cycle.rows.length, percent),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// L'icône du cycle ouvert s'incline de six degrés.
  static const _iconTilt = -1 / 60;

  Widget _total() => Text(
    formatCount(cycle.load.total),
    style: AppTypography.headlineMedium.copyWith(
      fontSize: AppTypography.titleLarge.fontSize! + AppSpacing.xs / 2,
      color: AppColors.financeInk,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  Widget _chevron(BuildContext context) => AnimatedRotation(
    turns: open ? 0.5 : 0,
    duration: etDuration(context, AppMotion.chevronTurn),
    curve: AppMotion.glide,
    child: const Icon(
      Icons.keyboard_arrow_down,
      size: AppDimensions.detailMiniIconSize + AppSpacing.xs,
      color: AppColors.textMutedAa,
    ),
  );
}
