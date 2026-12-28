import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre filtres et leur compte. Défile de côté quand la place manque.
class LevelFilterBar extends StatelessWidget {
  final LevelCounts counts;
  final LevelFilter filter;
  final ValueChanged<LevelFilter> onFilter;

  const LevelFilterBar({
    super.key,
    required this.counts,
    required this.filter,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: const BoxDecoration(
        color: AppColors.gestureNeutralSoft,
        borderRadius: AppRadius.brLg,
      ),
      child: Row(
        children: [
          for (final f in LevelFilter.values)
            _FilterTab(
              filter: f,
              count: counts.of(f),
              selected: f == filter,
              onTap: () => onFilter(f),
            ),
        ],
      ),
    ),
  );
}

class _FilterTab extends StatelessWidget {
  final LevelFilter filter;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.filter,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, icon, tone) = switch (filter) {
      LevelFilter.toTreat => (
        l10n.clsRepFilterToTreat,
        Icons.warning_amber_rounded,
        AppColors.terreCuite,
      ),
      LevelFilter.distributed => (
        l10n.clsRepFilterDistributed,
        Icons.check_circle_outline_rounded,
        AppColors.gestureOk,
      ),
      LevelFilter.single => (
        l10n.clsRepFilterSingle,
        Icons.check_rounded,
        AppColors.gestureNeutral,
      ),
      LevelFilter.all => (l10n.clsRepFilterAll, null, AppColors.financeInk),
    };
    final ink = selected ? AppColors.financeInk : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.fast),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceRaised : Colors.transparent,
          borderRadius: AppRadius.brMd,
          boxShadow: selected ? AppElevation.calendarTabSelected : null,
        ),
        foregroundDecoration: selected
            ? _Underline(tone)
            : const BoxDecoration(borderRadius: AppRadius.brMd),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.brMd,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.sm,
                  children: [
                    if (icon != null)
                      Icon(
                        icon,
                        size: AppSpacing.lg,
                        color: selected ? tone : ink,
                      ),
                    Text(
                      label,
                      style: AppTypography.finance.copyWith(
                        color: ink,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    TonedPill(
                      text: '$count',
                      ink: selected ? AppColors.textOnDark : ink,
                      fill: selected ? tone : AppColors.stateDisabled,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Le trait de couleur au pied de l'onglet choisi, dans ses coins arrondis.
class _Underline extends BoxDecoration {
  _Underline(Color tone)
    : super(
        borderRadius: AppRadius.brMd,
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [tone, tone, tone.withValues(alpha: 0)],
          stops: const [0, _share, _share],
        ),
      );

  static const _share = 0.05;
}
