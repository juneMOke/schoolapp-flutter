import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_cell_view.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_cycle_list.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_cycle_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_cycle_table.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_grid_focus.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Grille des prix (R7, R8) : consultation, ou saisie dans les cases.
class PriceGridView extends StatefulWidget {
  final StockShelf shelf;
  final AcademicYearContext year;
  final PriceGridState grid;
  final PriceGridCubit cubit;
  final double pageWidth;

  /// Ce compte fixe les prix ; hors ligne, il ne peut que lire.
  final bool canManage;
  final VoidCallback? onStart;

  const PriceGridView({
    super.key,
    required this.shelf,
    required this.year,
    required this.grid,
    required this.cubit,
    required this.pageWidth,
    required this.canManage,
    required this.onStart,
  });

  @override
  State<PriceGridView> createState() => _PriceGridViewState();
}

class _PriceGridViewState extends State<PriceGridView> {
  final _focus = PriceGridFocus();

  /// La case touchée pour ouvrir la saisie : le focus y va.
  (String, String)? _entry;

  @override
  void didUpdateWidget(PriceGridView old) {
    super.didUpdateWidget(old);
    if (!old.grid.editing && widget.grid.editing) _focusEntry();
  }

  void _focusEntry() {
    final articles = _articleIds;
    final levels = _levelIds;
    if (articles.isEmpty || levels.isEmpty) return;
    final (article, level) = _entry ?? (articles.first, levels.first);
    _entry = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.of(article, level).requestFocus();
    });
  }

  List<String> get _articleIds => [for (final a in widget.shelf.active) a.id];
  List<String> get _levelIds => [
    for (final c in widget.year.schoolLevelGroups)
      for (final l in c.levels) l.id,
  ];

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final articles = widget.shelf.active.toList();
    if (articles.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.boutiqueStockTabPrices,
        description: l10n.boutiqueStockGridNone,
        medallionIcon: Icons.sell_outlined,
        fullWidthCard: true,
      );
    }
    final phone = widget.pageWidth < AppBreakpoints.dataTableCardsMax;
    final cycles = [
      for (final c in widget.year.schoolLevelGroups)
        if (c.levels.isNotEmpty) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        _notice(l10n),
        for (final (i, cycle) in cycles.indexed)
          EtRiseIn(
            key: ValueKey(cycle.group.id),
            delay: etCascadeDelay(i),
            child: PriceCyclePanel(
              cycle: cycle,
              articles: articles.length,
              child: phone
                  ? PriceCycleList(
                      cycle: cycle,
                      articles: articles,
                      cell: _cell,
                    )
                  : PriceCycleTable(
                      cycle: cycle,
                      articles: articles,
                      grid: widget.grid,
                      cubit: widget.cubit,
                      cell: _cell,
                    ),
            ),
          ),
      ],
    );
  }

  Widget _cell(
    BoutiqueArticle article,
    String levelId,
    String levelName, {
    bool hovered = false,
  }) {
    final start = widget.onStart;
    return PriceCellView(
      article: article,
      levelId: levelId,
      levelName: levelName,
      grid: widget.grid,
      cubit: widget.cubit,
      focusNode: _focus.of(article.id, levelId),
      hovered: hovered,
      onEnter: () => _focus.below(
        article.id,
        levelId,
        articles: _articleIds,
        levels: _levelIds,
      ),
      onEdit: start == null
          ? null
          : () {
              _entry = (article.id, levelId);
              start();
            },
    );
  }

  Widget _notice(AppLocalizations l10n) => widget.grid.editing
      ? StockNote(
          icon: Icons.edit_outlined,
          lead: l10n.boutiqueStockGridEditing,
          text: l10n.boutiqueStockGridEditingHint,
          fill: AppColors.finFeesTableHead,
          ink: AppColors.boutiqueActesOchre,
          border: AppColors.orDoux,
        )
      : Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.gridGap,
          ),
          decoration: ResultsPanel.decoration(),
          child: Row(
            children: [
              Container(
                width: AppDimensions.boutiqueStockButton,
                height: AppDimensions.boutiqueStockButton,
                decoration: const BoxDecoration(
                  color: AppColors.bleuArdoiseSoft,
                  borderRadius: AppRadius.brSm,
                ),
                child: Icon(
                  widget.canManage
                      ? Icons.info_outline_rounded
                      : Icons.lock_outline_rounded,
                  size: AppDimensions.finFeesEditIcon,
                  color: AppColors.bleuArdoise,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  widget.canManage
                      ? l10n.boutiqueStockGridReadDirection
                      : l10n.boutiqueStockGridRead,
                  style: AppTypography.finance.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
}
