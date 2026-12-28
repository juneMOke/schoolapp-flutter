import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile_parts.dart';

/// Une ligne chiffrée d'une tuile : la valeur, comptée depuis 0 (M1).
class BannerTileValue {
  final num value;
  final String Function(num value) format;

  const BannerTileValue(this.value, this.format);
}

/// Une étiquette de tuile (« compte séparé », « indicatif »).
class BannerTileTag {
  final String text;
  final Color fill;
  final Color ink;

  /// Le contour de l'étiquette ; `null` — le défaut — : sans contour.
  final Color? border;

  const BannerTileTag(
    this.text, {
    required this.fill,
    required this.ink,
    this.border,
  });
}

/// Une tuile du bandeau sombre (D1) : filet de couleur, libellé, montants
/// (un par ligne, jamais additionnés), détail et tendance. Cliquable, elle
/// se soulève au survol et sa flèche glisse (M2).
class BannerTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color accent;
  final List<BannerTileValue> values;
  final String? detail;
  final Widget? trend;

  /// Un détail à plusieurs encres (« −113 USD aujourd'hui »), à la place de
  /// [detail] ; `null` par défaut.
  final InlineSpan? detailSpan;

  /// Posé à droite des montants (une petite courbe) ; `null` par défaut.
  final Widget? aside;
  final BannerTileTag? tag;
  final VoidCallback? onTap;
  final String semanticsLabel;

  /// La flèche se voit au repos (mobile money, qui mène à une autre page) ;
  /// sinon elle n'apparaît qu'au survol, et jamais au doigt (M2).
  final bool restArrow;

  /// Se resserre à l'appui et se prend au clavier ; faux par défaut.
  final bool pressable;

  /// La flèche dans la ligne du libellé, toujours visible, et l'icône à la
  /// couleur du filet (Boutique) ; faux par défaut.
  final bool headArrow;

  /// Le filtre que la tuile pose est actif : la coche prend la place de la
  /// flèche, le contour s'éclaire. Faux par défaut.
  final bool selected;

  /// Lignes laissées au libellé avant l'ellipse.
  final int labelLines;

  /// Un libellé trop long se réduit au lieu de se couper (téléphone au texte
  /// agrandi). Faux par défaut.
  final bool fitLabel;

  const BannerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.values,
    required this.semanticsLabel,
    this.detail,
    this.trend,
    this.detailSpan,
    this.aside,
    this.tag,
    this.onTap,
    this.restArrow = false,
    this.pressable = false,
    this.headArrow = false,
    this.selected = false,
    this.labelLines = 1,
    this.fitLabel = false,
  });

  @override
  State<BannerTile> createState() => _BannerTileState();
}

class _BannerTileState extends State<BannerTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final motion = DashboardMotion.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final hovered = _hover && widget.onTap != null;
    final lift = hovered && !still;
    final arrow = widget.restArrow || hovered;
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
                color: widget.headArrow
                    ? widget.accent
                    : AppColors.kubaBannerOnMuted,
              ),
              const SizedBox(width: AppSpacing.tight),
              Expanded(
                child: widget.fitLabel
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(widget.label, maxLines: 1, style: muted),
                      )
                    : Text(
                        widget.label,
                        maxLines: widget.labelLines,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      ),
              ),
              if (widget.tag case final tag?) BannerTileTagPill(tag: tag),
              if (widget.headArrow && widget.onTap != null)
                Icon(
                  widget.selected
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
                  size: AppDimensions.detailMiniIconSize,
                  color: widget.selected
                      ? AppColors.orDoux
                      : AppColors.kubaBannerOnMuted,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (widget.aside case final aside?)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _values(motion),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                aside,
              ],
            )
          else
            ..._values(motion),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Flexible(
                // La flèche toujours visible se range au bout de la tuile.
                fit: widget.restArrow ? FlexFit.tight : FlexFit.loose,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (widget.detailSpan case final span?)
                      Text.rich(span, style: muted)
                    else if (widget.detail case final d?)
                      Text(d, style: muted),
                    ?widget.trend,
                  ],
                ),
              ),
              if (widget.onTap != null && !widget.headArrow)
                AnimatedOpacity(
                  opacity: arrow ? 1 : 0,
                  duration: still ? Duration.zero : AppMotion.medium,
                  child: AnimatedSlide(
                    offset: Offset(
                      lift || widget.restArrow
                          ? 0
                          : -AppDimensions.finDashTileArrowSlide /
                                AppDimensions.detailMiniIconSize,
                      0,
                    ),
                    duration: still ? Duration.zero : AppMotion.medium,
                    curve: AppMotion.easeOut,
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: AppDimensions.detailMiniIconSize,
                      color: AppColors.kubaBannerOnMuted,
                    ),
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
        color: hovered || widget.selected
            ? AppColors.kubaBannerTileHover
            : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: widget.selected
              ? AppColors.orDoux
              : AppColors.calendarBannerTileBorder,
        ),
        boxShadow: hovered ? AppElevation.shadowRaised : null,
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

    final pressable = widget.pressable && widget.onTap != null;
    return Semantics(
      button: widget.onTap != null,
      selected: widget.selected ? true : null,
      onTap: pressable ? widget.onTap : null,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        cursor: widget.onTap == null
            ? MouseCursor.defer
            : SystemMouseCursors.click,
        child: pressable
            ? EtPressable(
                onTap: widget.onTap,
                borderRadius: AppRadius.brMd,
                child: tile,
              )
            : GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onTap,
                child: tile,
              ),
      ),
    );
  }

  List<Widget> _values(DashboardMotion motion) => [
    for (final (i, v) in widget.values.indexed)
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        // Une ligne, toujours : sinon la hauteur intrinsèque compterait
        // un montant replié, et la tuile garderait un vide dessous.
        child: DefaultTextStyle.merge(
          maxLines: 1,
          softWrap: false,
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
      ),
  ];
}
