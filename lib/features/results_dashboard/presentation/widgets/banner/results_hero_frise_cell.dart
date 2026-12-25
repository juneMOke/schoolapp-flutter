import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';

/// Le fond d'un groupe de la frise ; choisi, il se borde d'or.
class ResultsHeroTray extends StatelessWidget {
  final bool selected;
  final Widget child;

  const ResultsHeroTray({
    super.key,
    this.selected = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: resultsMotion(context) ? AppMotion.medium : Duration.zero,
    padding: const EdgeInsets.all(AppDimensions.rdFriseInset),
    decoration: BoxDecoration(
      color: selected
          ? AppColors.rdFriseSelectedVeil
          : AppColors.enrollmentBannerTabTray,
      borderRadius: BorderRadius.circular(AppDimensions.rdFriseGroupRadius),
      border: Border.all(
        color: selected ? AppColors.orDoux : AppColors.kubaBannerTile,
      ),
    ),
    child: child,
  );
}

/// Une case de la frise : le code, l'état, la moyenne d'école. Au survol elle
/// monte de 2 dp ; choisie, elle passe en or (M3).
class ResultsHeroCell extends StatefulWidget {
  final String code;
  final double? value;
  final IconData? icon;
  final Color iconInk;
  final bool upcoming;
  final bool selected;
  final String semanticsLabel;
  final VoidCallback? onTap;

  const ResultsHeroCell({
    super.key,
    required this.code,
    required this.value,
    required this.semanticsLabel,
    this.icon,
    this.iconInk = AppColors.kubaBannerOnMuted,
    this.upcoming = false,
    this.selected = false,
    this.onTap,
  });

  @override
  State<ResultsHeroCell> createState() => _ResultsHeroCellState();
}

class _ResultsHeroCellState extends State<ResultsHeroCell> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.selected;
    final motion = resultsMotion(context);
    final radius = BorderRadius.circular(AppDimensions.rdFriseCellRadius);
    final ink = on
        ? AppColors.bleuProfond
        : widget.upcoming
        ? AppColors.payrollAgentOnBannerMuted.withValues(
            alpha: AppDimensions.kubaBannerActionDisabled,
          )
        : AppColors.kubaBannerOn;
    final live = widget.onTap != null && !on;
    final bare = widget.upcoming && !on;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      selected: on,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: motion ? AppMotion.medium : Duration.zero,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.rdFriseCellHeight,
        ),
        transform: Matrix4.translationValues(
          0,
          _hover && live && motion ? -AppDimensions.rtbCellLift : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: on
              ? AppColors.orDoux
              : bare
              ? Colors.transparent
              : _hover && live
              ? AppColors.kubaBannerTileHover
              : AppColors.kubaBannerTile,
          borderRadius: radius,
          border: bare
              ? null
              : Border.all(
                  color: _focus
                      ? AppColors.orDoux
                      : on
                      ? AppColors.orDoux
                      : AppColors.calendarBannerTileBorder,
                ),
          boxShadow: on
              ? const [
                  BoxShadow(
                    color: AppColors.rdFriseShadow,
                    blurRadius: AppSpacing.md,
                    offset: Offset(0, AppSpacing.xs),
                  ),
                ]
              : null,
        ),
        child: CustomPaint(
          foregroundPainter: bare
              ? DashedRRectPainter(
                  color: AppColors.resultsBannerLine,
                  borderRadius: radius,
                  strokeWidth: 1,
                  dash: AppDimensions.coteCellDash,
                  gap: AppDimensions.coteCellDashGap,
                )
              : null,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: widget.onTap,
              onHover: (v) => setState(() => _hover = v),
              onFocusChange: (v) => setState(() => _focus = v),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.rdFriseCellPad,
                  vertical: AppSpacing.sm,
                ),
                child: _content(on, ink),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(bool on, Color ink) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              widget.code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelMedium.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (widget.icon != null)
            Icon(
              widget.icon,
              size: AppDimensions.rdFriseIcon,
              color: on
                  ? AppColors.bleuProfond
                  : widget.upcoming
                  ? ink
                  : widget.iconInk,
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.xs / 2),
      Text(
        widget.value == null ? '—' : '${ResultsFormat.whole(widget.value)}%',
        maxLines: 1,
        style: AppTypography.rdFriseValue.copyWith(color: ink),
      ),
    ],
  );
}
