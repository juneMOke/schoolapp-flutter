import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une ligne chiffrée d'une tuile : la valeur, comptée depuis 0 (M1).
class FinDashTileValue {
  final num value;
  final String Function(num value) format;

  const FinDashTileValue(this.value, this.format);
}

/// Une étiquette de tuile (« compte séparé », « indicatif »).
class FinDashTileTag {
  final String text;
  final Color fill;
  final Color ink;

  const FinDashTileTag(this.text, {required this.fill, required this.ink});
}

/// Une tuile du bandeau sombre (D1) : filet de couleur, libellé, montants
/// (un par ligne, jamais additionnés), détail et tendance. Cliquable, elle
/// se soulève au survol et sa flèche glisse (M2).
class FinDashTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final List<FinDashTileValue> values;
  final String? detail;
  final Widget? trend;
  final FinDashTileTag? tag;
  final VoidCallback? onTap;
  final String semanticsLabel;

  const FinDashTile({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.values,
    required this.semanticsLabel,
    this.detail,
    this.trend,
    this.tag,
    this.onTap,
  });

  @override
  State<FinDashTile> createState() => _FinDashTileState();
}

class _FinDashTileState extends State<FinDashTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final motion = DashboardMotion.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final lift = _hover && widget.onTap != null && !still;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );

    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                widget.icon,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.kubaBannerOnMuted,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
              if (widget.tag case final tag?) _Tag(tag: tag),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final (i, v) in widget.values.indexed)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: EtCountUp(
                value: v.value,
                format: v.format,
                duration: motion.figuresMove ? motion.count : Duration.zero,
                style:
                    (i == 0
                            ? AppTypography.headlineLarge
                            : AppTypography.titleLarge)
                        .copyWith(
                          color: AppColors.kubaBannerOn,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Flexible(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (widget.detail case final d?) Text(d, style: muted),
                    ?widget.trend,
                  ],
                ),
              ),
              if (widget.onTap != null)
                AnimatedSlide(
                  offset: Offset(
                    lift ? AppDimensions.finDashTileArrowSlide / 16 : 0,
                    0,
                  ),
                  duration: AppMotion.standard,
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: AppDimensions.detailMiniIconSize,
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    final tile = AnimatedContainer(
      duration: still ? Duration.zero : AppMotion.standard,
      curve: AppMotion.outCurve,
      transform: Matrix4.translationValues(
        0,
        lift ? -AppDimensions.finDashTileHoverRise : 0,
        0,
      ),
      constraints: const BoxConstraints(
        minHeight: AppDimensions.finDashTileMinHeight,
      ),
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: AppSpacing.md,
            bottom: AppSpacing.md,
            child: Container(
              width: AppDimensions.finDashTileAccent,
              decoration: BoxDecoration(
                color: widget.accent,
                borderRadius: AppRadius.brPill,
              ),
            ),
          ),
          body,
        ],
      ),
    );

    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: widget.onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: tile,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final FinDashTileTag tag;

  const _Tag({required this.tag});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: tag.fill, borderRadius: AppRadius.brPill),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Text(
        tag.text,
        style: AppTypography.labelSmall.copyWith(color: tag.ink),
      ),
    ),
  );
}

/// La tendance d'une caisse (« ↗ +19 % ») sur le bandeau.
class FinDashTrendPill extends StatelessWidget {
  final int percent;
  final String text;

  const FinDashTrendPill({
    super.key,
    required this.percent,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final up = percent >= 0;
    final ink = up
        ? AppColors.finDashTrendUpInk
        : AppColors.finDashTrendDownInk;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: up
            ? AppColors.finDashTrendUpFill
            : AppColors.finDashTrendDownFill,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              size: AppDimensions.detailMiniIconSize,
              color: ink,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              text,
              style: AppTypography.labelSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
