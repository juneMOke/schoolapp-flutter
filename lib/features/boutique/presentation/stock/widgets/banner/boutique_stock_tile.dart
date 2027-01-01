import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une tuile du bandeau qui filtre la liste (R4) : cochée, elle porte un
/// contour or et une coche ; sinon une flèche.
class BoutiqueStockTile extends StatefulWidget {
  final IconData icon;
  final Color tone;
  final String label;
  final int value;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  const BoutiqueStockTile({
    super.key,
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  @override
  State<BoutiqueStockTile> createState() => _BoutiqueStockTileState();
}

class _BoutiqueStockTileState extends State<BoutiqueStockTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final lit = widget.selected || _hover;
    return Semantics(
      label: '${widget.label}, ${widget.value}, ${widget.detail}',
      selected: widget.selected,
      excludeSemantics: true,
      button: true,
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: EtPressable(
          onTap: widget.onTap,
          borderRadius: AppRadius.brLg,
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.medium),
            curve: AppMotion.easeOut,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.boutiqueStockTileMin,
            ),
            decoration: BoxDecoration(
              color: lit
                  ? AppColors.kubaBannerTileHover
                  : AppColors.kubaBannerTile,
              borderRadius: AppRadius.brLg,
              border: Border.all(
                color: widget.selected
                    ? AppColors.orDoux
                    : AppColors.calendarBannerTileBorder,
              ),
            ),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                PositionedDirectional(
                  start: 0,
                  top: AppSpacing.md,
                  bottom: AppSpacing.md,
                  width: AppDimensions.finFeesMarkerFilet,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.tone,
                      borderRadius: AppRadius.brPill,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: _content(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content() {
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              widget.icon,
              size: AppDimensions.finFeesMarkerIcon,
              color: widget.tone,
            ),
            const SizedBox(width: AppSpacing.tight),
            Expanded(
              child: Text(
                widget.label,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.kubaBannerOn,
                ),
              ),
            ),
            Icon(
              widget.selected
                  ? Icons.check_rounded
                  : Icons.arrow_forward_rounded,
              size: AppDimensions.finFeesMarkerArrow,
              color: widget.selected
                  ? AppColors.kubaBannerOn
                  : AppColors.kubaBannerOnMuted,
            ),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: EtCountUp(
            value: widget.value,
            format: (v) => '${v.round()}',
            style: AppTypography.headlineLarge.copyWith(
              color: AppColors.kubaBannerOn,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(widget.detail, style: muted),
      ],
    );
  }
}
