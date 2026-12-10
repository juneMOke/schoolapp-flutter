import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_search_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Recherche dans la classe, Tous / Réussite / Échec / Non classés,
/// Tous / Filles / Garçons, le compteur, la pastille de tranche (I6, I8).
/// Au téléphone les filtres défilent à l'horizontale.
class ClassResultsFiltersBar extends StatefulWidget {
  final ClassResultsHeader header;
  final ClassResultsFilters filters;
  final int shown;
  final ValueChanged<String> onQuery;
  final ValueChanged<ClassResultsOutcome> onOutcome;
  final ValueChanged<ClassResultsGender> onGender;
  final VoidCallback onClearBucket;

  const ClassResultsFiltersBar({
    super.key,
    required this.header,
    required this.filters,
    required this.shown,
    required this.onQuery,
    required this.onOutcome,
    required this.onGender,
    required this.onClearBucket,
  });

  @override
  State<ClassResultsFiltersBar> createState() => _ClassResultsFiltersBarState();
}

class _ClassResultsFiltersBarState extends State<ClassResultsFiltersBar> {
  late final _controller = TextEditingController(text: widget.filters.query);

  @override
  void didUpdateWidget(ClassResultsFiltersBar old) {
    super.didUpdateWidget(old);
    // Filtres retirés ailleurs (« Retirer les filtres ») : le champ suit.
    if (widget.filters.query != _controller.text) {
      _controller.text = widget.filters.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = widget.header;
    final filters = widget.filters;
    final search = ClassResultsSearchField(
      controller: _controller,
      hint: l10n.rclSearchInClass,
      clearLabel: l10n.selectSearchClear,
      filled: true,
      onChanged: widget.onQuery,
    );
    final outcome = ResultsSegmented<ClassResultsOutcome>(
      value: filters.outcome,
      options: [
        (ClassResultsOutcome.all, l10n.rclFilterAll(header.effectif)),
        (ClassResultsOutcome.pass, l10n.rclFilterPass(header.reussites)),
        (ClassResultsOutcome.fail, l10n.rclFilterFail(header.echecs)),
        if (header.nonClasses > 0)
          (
            ClassResultsOutcome.unranked,
            l10n.rclFilterUnranked(header.nonClasses),
          ),
      ],
      onChanged: widget.onOutcome,
    );
    final gender = ResultsSegmented<ClassResultsGender>(
      value: filters.gender,
      options: [
        (ClassResultsGender.all, l10n.rclGenderAll),
        (ClassResultsGender.girls, l10n.rclGenderGirls),
        (ClassResultsGender.boys, l10n.rclGenderBoys),
      ],
      onChanged: widget.onGender,
    );
    final count = Text(
      l10n.rclStudentsCount(widget.shown),
      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
    );
    final bucket = filters.bucket == null
        ? null
        : _BucketChip(
            label: l10n.rclBucketChip(filters.bucket!),
            clearLabel: l10n.rclClearFilters,
            onClear: widget.onClearBucket,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < AppBreakpoints.classResultsCardsMax;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: AppDimensions.spacingS),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: outcome,
              ),
              const SizedBox(height: AppDimensions.spacingS),
              Row(
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: gender,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingS),
                  count,
                ],
              ),
              if (bucket != null) ...[
                const SizedBox(height: AppDimensions.spacingS),
                Align(alignment: Alignment.centerLeft, child: bucket),
              ],
            ],
          );
        }
        return Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(width: AppDimensions.rclFinderWidth, child: search),
            outcome,
            gender,
            ?bucket,
            count,
          ],
        );
      },
    );
  }
}

/// « Moyenne 40-49 % ✕ » : se soulève au survol ; la croix retire le filtre.
class _BucketChip extends StatelessWidget {
  final String label;
  final String clearLabel;
  final VoidCallback onClear;

  const _BucketChip({
    required this.label,
    required this.clearLabel,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) => ResultsLift(
    radius: AppDimensions.rtbChipRadius,
    child: InputChip(
      label: Text(label),
      labelStyle: AppTextStyles.caption.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: AppColors.rtbGroupSelectedSurface,
      side: const BorderSide(color: AppColors.rtbGroupSelectedBorder),
      onDeleted: onClear,
      deleteButtonTooltipMessage: clearLabel,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
  );
}
