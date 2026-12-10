import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';

/// Les listes en ligne, à parts égales ; par deux sous
/// [AppBreakpoints.classResultsCardsMax].
class ClassResultsPickerRow extends StatelessWidget {
  final List<Widget> pickers;

  /// Listes par ligne sous [AppBreakpoints.classResultsCardsMax] : deux pour
  /// Cycle › Niveau › Classe, une pour Trimestre / Période (leur statut).
  final int compactPerRow;

  const ClassResultsPickerRow({
    super.key,
    required this.pickers,
    this.compactPerRow = 2,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final perRow = constraints.maxWidth < AppBreakpoints.classResultsCardsMax
          ? compactPerRow
          : pickers.length;
      final rows = <List<Widget>>[
        for (var i = 0; i < pickers.length; i += perRow)
          pickers.sublist(i, (i + perRow).clamp(0, pickers.length)),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (r, row) in rows.indexed) ...[
            if (r > 0) const SizedBox(height: AppDimensions.spacingS),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, p) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: AppDimensions.spacingS),
                  Expanded(child: p),
                ],
              ],
            ),
          ],
        ],
      );
    },
  );
}

/// Les deux familles de listes : sur une ligne séparées d'un filet dès
/// [AppBreakpoints.resultsPickersOneLineMin], sinon l'une sous l'autre.
class ClassResultsPickersBlock extends StatelessWidget {
  final List<Widget> scope;
  final List<Widget> time;

  const ClassResultsPickersBlock({
    super.key,
    required this.scope,
    required this.time,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= AppBreakpoints.resultsPickersOneLineMin) {
        // Pas d'IntrinsicHeight : les rangées sont des LayoutBuilder. Le
        // filet prend la hauteur d'une liste (libellé + champ).
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              flex: scope.length * 3,
              child: ClassResultsPickerRow(
                pickers: scope,
                compactPerRow: scope.length,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
              ),
              child: SizedBox(
                height: AppDimensions.rtbPickerHeight + AppDimensions.spacingL,
                child: VerticalDivider(
                  width: AppDimensions.rtbDivider,
                  color: AppColors.rtbPicker,
                ),
              ),
            ),
            Expanded(
              flex: time.length * 4,
              child: ClassResultsPickerRow(
                pickers: time,
                compactPerRow: time.length,
              ),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClassResultsPickerRow(pickers: scope),
          const SizedBox(height: AppDimensions.spacingS),
          ClassResultsPickerRow(pickers: time, compactPerRow: 1),
        ],
      );
    },
  );
}
