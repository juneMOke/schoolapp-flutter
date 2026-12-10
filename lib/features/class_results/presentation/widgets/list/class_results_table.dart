import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_table_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le classement en tableau (C16) : #, élève, une colonne par case de la
/// sélection, la moyenne et sa mention, l'évolution (dès 1100 de large).
/// Les en-têtes trient ; les lignes arrivent en cascade.
class ClassResultsTable extends StatelessWidget {
  final ClassResults results;
  final List<ClassResultsStudent> rows;
  final ClassResultsSort sort;
  final bool withEvolution;
  final Object? replayKey;
  final ValueChanged<String> onSort;
  final ValueChanged<String> onStudent;

  const ClassResultsTable({
    super.key,
    required this.results,
    required this.rows,
    required this.sort,
    required this.withEvolution,
    required this.onSort,
    required this.onStudent,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final columns = results.colonnes;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.rtbCellBorder),
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            // L'en-tête gris-bleu des tableaux Résultats (maquette C16).
            color: AppColors.rtbGroupSurface,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingM,
              vertical: AppDimensions.spacingS,
            ),
            child: Row(
              children: [
                _Head(
                  label: l10n.rclColPlace,
                  width: AppDimensions.rclPlaceColumn,
                  sortKey: ClassResultsSort.place,
                  sort: sort,
                  onSort: onSort,
                ),
                Expanded(
                  child: _Head(
                    label: l10n.rclColStudent,
                    sortKey: ClassResultsSort.name,
                    sort: sort,
                    onSort: onSort,
                    alignStart: true,
                  ),
                ),
                for (final c in columns)
                  _Head(
                    label: ClassResultsFormat.columnTitle(l10n, c),
                    detail: c.isExam && c.total != null
                        ? l10n.rclColExamCount(c.saisis ?? 0, c.total!)
                        : null,
                    width: AppDimensions.rclScoreColumn,
                    sortKey: c.cle,
                    sort: sort,
                    onSort: onSort,
                  ),
                _Head(
                  label: l10n.rclColAverage,
                  width: AppDimensions.rclAverageColumn,
                  sortKey: ClassResultsSortKeys.average,
                  sort: sort,
                  onSort: onSort,
                ),
                if (withEvolution)
                  SizedBox(
                    width: AppDimensions.rclEvolutionColumn,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: AppDimensions.spacingM,
                      ),
                      child: Text(l10n.rclColEvolution, style: _headStyle),
                    ),
                  ),
                const SizedBox(width: AppDimensions.rtbChevronSize),
              ],
            ),
          ),
          for (final (i, student) in rows.indexed) ...[
            const Divider(height: AppDimensions.rtbDivider),
            ResultsCascade(
              index: i,
              replayKey: replayKey,
              child: ClassResultsTableRow(
                student: student,
                columns: columns,
                seuil: results.entete.seuil,
                withEvolution: withEvolution,
                replayKey: replayKey,
                onTap: () => onStudent(student.studentId),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

final _headStyle = AppTextStyles.caption.copyWith(
  color: AppColors.textSecondary,
  fontWeight: FontWeight.w600,
);

/// Un en-tête qui trie ; la flèche dit le sens du tri en cours.
class _Head extends StatelessWidget {
  final String label;
  final String? detail;
  final double? width;
  final String sortKey;
  final ClassResultsSort sort;
  final ValueChanged<String> onSort;
  final bool alignStart;

  const _Head({
    required this.label,
    required this.sortKey,
    required this.sort,
    required this.onSort,
    this.detail,
    this.width,
    this.alignStart = false,
  });

  @override
  Widget build(BuildContext context) {
    // Le rang suit la moyenne : trier par rang, c'est trier par moyenne
    // (du plus haut au plus bas). La flèche se montre sur « Moyenne ».
    final byPlace = sort.key == ClassResultsSort.place;
    final shownKey = byPlace ? ClassResultsSortKeys.average : sort.key;
    final descending = byPlace ? !sort.descending : sort.descending;
    final active = sortKey != ClassResultsSort.place && shownKey == sortKey;
    final content = InkWell(
      onTap: () => onSort(sortKey),
      borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: alignStart
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    style: _headStyle.copyWith(
                      color: active ? AppColors.bleuProfond : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (active)
                  Icon(
                    descending
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_up,
                    size: AppDimensions.detailMiniIconSize,
                    color: AppColors.bleuProfond,
                  ),
              ],
            ),
            if (detail != null)
              Text(
                detail!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.rtbGoldInk,
                ),
              ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      child: width == null ? content : SizedBox(width: width, child: content),
    );
  }
}
