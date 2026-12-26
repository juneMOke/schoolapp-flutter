import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un chiffre d'une tuile ; le premier est en grand.
class ExpenseTileFigure {
  final int value;
  final String Function(int value) format;

  const ExpenseTileFigure(this.value, this.format);

  static List<ExpenseTileFigure> amounts(Map<String, ExpenseTally>? sums) => [
    for (final currency in ExpenseTiles.currencies)
      ExpenseTileFigure(
        sums?[currency]?.amountInCents ?? 0,
        (v) => ExpenseRegisterLabels.amount(v, currency),
      ),
  ];

  static List<ExpenseTileFigure> count(int value) => [
    ExpenseTileFigure(value, (v) => '$v'),
  ];
}

/// La face d'une tuile du bandeau. Active : fond plus clair, bord or, coche ;
/// au repos, une flèche si elle mène quelque part.
class ExpenseTileFace extends StatefulWidget {
  final IconData icon;
  final Color edge;
  final String label;
  final List<ExpenseTileFigure> figures;
  final String detail;

  /// Une réserve sur le chiffre : « hors totaux ».
  final String? tag;

  /// Ce qui alarme, à la suite du détail : « 7 signalées ».
  final String? alert;
  final bool active;

  /// Les deux chiffres en grand : le Tableau de bord.
  final bool large;
  final VoidCallback? onTap;

  const ExpenseTileFace({
    super.key,
    required this.icon,
    required this.edge,
    required this.label,
    required this.figures,
    required this.detail,
    this.tag,
    this.alert,
    this.active = false,
    this.large = false,
    this.onTap,
  });

  @override
  State<ExpenseTileFace> createState() => _ExpenseTileFaceState();
}

class _ExpenseTileFaceState extends State<ExpenseTileFace> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = MediaQuery.disableAnimationsOf(context);
    final label = widget.label;
    final edge = widget.edge;
    final muted = AppTypography.depMicro.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final narrow = ExpenseLayout.isNarrow(context);
    final lifted = _hover && !still && widget.onTap != null;

    final name = Text(
      label,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.depControl.copyWith(
        color: AppColors.kubaBannerOnMuted,
      ),
    );
    final tag = widget.tag;
    final tagged = tag == null
        ? null
        : Wrap(
            spacing: AppSpacing.tight,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              name,
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.tight,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.brPill,
                  border: Border.all(color: edge),
                ),
                child: Text(
                  tag,
                  style: AppTypography.labelSmall.copyWith(color: edge),
                ),
              ),
            ],
          );

    final face = AnimatedContainer(
      duration: still ? Duration.zero : AppMotion.standard,
      curve: AppMotion.outCurve,
      transform: Matrix4.translationValues(
        0,
        lifted ? -AppDimensions.depTileHoverRise : 0,
        0,
      ),
      constraints: const BoxConstraints(
        minHeight: AppDimensions.depTileMinHeight,
      ),
      decoration: BoxDecoration(
        color: widget.active
            ? AppColors.depTileActive
            : lifted
            ? AppColors.kubaBannerTileHover
            : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: widget.active
              ? AppColors.orDoux
              : AppColors.calendarBannerTileBorder,
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: AppSpacing.md,
            bottom: AppSpacing.md,
            child: Container(
              width: AppDimensions.depTileEdge,
              decoration: BoxDecoration(
                color: edge,
                borderRadius: AppRadius.brPill,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              narrow ? AppSpacing.gridGap : AppDimensions.depTilePadH,
              narrow ? AppSpacing.sm + 2 : AppSpacing.md,
              narrow ? AppSpacing.md : AppSpacing.gridGap,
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
                      size: AppDimensions.depTileIcon,
                      color: edge,
                    ),
                    const SizedBox(width: AppSpacing.tight),
                    Expanded(child: tagged ?? name),
                    if (widget.active || widget.onTap != null)
                      Icon(
                        widget.active
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        size: AppDimensions.depTileIcon,
                        color: widget.active
                            ? AppColors.orDoux
                            : AppColors.kubaBannerOnMuted,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final (i, figure) in widget.figures.indexed)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: EtCountUp(
                      value: figure.value,
                      format: (v) => figure.format(v.round()),
                      style:
                          (i == 0
                                  ? AppTypography.depTileFigure
                                  : AppTypography.depTileFigureNext)
                              .copyWith(
                                color: AppColors.kubaBannerOn,
                                fontSize: widget.figures.length == 1
                                    ? (narrow ? 22 : 27)
                                    : widget.large
                                    ? (i == 0 ? 26 : 22)
                                    : narrow
                                    ? (i == 0 ? 17 : 14.5)
                                    : null,
                              ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.tight),
                Text.rich(
                  TextSpan(
                    text: widget.detail,
                    children: [
                      if (widget.alert case final alert?)
                        TextSpan(
                          text: ' · $alert',
                          style: const TextStyle(
                            color: AppColors.depTilePending,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                  style: muted,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Semantics(
      selected: widget.active,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: EtPressable(
          onTap: widget.onTap,
          borderRadius: AppRadius.brMd,
          semanticLabel: l10n.depRegTileA11y(
            label,
            [
              for (final figure in widget.figures) figure.format(figure.value),
            ].join(' + '),
            [widget.detail, ?widget.tag, ?widget.alert].join(' · '),
          ),
          child: ExcludeSemantics(child: face),
        ),
      ),
    );
  }
}
