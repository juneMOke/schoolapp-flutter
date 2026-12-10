import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_rank_badge.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_heat_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Par cours (C17) : élèves × cours en %, coloré en six tranches. La
/// première ligne donne la moyenne de la classe et les élèves sous 50 ; le
/// nom des élèves reste visible en défilant à l'horizontale.
class ClassResultsHeatmap extends StatelessWidget {
  final ClassResults results;
  final List<ClassResultsStudent> rows;
  final Object? replayKey;
  final ValueChanged<String> onStudent;

  const ClassResultsHeatmap({
    super.key,
    required this.results,
    required this.rows,
    required this.onStudent,
    this.replayKey,
  });

  static const _headHeight = AppDimensions.rtbPillHeight;
  static const _rowHeight = AppDimensions.minTouchTarget;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double maxWidth) {
    // La ligne « Moyenne de la classe » grandit avec le texte (×1,3).
    final averageHeight = MediaQuery.textScalerOf(
      context,
    ).scale(AppDimensions.rclRowMinHeight);
    final l10n = AppLocalizations.of(context)!;
    final courses = results.cours;
    // Au téléphone, la colonne des noms cède de la place à la grille.
    final nameColumn = maxWidth < AppBreakpoints.classResultsCardsMax
        ? maxWidth * AppDimensions.rclHeatNameShareCompact
        : AppDimensions.rclHeatNameColumn;
    // Le tableau prend toute la largeur quand il a la place ; sinon les
    // cases gardent leur largeur et la grille défile sous les noms.
    final room =
        maxWidth -
        nameColumn -
        AppDimensions.rclScoreColumn -
        AppDimensions.spacingM * 4;
    final cell = courses.isEmpty
        ? AppDimensions.rclHeatCellWidth
        : (room / courses.length).clamp(
            AppDimensions.rclHeatCellWidth,
            double.infinity,
          );
    const line = BorderSide(color: AppColors.rtbCellBorder);
    Widget band(
      double height,
      Widget child, {
      Color? color,
      bool strong = false,
      bool inset = false,
    }) => Container(
      height: height,
      padding: inset
          ? const EdgeInsetsDirectional.only(start: AppDimensions.spacingM)
          : null,
      decoration: BoxDecoration(
        color: color,
        border: Border(
          bottom: strong
              ? line.copyWith(width: AppDimensions.rclProgressLine)
              : line,
        ),
      ),
      child: child,
    );
    final seuil = results.entete.seuil;
    final head = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    Widget nameCell(ClassResultsStudent s) => InkWell(
      onTap: () => onStudent(s.studentId),
      child: band(
        inset: true,
        _rowHeight,
        Row(
          children: [
            ClassResultsRankBadge(place: s.place),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Text(
                s.identite.fullName,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
    final names = SizedBox(
      width: nameColumn,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          band(
            inset: true,
            _headHeight,
            color: AppColors.rtbGroupSurface,
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.rclColStudent, style: head),
            ),
          ),
          band(
            inset: true,
            averageHeight,
            color: AppColors.rtbHoverWash,
            strong: true,
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.rclClassAverageRow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.bleuProfond,
                  ),
                ),
                Text(
                  l10n.rclHeatAverageHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          for (final s in rows) nameCell(s),
        ],
      ),
    );
    final grid = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        band(
          _headHeight,
          color: AppColors.rtbGroupSurface,
          Row(
            children: [
              for (final c in courses)
                SizedBox(
                  width: cell,
                  child: Tooltip(
                    message: c.libelle,
                    child: Text(
                      c.libelleCourt,
                      textAlign: TextAlign.center,
                      style: head,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              SizedBox(
                width: AppDimensions.rclScoreColumn,
                child: Text(
                  l10n.rclColAverage,
                  textAlign: TextAlign.end,
                  style: head,
                ),
              ),
            ],
          ),
        ),
        band(
          averageHeight,
          color: AppColors.rtbHoverWash,
          strong: true,
          Row(
            children: [
              for (final c in courses)
                ClassResultsCourseAverage(
                  course: c,
                  replayKey: replayKey,
                  width: cell,
                ),
              SizedBox(
                width: AppDimensions.rclScoreColumn,
                child: Text(
                  ClassResultsFormat.percent(l10n, results.entete.moyenne),
                  textAlign: TextAlign.end,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final s in rows)
          band(
            _rowHeight,
            Row(
              children: [
                for (final c in courses)
                  ClassResultsHeatCell(
                    value: s.parCours[c.ligneBaremeId],
                    onTap: () => onStudent(s.studentId),
                    width: cell,
                    semanticLabel: l10n.rclHeatCellLabel(
                      s.identite.fullName,
                      c.libelle,
                      ClassResultsFormat.percent(
                        l10n,
                        s.parCours[c.ligneBaremeId],
                      ),
                    ),
                  ),
                SizedBox(
                  width: AppDimensions.rclScoreColumn,
                  child: Text(
                    s.nonClasse
                        ? l10n.rclUnrankedShort
                        : ClassResultsFormat.percent(l10n, s.pourcentage),
                    textAlign: TextAlign.end,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: s.nonClasse
                          ? AppColors.textMuted
                          : ClassResultsFormat.scoreInk(s.pourcentage, seuil),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.rtbCellBorder),
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              names,
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppDimensions.spacingM,
                    ),
                    child: grid,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingM),
        const ClassResultsHeatLegend(),
      ],
    );
  }
}
