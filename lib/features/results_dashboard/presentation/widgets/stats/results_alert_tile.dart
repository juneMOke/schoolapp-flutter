import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

class ResultsAlertTile extends StatefulWidget {
  /// Une seule ligne : médaillon, texte, nombre — sans le lien écrit.
  final bool compact;
  final IconData icon;
  final Color ink;
  final Color fill;
  final Color line;
  final int? count;
  final String title;
  final String text;
  final String link;
  final VoidCallback? onTap;

  const ResultsAlertTile({
    super.key,
    required this.compact,
    required this.icon,
    required this.ink,
    required this.fill,
    required this.line,
    required this.title,
    required this.text,
    required this.link,
    required this.onTap,
    this.count,
  });

  @override
  State<ResultsAlertTile> createState() => _AlertState();
}

class _AlertState extends State<ResultsAlertTile> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final live = widget.onTap != null;
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.rdTileRadius),
    );
    final medallion = Container(
      width: AppDimensions.rdStatMedallion,
      height: AppDimensions.rdStatMedallion,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.rdMedallionRadius),
      ),
      child: Icon(
        widget.icon,
        size: AppDimensions.rdMedallionIcon,
        color: widget.ink,
      ),
    );
    final count = widget.count == null
        ? null
        : ResultsCount(
            value: widget.count!.toDouble(),
            format: (v) => '${v.round()}',
            style: AppTypography.rdRingFigure.copyWith(
              fontSize: widget.compact
                  ? AppTypography.rdStatFigure.fontSize
                  : AppTypography.rdHeroTitle.fontSize,
              color: widget.ink,
            ),
          );
    final words = [
      Text(
        widget.title,
        style: AppTypography.titleSmall.copyWith(
          color: AppColors.bleuProfond,
          fontWeight: FontWeight.w600,
        ),
      ),
      if (widget.text.isNotEmpty)
        Text(
          widget.text,
          style: AppTypography.rdCardNote.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ];
    final card = Material(
      color: widget.fill,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: _focus ? AppColors.orDoux : widget.line,
          width: _focus ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: widget.onTap,
        onFocusChange: (v) => setState(() => _focus = v),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: widget.compact ? 0 : AppDimensions.rdAlertHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.rdTilePad),
            child: widget.compact
                ? Row(
                    children: [
                      medallion,
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: words,
                        ),
                      ),
                      if (count != null) ...[
                        const SizedBox(width: AppSpacing.md),
                        count,
                      ],
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [medallion, const Spacer(), ?count]),
                      const SizedBox(height: AppSpacing.sm),
                      ...words,
                      if (live) ...[
                        const SizedBox(height: AppSpacing.tight),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                widget.link,
                                style: AppTypography.resultsBannerControl
                                    .copyWith(color: AppColors.bleuArdoise),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.tight),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: AppDimensions.rdTilePad,
                              color: AppColors.bleuArdoise,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
    return Semantics(
      button: live,
      child: live
          ? EtHoverLift(borderRadius: radius, builder: (_, _) => card)
          : card,
    );
  }
}
