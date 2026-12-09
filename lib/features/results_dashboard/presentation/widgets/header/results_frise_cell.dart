import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une case de la frise : numéro, statut, moyenne, jauge de réussite. La
/// case choisie est en or ; survolée, elle se soulève.
class ResultsFriseCell extends StatefulWidget {
  final ResultsFriseCase cell;
  final bool selected;
  final VoidCallback? onPick;

  const ResultsFriseCell({
    super.key,
    required this.cell,
    required this.selected,
    this.onPick,
  });

  @override
  State<ResultsFriseCell> createState() => _ResultsFriseCellState();
}

class _ResultsFriseCellState extends State<ResultsFriseCell> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cell = widget.cell;
    final on = widget.selected;
    final upcoming = cell.statut == ResultsStatut.aVenir;
    final motion = resultsMotion(context);
    final lift = on || (_hover && widget.onPick != null);
    final statusLine = switch (cell.statut) {
      ResultsStatut.aVenir => l10n.rtbFriseUpcoming,
      ResultsStatut.enCours =>
        cell.tauxReussite == null
            ? l10n.rtbStatutCurrent
            : l10n.rtbFriseRateCurrent(ResultsFormat.whole(cell.tauxReussite)),
      _ =>
        cell.tauxReussite == null
            ? '—'
            : l10n.rtbFriseRate(ResultsFormat.whole(cell.tauxReussite)),
    };
    final gaugeColor = on
        ? AppColors.bleuProfond
        : cell.statut == ResultsStatut.enCours
        ? AppColors.warning
        : AppColors.vertSavane;
    return Semantics(
      button: widget.onPick != null,
      selected: on,
      label: '${cell.libelle}, ${ResultsFormat.statut(l10n, cell.statut)}',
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
            color: on
                ? AppColors.orDoux
                : upcoming
                ? AppColors.rtbGroupSurface
                : AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
            border: Border.all(
              color: on
                  ? AppColors.rtbCellSelectedBorder
                  : upcoming
                  ? AppColors.rtbCellUpcomingBorder
                  : _hover && widget.onPick != null
                  ? AppColors.rtbCellHoverBorder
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
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onPick,
              borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.rtbCellMinHeight,
                ),
                child: Padding(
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
                              style: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.bleuProfond,
                              ),
                            ),
                          ),
                          Icon(
                            ResultsFormat.statutIcon(cell.statut),
                            size: AppDimensions.rtbStatusIcon,
                            color: on
                                ? AppColors.bleuProfond
                                : ResultsFormat.statutColors(cell.statut).$1,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacingXS),
                      Text(
                        cell.moyenne == null
                            ? '—'
                            : '${ResultsFormat.whole(cell.moyenne)}%',
                        style: AppTextStyles.sectionTitle.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cell.moyenne == null
                              ? AppColors.textMuted
                              : AppColors.bleuProfond,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXS),
                      ResultsGauge(
                        percent: cell.tauxReussite,
                        color: gaugeColor,
                      ),
                      const SizedBox(height: AppDimensions.spacingXS),
                      Text(
                        statusLine,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: on
                              ? AppColors.bleuProfond
                              : AppColors.textMuted,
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
    );
  }
}
