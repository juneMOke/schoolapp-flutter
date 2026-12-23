import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_grid_zone_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Portée année : le libellé de chaque groupe au-dessus de ses colonnes.
class CoteGroupBand extends StatelessWidget {
  final CoteGridContext grid;

  const CoteGroupBand({super.key, required this.grid});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: grid.heights.group,
      color: AppColors.blancCasse,
      child: Row(
        children: [
          for (final periode in grid.classe.periodes)
            SizedBox(
              width: grid.columns
                  .where((c) => c.periodeId == periode.id)
                  .fold<double>(0, (w, c) => w + grid.metrics.widthOf(c)),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.orDoux, width: 2),
                  ),
                ),
                child: Text(
                  CoteLabels.groupLibelle(
                    AppLocalizations.of(context)!,
                    periode,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.bleuProfond,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CoteHeaderRow extends StatelessWidget {
  final CoteGridContext grid;

  const CoteHeaderRow({super.key, required this.grid});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final decoupage = grid.classe.decoupage;
    return Container(
      height: grid.heights.header,
      decoration: const BoxDecoration(
        color: AppColors.blancCasse,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final column in grid.columns)
            Container(
              width: grid.metrics.widthOf(column),
              decoration: BoxDecoration(border: coteColumnEdge(column, grid)),
              child: Tooltip(
                message: CoteLabels.columnLong(l10n, grid.classe, column),
                child: Center(
                  child: _HeaderChip(
                    label: CoteLabels.columnShort(l10n, decoupage, column),
                    column: column,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// « P3 », « EXAM. » sur son or pâle.
class _HeaderChip extends StatelessWidget {
  final String label;
  final CoteColumn column;

  const _HeaderChip({required this.label, required this.column});

  @override
  Widget build(BuildContext context) {
    final (Color? background, Color ink) = switch (column.kind) {
      CoteColumnKind.periode ||
      CoteColumnKind.evalEtape => (null, AppColors.textSecondary),
      CoteColumnKind.examen => (
        AppColors.coteExamHeader,
        AppColors.coteExamInk,
      ),
      CoteColumnKind.etape || CoteColumnKind.totalGroupe => (
        AppColors.bleuArdoiseSoft,
        AppColors.bleuProfond,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: background == null
          ? null
          : BoxDecoration(color: background, borderRadius: AppRadius.brSm),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.coteGridBand.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
