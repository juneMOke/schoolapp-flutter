import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_shortcut.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Construit la case d'un article à un niveau ; la vue la fournit, le tableau
/// et la liste du téléphone la posent chacun à leur façon.
typedef PriceCellBuilder =
    Widget Function(
      BoutiqueArticle article,
      String levelId,
      String levelName, {
      bool hovered,
    });

/// Le tableau d'un cycle : une ligne par niveau, une colonne par article sous
/// le filet de sa famille. La colonne survolée se teinte (M10).
class PriceCycleTable extends StatefulWidget {
  final SchoolLevelGroupBundle cycle;
  final List<BoutiqueArticle> articles;
  final PriceGridState grid;
  final PriceGridCubit cubit;
  final PriceCellBuilder cell;

  const PriceCycleTable({
    super.key,
    required this.cycle,
    required this.articles,
    required this.grid,
    required this.cubit,
    required this.cell,
  });

  @override
  State<PriceCycleTable> createState() => _PriceCycleTableState();
}

class _PriceCycleTableState extends State<PriceCycleTable> {
  int? _column;

  void _hover(int? column) {
    if (_column != column) setState(() => _column = column);
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final editing = widget.grid.editing;
    final minimum =
        (AppDimensions.boutiqueStockGridField + AppSpacing.sm) * scale;
    final head = AppDimensions.boutiqueStockGridColumn * scale;
    return LayoutBuilder(
      builder: (context, c) {
        final needed = head + minimum * widget.articles.length;
        final column = needed >= c.maxWidth
            ? minimum
            : (c.maxWidth - head) / widget.articles.length;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: {0: FixedColumnWidth(head)},
            defaultColumnWidth: FixedColumnWidth(column),
            children: [
              _head(context),
              for (final level in widget.cycle.levels)
                TableRow(
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.finBillLine),
                    ),
                  ),
                  children: [
                    _pad(
                      Text(
                        level.name,
                        style: AppTypography.finance.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final (i, a) in widget.articles.indexed)
                      _tinted(
                        i,
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: widget.cell(
                            a,
                            level.id,
                            level.name,
                            hovered: _column == i,
                          ),
                        ),
                      ),
                  ],
                ),
              if (editing) _shortcuts(context),
            ],
          ),
        );
      },
    );
  }

  Widget _tinted(int column, Widget child) => MouseRegion(
    onEnter: (_) => _hover(column),
    onExit: (_) => _hover(null),
    child: ColoredBox(
      color: _column == column && !widget.grid.editing
          ? BoutiqueFamilyStyle.accentOf(
              widget.articles[column].family,
            ).withValues(alpha: AppDimensions.finFeesCycleWashAlpha)
          : AppColors.surfaceRaised.withValues(alpha: 0),
      child: child,
    ),
  );

  static Widget _pad(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    child: child,
  );

  TableRow _head(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TableRow(
      decoration: const BoxDecoration(color: AppColors.finFeesTableHead),
      children: [
        _pad(
          Text(
            l10n.boutiqueStockGridLevel,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.insOcre,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final a in widget.articles)
          TableCell(
            verticalAlignment: TableCellVerticalAlignment.top,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: BoutiqueFamilyStyle.accentOf(a.family),
                    width: AppDimensions.finFeesMarkerFilet,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    a.label,
                    textAlign: TextAlign.end,
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    BoutiqueFamilyStyle.labelOf(a.family, l10n),
                    textAlign: TextAlign.end,
                    style: AppTypography.labelSmall.copyWith(
                      color: BoutiqueFamilyStyle.accentOf(a.family),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  TableRow _shortcuts(BuildContext context) => TableRow(
    decoration: const BoxDecoration(color: AppColors.finCollectNextWash),
    children: [
      _pad(
        Text(
          AppLocalizations.of(context)!.boutiqueStockShortcut,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      for (final a in widget.articles)
        // Hors du parcours de Tab : il suit les cases (R8).
        ExcludeFocusTraversal(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: PriceShortcut(
                  article: a,
                  levelIds: [for (final l in widget.cycle.levels) l.id],
                  grid: widget.grid,
                  cubit: widget.cubit,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
