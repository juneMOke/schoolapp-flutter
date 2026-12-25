import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_search_field.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les filtres rapides avec leurs nombres, et « Chercher dans la classe ».
class ClassRankingFilters extends StatefulWidget {
  final ClassResults results;
  final ClassResultsFilters filters;
  final ValueChanged<ClassResultsOutcome> onOutcome;
  final ValueChanged<String> onQuery;

  const ClassRankingFilters({
    super.key,
    required this.results,
    required this.filters,
    required this.onOutcome,
    required this.onQuery,
  });

  @override
  State<ClassRankingFilters> createState() => _ClassRankingFiltersState();
}

class _ClassRankingFiltersState extends State<ClassRankingFilters> {
  late final _text = TextEditingController(text: widget.filters.query);

  @override
  void didUpdateWidget(covariant ClassRankingFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Une autre classe vide la recherche : le champ suit.
    if (widget.filters.query != _text.text) _text.text = widget.filters.query;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = ResultsHeroFrame.isNarrow(context);
    final active = widget.filters.effective(widget.results);
    final chips = [
      for (final o in ClassResultsFilters.offered(widget.results))
        _Chip(
          label: switch (o) {
            ClassResultsOutcome.all => l10n.rcvFilterAll,
            ClassResultsOutcome.support => l10n.rcvFilterSupport,
            ClassResultsOutcome.rising => l10n.rcvFilterRising,
            ClassResultsOutcome.falling => l10n.rcvFilterFalling,
            ClassResultsOutcome.unranked => l10n.rcvFilterUnranked,
          },
          count: ClassResultsFilters.count(o, widget.results),
          alert: o == ClassResultsOutcome.support,
          selected: o == active,
          onTap: () => widget.onOutcome(o),
        ),
    ];
    final search = ClassSearchField(
      controller: _text,
      hint: l10n.rclSearchInClass,
      onChanged: widget.onQuery,
    );
    final pad = narrow ? AppSpacing.md : AppSpacing.lg;
    if (narrow) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Row(
                spacing: AppDimensions.rdFriseCellGap,
                children: chips,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: search,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: pad,
        vertical: AppDimensions.rdTilePad,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppDimensions.rdFriseGap,
        children: [
          Wrap(
            spacing: AppDimensions.rdFriseCellGap,
            runSpacing: AppSpacing.sm,
            children: chips,
          ),
          SizedBox(width: AppDimensions.rcvSearch, child: search),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool alert;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.count,
    required this.alert,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final red = alert && count > 0;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: '$label, $count',
      onTap: onTap,
      child: AnimatedContainer(
        duration: resultsMotion(context) ? AppMotion.medium : Duration.zero,
        decoration: BoxDecoration(
          color: selected ? AppColors.bleuProfond : AppColors.surfaceRaised,
          borderRadius: AppRadius.brPill,
          border: Border.all(
            color: selected ? AppColors.bleuProfond : AppColors.rdNeutralCell,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.brPill,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    pointerTarget(context, AppDimensions.rcvFilterChip) - 2,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: selected
                            ? AppColors.surfaceRaised
                            : AppColors.bleuProfond,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.rdDotSmall),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.rdTileTrack
                            : red
                            ? AppColors.rdLateSoft
                            : AppColors.rdNeutralSoft,
                        borderRadius: AppRadius.brPill,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.rdFriseCellGap,
                          vertical: 1,
                        ),
                        child: Text(
                          '$count',
                          style: AppTypography.labelSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                            color: selected
                                ? AppColors.surfaceRaised
                                : red
                                ? AppColors.rdLateInk
                                : AppColors.rdNeutralInk,
                          ),
                        ),
                      ),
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
