import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Ce qu'une case de la frise montre : chaque écran la remplit (moyenne et
/// réussite au tableau de bord, % saisi à la saisie des notes).
@immutable
class ResultsFriseCellData {
  /// Ce que la case désigne quand on la touche.
  final String key;

  /// « P3 », « Examen ».
  final String code;
  final String semanticsLabel;

  /// La valeur en grand (« 91% ») ; `null` : « — ».
  final double? value;
  final String Function(double value) format;

  /// La jauge, sur 100.
  final double? gauge;
  final Color gaugeColor;

  /// La ligne du bas (« Clôturée », « 62% réussite »).
  final String footer;
  final IconData icon;
  final Color iconInk;

  /// Pas encore ouverte : grisée, en pointillés si le groupe le veut.
  final bool upcoming;

  /// Un examen : la case est posée sur le sable.
  final bool sand;
  final bool pickable;

  const ResultsFriseCellData({
    required this.key,
    required this.code,
    required this.semanticsLabel,
    required this.value,
    required this.format,
    required this.gauge,
    required this.gaugeColor,
    required this.footer,
    required this.icon,
    required this.iconInk,
    this.upcoming = false,
    this.sand = false,
    this.pickable = false,
  });
}

/// Une case de la frise : code, statut, valeur, jauge, ligne du bas. La case
/// choisie est en or ; survolée, elle se soulève.
class ResultsFriseCell extends StatefulWidget {
  final ResultsFriseCellData cell;
  final bool selected;
  final VoidCallback? onPick;

  /// Une case à venir se dessine en pointillés (saisie des notes).
  final bool dashedUpcoming;

  const ResultsFriseCell({
    super.key,
    required this.cell,
    required this.selected,
    this.onPick,
    this.dashedUpcoming = false,
  });

  @override
  State<ResultsFriseCell> createState() => _ResultsFriseCellState();
}

class _ResultsFriseCellState extends State<ResultsFriseCell> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cell = widget.cell;
    final on = widget.selected;
    final upcoming = cell.upcoming;
    final motion = resultsMotion(context);
    final lift = on || (_hover && widget.onPick != null);
    final dashed = upcoming && widget.dashedUpcoming && !on;
    final radius = BorderRadius.circular(AppDimensions.rtbCellRadius);
    final muted = upcoming && widget.dashedUpcoming;
    final Color surface = on
        ? AppColors.orDoux
        : upcoming
        ? AppColors.rtbGroupSurface
        : cell.sand
        ? AppColors.rtbExamSurface
        : AppColors.surfaceRaised;
    final content = Padding(
      padding: const EdgeInsets.all(
        AppDimensions.spacingS + AppDimensions.spacingXS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  cell.code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: muted ? AppColors.textMuted : AppColors.bleuProfond,
                  ),
                ),
              ),
              Icon(
                cell.icon,
                size: AppDimensions.rtbStatusIcon,
                color: on ? AppColors.bleuProfond : cell.iconInk,
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          ResultsCount(
            value: cell.value,
            format: cell.format,
            style: AppTextStyles.sectionTitle.copyWith(
              fontWeight: FontWeight.w700,
              color: cell.value == null || muted
                  ? AppColors.textMuted
                  : AppColors.bleuProfond,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          ResultsGauge(
            percent: cell.gauge,
            color: on ? AppColors.bleuProfond : cell.gaugeColor,
          ),
          const SizedBox(height: AppDimensions.spacingXS),
          Text(
            cell.footer,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: on ? AppColors.bleuProfond : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: widget.onPick != null,
      selected: on,
      label: cell.semanticsLabel,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: AnimatedContainer(
          duration: motion ? AppMotion.standard : Duration.zero,
          curve: AppMotion.outCurve,
          transform: Matrix4.translationValues(
            0,
            lift ? -AppDimensions.rtbCellLift : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: radius,
            border: dashed
                ? null
                : Border.all(
                    color: on
                        ? AppColors.rtbCellSelectedBorder
                        : upcoming
                        ? AppColors.rtbCellUpcomingBorder
                        : _hover && widget.onPick != null
                        ? AppColors.rtbCellHoverBorder
                        : cell.sand
                        ? AppColors.rtbExamBorder
                        : AppColors.rtbCellBorder,
                  ),
            boxShadow: on
                ? const [
                    BoxShadow(
                      color: AppColors.rtbSelectedShadow,
                      blurRadius: AppDimensions.spacingM,
                      offset: Offset(0, AppDimensions.spacingS),
                    ),
                  ]
                : null,
          ),
          child: CustomPaint(
            foregroundPainter: dashed
                ? DashedRRectPainter(
                    color: AppColors.rtbCellUpcomingBorder,
                    borderRadius: radius,
                    strokeWidth: AppDimensions.rtbDashStroke,
                    dash: AppDimensions.rtbDash,
                    gap: AppDimensions.rtbDashGap,
                  )
                : null,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPick,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.rtbCellMinHeight,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
