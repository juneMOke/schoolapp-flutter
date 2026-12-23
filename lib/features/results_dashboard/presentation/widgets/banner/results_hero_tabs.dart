import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois onglets (R4). La pastille blanche glisse sous l'onglet choisi
/// (M2) ; chaque onglet garde sa largeur, elle prend donc celle de sa cible.
class ResultsHeroTabs extends StatefulWidget {
  final ResultsTab selected;

  /// Les classes pas prêtes : le badge rouge du Remplissage.
  final int toComplete;

  /// Libellés courts et sans icône, sur toute la largeur (téléphone).
  final bool short;
  final ValueChanged<ResultsTab> onSelected;

  const ResultsHeroTabs({
    super.key,
    required this.selected,
    required this.toComplete,
    required this.short,
    required this.onSelected,
  });

  @override
  State<ResultsHeroTabs> createState() => _ResultsHeroTabsState();
}

class _ResultsHeroTabsState extends State<ResultsHeroTabs> {
  final _stack = GlobalKey();
  final _tabs = {for (final t in ResultsTab.values) t: GlobalKey()};
  Rect? _pill;

  /// Après chaque mise en page : la place de l'onglet choisi.
  void _measure() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final area = _stack.currentContext?.findRenderObject() as RenderBox?;
    final tab =
        _tabs[widget.selected]!.currentContext?.findRenderObject()
            as RenderBox?;
    if (area == null || tab == null || !tab.hasSize) return;
    final rect = tab.localToGlobal(Offset.zero, ancestor: area) & tab.size;
    if (rect != _pill) setState(() => _pill = rect);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final motion = resultsMotion(context);
    // Une fenêtre redimensionnée déplace les onglets sans les changer.
    MediaQuery.sizeOf(context);
    _measure();
    const pillShape = BoxDecoration(
      color: AppColors.blancCasse,
      borderRadius: BorderRadius.all(
        Radius.circular(AppDimensions.rdTabRadius),
      ),
      boxShadow: AppElevation.shadowKpi,
    );
    final children = [
      for (final tab in ResultsTab.values)
        // Au premier rendu, la place n'est pas mesurée : l'onglet choisi
        // porte lui-même la pastille.
        DecoratedBox(
          key: _tabs[tab],
          decoration: _pill == null && tab == widget.selected
              ? pillShape
              : const BoxDecoration(),
          child: _tab(context, l10n, tab),
        ),
    ];
    final tray = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.enrollmentBannerTabTray,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.rdTabInset),
        child: Stack(
          key: _stack,
          children: [
            if (_pill case final pill?)
              AnimatedPositioned.fromRect(
                rect: pill,
                duration: motion ? AppMotion.tabCursor : Duration.zero,
                curve: AppMotion.glide,
                child: const DecoratedBox(decoration: pillShape),
              ),
            if (widget.short)
              Row(
                children: [
                  Expanded(flex: 3, child: children[0]),
                  Expanded(flex: 2, child: children[1]),
                  Expanded(flex: 2, child: children[2]),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.xs,
                children: children,
              ),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.rdTabs,
      child: widget.short
          ? tray
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(fit: BoxFit.scaleDown, child: tray),
            ),
    );
  }

  Widget _tab(BuildContext context, AppLocalizations l10n, ResultsTab tab) {
    final on = tab == widget.selected;
    final short = widget.short;
    final (icon, label) = switch (tab) {
      ResultsTab.filling => (
        Icons.edit_outlined,
        short ? l10n.rdTabFillingShort : l10n.rdTabFilling,
      ),
      ResultsTab.stats => (
        Icons.grid_view_outlined,
        short ? l10n.rdTabStatsShort : l10n.rdTabStats,
      ),
      ResultsTab.closing => (
        Icons.lock_outline_rounded,
        short ? l10n.rdTabClosingShort : l10n.rdTabClosing,
      ),
    };
    final badge = tab == ResultsTab.filling && widget.toComplete > 0;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: badge ? l10n.rdTabBadge(label, widget.toComplete) : label,
      onTap: () => widget.onSelected(tab),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.rdTabRadius),
          onTap: () => widget.onSelected(tab),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(context, AppDimensions.rdTabHeight),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: short ? AppSpacing.xs : AppDimensions.rdTabPad,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: short ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (!short) ...[
                    Icon(
                      icon,
                      size: AppDimensions.rdTabIcon,
                      color: on ? AppColors.terreCuite : AppColors.orDoux,
                    ),
                    const SizedBox(width: AppDimensions.rdTabGap),
                  ],
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style:
                            (short
                                    ? AppTypography.resultsBannerControl
                                    : AppTypography.rdTab)
                                .copyWith(
                                  color: on
                                      ? AppColors.bleuProfond
                                      : AppColors.kubaBannerOnMuted,
                                ),
                      ),
                    ),
                  ),
                  if (badge) ...[
                    SizedBox(
                      width: short ? AppSpacing.xs : AppDimensions.rdTabGap,
                    ),
                    _Badge(count: widget.toComplete, on: on),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final int count;
  final bool on;

  const _Badge({required this.count, required this.on});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: on ? AppColors.rdBadgeSoft : AppColors.rdLate,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.rdDotSmall,
        vertical: AppSpacing.xs / 2,
      ),
      child: Text(
        '$count',
        style: AppTypography.labelSmall.copyWith(
          fontWeight: FontWeight.w700,
          color: on ? AppColors.rdLateInk : AppColors.kubaBannerOn,
        ),
      ),
    ),
  );
}
