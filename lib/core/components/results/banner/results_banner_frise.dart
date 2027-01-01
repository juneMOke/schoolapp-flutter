import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une case de la frise du bandeau : une période ou un examen.
@immutable
class ResultsBannerStep {
  final String key;

  /// « P3 », « Examen ».
  final String code;

  /// « 91 % », « Clôturée », « À venir ».
  final String footer;

  /// Le filet, de 0 à 1.
  final double progress;
  final IconData icon;
  final Color iconInk;

  /// Grisée, en pointillés.
  final bool upcoming;
  final bool pickable;
  final String semanticsLabel;

  const ResultsBannerStep({
    required this.key,
    required this.code,
    required this.footer,
    required this.progress,
    required this.icon,
    required this.iconInk,
    required this.semanticsLabel,
    this.upcoming = false,
    this.pickable = true,
  });
}

/// Un trimestre ou un semestre (« T2 ») ; sans [label], des étapes à plat.
typedef ResultsBannerStepGroup = ({
  String? label,
  List<ResultsBannerStep> steps,
});

/// La frise de l'année sur le bandeau sombre : la case choisie est en or. Plus
/// large que l'écran, elle défile et se place sur la case choisie.
class ResultsBannerFrise extends StatefulWidget {
  final List<ResultsBannerStepGroup> groups;
  final String? selectedKey;
  final ValueChanged<String> onPick;

  const ResultsBannerFrise({
    super.key,
    required this.groups,
    required this.selectedKey,
    required this.onPick,
  });

  @override
  State<ResultsBannerFrise> createState() => _ResultsBannerFriseState();
}

class _ResultsBannerFriseState extends State<ResultsBannerFrise> {
  final _selected = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal(animate: false);
  }

  @override
  void didUpdateWidget(covariant ResultsBannerFrise oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedKey != widget.selectedKey) _reveal(animate: true);
  }

  /// De côté seulement : la page ne bouge pas de haut en bas.
  void _reveal({required bool animate}) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _selected.currentContext;
        if (!mounted || target == null) return;
        final scrollable = Scrollable.maybeOf(target, axis: Axis.horizontal);
        final box = target.findRenderObject();
        if (scrollable == null || box == null) return;
        scrollable.position.ensureVisible(
          box,
          alignment: 0.5,
          duration: animate && resultsMotion(context)
              ? AppMotion.layout
              : Duration.zero,
          curve: AppMotion.outCurve,
        );
      });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (i, group) in widget.groups.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          _group(context, group),
        ],
      ],
    ),
  );

  Widget _group(BuildContext context, ResultsBannerStepGroup group) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.enrollmentBannerTabTray,
        borderRadius: BorderRadius.circular(
          AppDimensions.resultsFriseCellRadius + AppSpacing.xs,
        ),
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          children: [
            if (group.label != null)
              SizedBox(
                width: AppDimensions.resultsFriseGroupLabel * scale,
                child: Text(
                  group.label!,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            for (final (i, step) in group.steps.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              _Cell(
                key: step.key == widget.selectedKey ? _selected : null,
                step: step,
                minWidth: AppDimensions.resultsFriseCell * scale,
                selected: step.key == widget.selectedKey,
                onTap: step.pickable ? () => widget.onPick(step.key) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatefulWidget {
  final ResultsBannerStep step;
  final double minWidth;
  final bool selected;
  final VoidCallback? onTap;

  const _Cell({
    super.key,
    required this.step,
    required this.minWidth,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final on = widget.selected;
    final motion = resultsMotion(context);
    final duration = motion ? AppMotion.medium : Duration.zero;
    final radius = BorderRadius.circular(AppDimensions.resultsFriseCellRadius);
    final ink = on
        ? AppColors.bleuProfond
        : step.upcoming
        ? AppColors.kubaBannerOnMuted
        : AppColors.kubaBannerOn;
    final muted = on ? AppColors.bleuProfond : AppColors.kubaBannerOnMuted;
    final lifted = _hover && widget.onTap != null && !on && motion;
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      selected: on,
      label: step.semanticsLabel,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: duration,
          constraints: BoxConstraints(
            minWidth: widget.minWidth,
            minHeight: AppDimensions.resultsFriseCellHeight,
          ),
          transform: Matrix4.translationValues(
            0,
            lifted ? -AppDimensions.rtbCellLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: on
                ? AppColors.orDoux
                : step.upcoming
                ? Colors.transparent
                : AppColors.kubaBannerTile,
            borderRadius: radius,
          ),
          child: CustomPaint(
            foregroundPainter: step.upcoming && !on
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
                onTap: on ? null : widget.onTap,
                // « Examen » élargit sa case plutôt que d'être rogné.
                child: IntrinsicWidth(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + AppSpacing.xs / 2,
                      vertical: AppSpacing.tight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                step.code,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.resultsFriseCode.copyWith(
                                  color: ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              step.icon,
                              size: AppDimensions.resultsFriseIcon,
                              color: on ? AppColors.bleuProfond : step.iconInk,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        _Gauge(value: step.progress, on: on),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          step.footer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.coteGridScale.copyWith(
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Gauge extends StatelessWidget {
  final double value;
  final bool on;

  const _Gauge({required this.value, required this.on});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppDimensions.resultsFriseGauge),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: resultsMotion(context) ? AppMotion.layout : Duration.zero,
      curve: AppMotion.outCurve,
      builder: (context, v, _) => LinearProgressIndicator(
        value: v,
        minHeight: AppDimensions.resultsFriseGauge,
        color: on ? AppColors.bleuProfond : AppColors.resultsBannerWarning,
        backgroundColor: on
            ? AppColors.resultsFriseOnGoldTrack
            : AppColors.resultsFriseTrack,
      ),
    ),
  );
}
