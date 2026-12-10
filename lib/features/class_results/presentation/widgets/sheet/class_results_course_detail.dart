import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Détail par cours » : points obtenus sur le maximum par colonne, la
/// moyenne de la classe et l'élève, groupés par partie du barème. Une case
/// sans rien de compté se lit « — » ; un 0 est un vrai zéro.
class ClassResultsCourseDetail extends StatelessWidget {
  final ClassResultsSheet sheet;
  final ClassResults results;

  const ClassResultsCourseDetail({
    super.key,
    required this.sheet,
    required this.results,
  });

  /// Les colonnes de la fiche, dans l'ordre de la page quand elle montre la
  /// même cible ; titrées par la page, sinon par les cibles offertes.
  List<(String, String)> _columns(AppLocalizations l10n) {
    final keys = <String>[];
    for (final c in sheet.cours) {
      for (final k in c.colonnes.keys) {
        if (!keys.contains(k)) keys.add(k);
      }
    }
    final page = {for (final c in results.colonnes) c.cle: c};
    final pageOrder = [for (final c in results.colonnes) c.cle];
    keys.sort((a, b) {
      final ia = pageOrder.indexOf(a), ib = pageOrder.indexOf(b);
      if (ia == -1 || ib == -1) return 0;
      return ia.compareTo(ib);
    });
    return [
      for (final k in keys)
        (
          k,
          page[k] != null
              ? ClassResultsFormat.columnTitle(l10n, page[k]!)
              : sheet.entete.option(k)?.libelle ?? k,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final columns = _columns(l10n);
    final seuil = sheet.entete.seuil;
    final head = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    );
    final parts = <String?, List<ClassResultsSheetCourse>>{};
    for (final c in sheet.cours) {
      parts.putIfAbsent(c.partie, () => []).add(c);
    }
    Widget cell(Widget child, {double? width}) => SizedBox(
      width: width ?? AppDimensions.rclScoreColumn,
      child: Align(alignment: Alignment.centerRight, child: child),
    );
    Widget table(double minWidth) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.rtbGroupSurface,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingM,
                vertical: AppDimensions.spacingS,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.rclColCourse, style: head)),
                  for (final (_, title) in columns)
                    cell(Text(title, style: head)),
                  cell(Text(l10n.rclSheetClass, style: head)),
                  cell(
                    Text(l10n.rclSheetStudent, style: head),
                    width: AppDimensions.rclAverageColumn,
                  ),
                ],
              ),
            ),
            for (final entry in parts.entries) ...[
              if (entry.key != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.spacingM,
                    AppDimensions.spacingS,
                    AppDimensions.spacingM,
                    AppDimensions.spacingXS,
                  ),
                  child: Text(
                    entry.key!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.rtbDownInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              for (final course in entry.value) ...[
                const Divider(height: AppDimensions.rtbDivider),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingM,
                      vertical: AppDimensions.spacingXS,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            course.libelle,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        for (final (key, _) in columns)
                          cell(_Score(score: course.colonnes[key])),
                        cell(
                          Text(
                            ClassResultsFormat.percentTenth(
                              l10n,
                              course.moyenneClasse,
                              seuil: seuil,
                            ),
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        cell(
                          _StudentPercent(
                            value: course.pourcentage,
                            seuil: seuil,
                          ),
                          width: AppDimensions.rclAverageColumn,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
    return ResultsPanel(
      icon: Icons.menu_book_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.surfaceAlt,
      title: l10n.rclSheetDetail,
      subtitle: l10n.rclSheetDetailHint(sheet.entete.cibleLibelle),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final framed = Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.rtbCellBorder),
              borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
            ),
            clipBehavior: Clip.antiAlias,
            child: table(constraints.maxWidth),
          );
          // Au téléphone le tableau défile à l'horizontale.
          return constraints.maxWidth < AppBreakpoints.classResultsCardsMax
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: framed,
                )
              : framed;
        },
      ),
    );
  }
}

/// « 15 / 20 » : les points en gras, le maximum en clair.
class _Score extends StatelessWidget {
  final ClassResultsScore? score;

  const _Score({required this.score});

  @override
  Widget build(BuildContext context) {
    final score = this.score;
    final style = AppTextStyles.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (score == null) {
      return Text('—', style: style.copyWith(color: AppColors.textMuted));
    }
    String n(double v) => v == v.roundToDouble()
        ? v.toInt().toString()
        : ResultsFormat.precise(v);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: n(score.obtenu),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: ' / ${n(score.max)}',
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
      style: style.copyWith(color: AppColors.textPrimary),
    );
  }
}

class _StudentPercent extends StatelessWidget {
  final double? value;
  final int seuil;

  const _StudentPercent({required this.value, required this.seuil});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ClassResultsFormat.percentTenth(l10n, value, seuil: seuil),
          style: AppTextStyles.sectionTitle.copyWith(
            fontWeight: FontWeight.w700,
            color: value != null && value! < seuil
                ? AppColors.error
                : AppColors.bleuProfond,
          ),
        ),
        SizedBox(
          width: AppDimensions.rclAverageBarWidth,
          child: ResultsGauge(
            percent: value,
            color: value != null && value! < seuil
                ? AppColors.rtbFail
                : AppColors.rtbGood,
            height: AppDimensions.rclAverageBar,
          ),
        ),
      ],
    );
  }
}
