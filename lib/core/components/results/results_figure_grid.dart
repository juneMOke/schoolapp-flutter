import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un chiffre clé : libellé, valeur qui compte, unité, jauge, pastille
/// d'écart et note. Partagé par le tableau de bord Résultats et Résultats
/// par classe.
class ResultsFigure {
  final String label;
  final double? value;
  final String unit;
  final Color color;
  final Color? gaugeColor;
  final double? gauge;
  final Widget? chip;
  final String? note;

  /// La jauge sous la valeur ; Résultats par classe la réserve au taux.
  final bool showGauge;

  /// Pastille et note sur une même ligne (Résultats par classe).
  final bool inlineNote;

  /// L'écriture de la valeur ; l'arrondi à l'unité par défaut.
  final String Function(double value)? format;

  const ResultsFigure({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.gaugeColor,
    this.gauge,
    this.chip,
    this.note,
    this.format,
    this.showGauge = true,
    this.inlineNote = false,
  });
}

/// Les chiffres clés en bande : quatre sur une ligne dès
/// [AppBreakpoints.resultsPanelsSideBySideMin], deux par ligne en dessous.
class ResultsFigureGrid extends StatelessWidget {
  final List<ResultsFigure> figures;

  const ResultsFigureGrid({super.key, required this.figures});

  @override
  Widget build(BuildContext context) {
    final cells = figures;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= AppBreakpoints.resultsPanelsSideBySideMin;
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final perRow = wide ? 4 : 2;
        final rows = <List<ResultsFigure>>[
          for (var i = 0; i < cells.length; i += perRow)
            cells.sublist(i, (i + perRow).clamp(0, cells.length)),
        ];
        return Container(
          decoration: ResultsPanel.decoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (r, row) in rows.indexed) ...[
                if (r > 0) const Divider(height: AppDimensions.rtbDivider),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, cell) in row.indexed) ...[
                        if (i > 0)
                          const VerticalDivider(
                            width: AppDimensions.rtbDivider,
                          ),
                        Expanded(
                          child: ResultsFigureCell(cell, compact: compact),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Une case de la bande.
class ResultsFigureCell extends StatelessWidget {
  final ResultsFigure figure;
  final bool compact;

  const ResultsFigureCell(this.figure, {super.key, required this.compact});

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.pageTitle.copyWith(
      fontSize: compact
          ? AppDimensions.rtbKeyFigureValueCompact
          : AppDimensions.rtbKeyFigureValue,
      fontWeight: FontWeight.w700,
      color: figure.value == null ? AppColors.textMuted : figure.color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final note = Text(
      figure.note ?? '',
      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
    );
    return ResultsHover(
      builder: (context, hovered) => Semantics(
        container: true,
        child: AnimatedContainer(
          duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
          color: hovered ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
          padding: EdgeInsets.all(
            compact
                ? AppDimensions.spacingM - AppDimensions.spacingXS
                : AppDimensions.spacingM + AppDimensions.spacingXS,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                figure.label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXS),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: AppDimensions.spacingXS,
                children: [
                  ResultsCount(
                    value: figure.value,
                    format: figure.format ?? (v) => v.round().toString(),
                    style: valueStyle,
                  ),
                  if (figure.value != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDimensions.spacingXS,
                      ),
                      child: Text(
                        figure.unit,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              if (figure.showGauge) ...[
                const SizedBox(height: AppDimensions.spacingS),
                ResultsGauge(
                  percent: figure.gauge,
                  color: figure.gaugeColor ?? figure.color,
                  height: AppDimensions.rtbKeyFigureBar,
                ),
              ],
              if (figure.inlineNote &&
                  (figure.chip != null || figure.note != null)) ...[
                const SizedBox(height: AppDimensions.spacingS),
                Wrap(
                  spacing: AppDimensions.spacingS,
                  runSpacing: AppDimensions.spacingXS,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [?figure.chip, if (figure.note != null) note],
                ),
              ] else ...[
                if (figure.chip != null) ...[
                  const SizedBox(height: AppDimensions.spacingS),
                  // Une case étroite réduit la pastille plutôt que la couper.
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(fit: BoxFit.scaleDown, child: figure.chip),
                  ),
                ],
                if (figure.note != null) ...[
                  const SizedBox(height: AppDimensions.spacingS),
                  note,
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
