import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_two_up.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_dashboard_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_families_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_rhythm_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_sizes_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_todo_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_top_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/states/shop_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la vue d'ensemble demande à la page (I3 à I6).
class ShopOverviewActions {
  final VoidCallback onRetry;
  final VoidCallback onYear;

  /// `null` : le compte n'encaisse pas.
  final VoidCallback? onNewSale;
  final ShopTodoActions todo;
  final void Function(String currency, ShopBar bar) onBar;
  final ValueChanged<ArticleFamily> onFamily;
  final ValueChanged<String> onArticle;

  const ShopOverviewActions({
    required this.onRetry,
    required this.onYear,
    required this.onNewSale,
    required this.todo,
    required this.onBar,
    required this.onFamily,
    required this.onArticle,
  });
}

/// Blocs B à F, sous le bandeau.
class ShopDashOverviewTab extends StatefulWidget {
  final double width;
  final ShopOverviewActions actions;

  const ShopDashOverviewTab({
    super.key,
    required this.width,
    required this.actions,
  });

  @override
  State<ShopDashOverviewTab> createState() => _ShopDashOverviewTabState();
}

class _ShopDashOverviewTabState extends State<ShopDashOverviewTab> {
  /// Les fantômes ont été vus : les panneaux qui les remplacent attendent que
  /// le bandeau ait presque fini de compter (M1).
  bool _sawLoading = false;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShopDashboardCubit, ShopDashboardState>(
        builder: (context, state) {
          final d = state.dashboard;
          if (d != null) return _content(context, d, state);
          _sawLoading = true;
          final failure = state.failure;
          return failure == null
              ? _Skeleton(width: widget.width)
              : ShopResultsErrorState(
                  failure: failure,
                  onRetry: widget.actions.onRetry,
                );
        },
      );

  Widget _content(
    BuildContext context,
    ShopDashboard d,
    ShopDashboardState state,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final actions = widget.actions;
    final panels = <Widget>[
      ShopTodoPanel(todo: d.todo, width: widget.width, actions: actions.todo),
      if (d.isEmpty)
        _empty(l10n, d)
      else ...[
        ShopRhythmPanel(
          dashboard: d,
          width: widget.width,
          onBar: actions.onBar,
        ),
        _Thirds(
          width: widget.width,
          children: [
            ShopFamiliesPanel(families: d.families, onFamily: actions.onFamily),
            ShopTopPanel(articles: d.topArticles, onArticle: actions.onArticle),
            ShopSizesPanel(sizes: d.sizes),
          ],
        ),
      ],
    ];
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (d.fromCache || state.failure != null) ...[
          DashboardOfflineNote(
            message: l10n.shopDashOffline(formatSchoolDateTime(d.situationAt)),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (!state.unsent.isEmpty) ...[
          DashboardOfflineNote(
            message: l10n.shopDashUnsent(
              state.unsent.saleCount,
              formatCount(state.unsent.saleCount),
              ShopDashLabels.collected(state.unsent.amounts.entries.toList()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final (i, panel) in panels.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sectionGap),
          EteeloScrollReveal(index: i, child: panel),
        ],
      ],
    );
    if (!_sawLoading) return column;
    return DashboardMotionScope(
      motion: DashboardMotion.of(
        context,
      ).copyWith(panelLead: AppMotion.dashArrivalLead),
      child: column,
    );
  }

  /// Rien sur l'année : la boutique n'a jamais vendu. Rien sur une période
  /// plus courte : l'année en dira peut-être davantage.
  Widget _empty(AppLocalizations l10n, ShopDashboard d) {
    final year = d.period == ShopPeriod.year;
    final sell = widget.actions.onNewSale;
    return EteeloEmptyResult(
      label: year
          ? l10n.shopDashEmptyTitle
          : l10n.shopDashEmptyPeriodTitle(ShopDashLabels.detail(d, l10n)),
      description: year ? l10n.shopDashEmptyBody : l10n.shopDashEmptyPeriodBody,
      medallionIcon: Icons.storefront_outlined,
      fullWidthCard: true,
      primaryAction: !year
          ? EteeloButton.primary(
              label: l10n.shopDashPeriodYear,
              icon: Icons.calendar_month_outlined,
              onPressed: widget.actions.onYear,
              fullWidth: false,
            )
          : sell == null
          ? null
          : EteeloButton.primary(
              label: l10n.shopDashOpenTill,
              icon: Icons.point_of_sale_outlined,
              onPressed: sell,
              fullWidth: false,
            ),
    );
  }
}

/// Trois panneaux de même hauteur dès 976 reçus, deux dès 760 (le troisième
/// dessous, pleine largeur), un par ligne en dessous (Q5).
class _Thirds extends StatelessWidget {
  final double width;
  final List<Widget> children;

  const _Thirds({required this.width, required this.children});

  @override
  Widget build(BuildContext context) {
    final perRow = width >= AppBreakpoints.sideBySideMin
        ? 3
        : width >= AppBreakpoints.detailCompactMax
        ? 2
        : 1;
    if (perRow == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: children,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        for (var i = 0; i < children.length; i += perRow)
          EqualHeightRow(
            gap: AppSpacing.lg,
            flexes: [for (final _ in children.skip(i).take(perRow)) 1],
            children: children.skip(i).take(perRow).toList(),
          ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  final double width;

  const _Skeleton({required this.width});

  @override
  Widget build(BuildContext context) {
    Widget box(double h) =>
        EteeloSkeletonBox(height: h, borderRadius: AppRadius.brCard);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sectionGap,
      children: [
        box(AppDimensions.finDashTileMinHeight * 1.6),
        DashboardTwoUp(
          width: width,
          children: [
            box(AppDimensions.finDashRhythmHeight),
            box(AppDimensions.finDashRhythmHeight),
          ],
        ),
        _Thirds(
          width: width,
          children: [
            for (var i = 0; i < 3; i++) box(AppDimensions.finDashRhythmHeight),
          ],
        ),
      ],
    );
  }
}
