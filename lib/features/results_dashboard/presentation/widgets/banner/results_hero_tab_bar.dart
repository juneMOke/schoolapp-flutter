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
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';

/// Un onglet du bandeau.
@immutable
class ResultsHeroTab<T> {
  final T value;
  final IconData icon;
  final String label;

  /// Le libellé du téléphone, et sa part de la largeur.
  final String? short;
  final int flex;

  /// Un nombre en rouge après le libellé ; [badgeLabel] le dit en entier.
  final int badge;
  final String? badgeLabel;

  const ResultsHeroTab({
    required this.value,
    required this.icon,
    required this.label,
    this.short,
    this.flex = 1,
    this.badge = 0,
    this.badgeLabel,
  });
}

/// Les onglets d'un bandeau. La pastille blanche glisse sous l'onglet choisi
/// (M2) ; chaque onglet garde sa largeur, elle prend donc celle de sa cible.
class ResultsHeroTabBar<T> extends StatefulWidget {
  final T selected;
  final List<ResultsHeroTab<T>> tabs;
  final String semanticsLabel;
  final ValueChanged<T> onSelected;

  const ResultsHeroTabBar({
    super.key,
    required this.selected,
    required this.tabs,
    required this.semanticsLabel,
    required this.onSelected,
  });

  @override
  State<ResultsHeroTabBar<T>> createState() => _ResultsHeroTabBarState<T>();
}

class _ResultsHeroTabBarState<T> extends State<ResultsHeroTabBar<T>> {
  final _stack = GlobalKey();
  late final _tabs = {for (final t in widget.tabs) t.value: GlobalKey()};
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
    final short = ResultsHeroFrame.isNarrow(context);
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
      for (final tab in widget.tabs)
        // Au premier rendu, la place n'est pas mesurée : l'onglet choisi
        // porte lui-même la pastille.
        DecoratedBox(
          key: _tabs[tab.value],
          decoration: _pill == null && tab.value == widget.selected
              ? pillShape
              : const BoxDecoration(),
          child: _tab(context, tab),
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
            if (short)
              Row(
                children: [
                  for (final (i, child) in children.indexed)
                    Expanded(flex: widget.tabs[i].flex, child: child),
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
      label: widget.semanticsLabel,
      child: short
          ? tray
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(fit: BoxFit.scaleDown, child: tray),
            ),
    );
  }

  Widget _tab(BuildContext context, ResultsHeroTab<T> tab) {
    final on = tab.value == widget.selected;
    final short = ResultsHeroFrame.isNarrow(context);
    final label = short ? tab.short ?? tab.label : tab.label;
    final badge = tab.badge > 0;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      excludeSemantics: true,
      label: badge ? tab.badgeLabel ?? label : label,
      onTap: () => widget.onSelected(tab.value),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.rdTabRadius),
          onTap: () => widget.onSelected(tab.value),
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
                      tab.icon,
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
                    _Badge(count: tab.badge, on: on),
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
