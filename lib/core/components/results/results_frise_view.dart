import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_frise_cell.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un groupe de la frise : un trimestre, un semestre — ou le seul groupe,
/// sans titre, d'une frise d'étapes à plat.
@immutable
class ResultsFriseGroupData {
  /// Ce que le groupe désigne ; `null` : rien (étapes à plat).
  final String? key;

  /// Le titre se touche pour choisir le groupe.
  final bool pickable;
  final String? title;

  /// À droite du titre (« 62 % », « 48 % saisi »).
  final String trailing;
  final bool trailingMuted;
  final List<ResultsFriseCellData> cells;

  const ResultsFriseGroupData({
    this.key,
    this.pickable = false,
    this.title,
    required this.trailing,
    this.trailingMuted = false,
    required this.cells,
  });
}

/// La frise de l'année : un groupe par trimestre (ou semestre), une case par
/// période. La cible choisie est en or. Toucher une case ou un titre de
/// groupe le sélectionne.
class ResultsFriseView extends StatelessWidget {
  final List<ResultsFriseGroupData> groups;
  final String selectedKey;

  /// `null` : la frise se lit sans se toucher.
  final ValueChanged<String>? onPick;

  /// Montrée au-dessus des groupes (rythme mixte : « Primaire »).
  final String? caption;

  /// Les étapes à plat : le groupe unique ne s'éclaire pas.
  final bool flat;

  /// Les cases à venir en pointillés.
  final bool dashedUpcoming;

  /// Le rang du premier groupe dans la cascade d'entrée de la page.
  final int entranceIndex;

  /// La largeur sous laquelle une case passe à la ligne.
  final double cellMinWidth;

  const ResultsFriseView({
    super.key,
    required this.groups,
    required this.selectedKey,
    this.onPick,
    this.caption,
    this.flat = false,
    this.dashedUpcoming = false,
    this.entranceIndex = 2,
    this.cellMinWidth = AppDimensions.rtbCellMinWidth,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final children = [
          for (final (i, g) in groups.indexed)
            EteeloEntrance(
              index: entranceIndex + i,
              child: _Group(
                group: g,
                selectedKey: selectedKey,
                onPick: onPick,
                flat: flat,
                dashedUpcoming: dashedUpcoming,
                cellMinWidth: cellMinWidth,
              ),
            ),
        ];
        final body = stacked || children.length == 1
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, g) in children.indexed) ...[
                    if (i > 0) const SizedBox(height: AppDimensions.spacingS),
                    g,
                  ],
                ],
              )
            // Pas d'IntrinsicHeight : les cases se mesurent (LayoutBuilder).
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, g) in children.indexed) ...[
                    if (i > 0) const SizedBox(width: AppDimensions.spacingS),
                    Expanded(
                      flex: groups[i].cells.length.clamp(1, 6),
                      child: g,
                    ),
                  ],
                ],
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (caption != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spacingXS),
                child: Text(
                  caption!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            body,
          ],
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  final ResultsFriseGroupData group;
  final String selectedKey;
  final ValueChanged<String>? onPick;
  final bool flat;
  final bool dashedUpcoming;
  final double cellMinWidth;

  const _Group({
    required this.group,
    required this.selectedKey,
    required this.onPick,
    required this.flat,
    required this.dashedUpcoming,
    required this.cellMinWidth,
  });

  @override
  Widget build(BuildContext context) {
    final selected =
        group.key == selectedKey ||
        group.cells.any((c) => c.key == selectedKey);
    final pickable = onPick != null && group.key != null && group.pickable;
    final title = group.title;
    return AnimatedContainer(
      duration: resultsMotion(context) ? AppMotion.standard : Duration.zero,
      padding: const EdgeInsets.all(AppDimensions.rtbGroupPadding),
      decoration: BoxDecoration(
        color: selected && !flat
            ? AppColors.rtbGroupSelectedSurface
            : AppColors.rtbGroupSurface,
        borderRadius: BorderRadius.circular(AppDimensions.rtbGroupRadius),
        border: Border.all(
          color: selected && !flat
              ? AppColors.rtbGroupSelectedBorder
              : AppColors.rtbGroupBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            InkWell(
              onTap: pickable ? () => onPick!(group.key!) : null,
              borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight:
                      AppDimensions.minTouchTarget - AppDimensions.spacingM,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingXS,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.rtbGoldInk
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        group.trailing,
                        style: group.trailingMuted
                            ? AppTextStyles.body.copyWith(
                                color: AppColors.textSecondary,
                              )
                            : AppTextStyles.bodyStrong.copyWith(
                                color: AppColors.bleuProfond,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (title != null) const SizedBox(height: AppDimensions.spacingXS),
          LayoutBuilder(
            builder: (context, c) {
              // Une case garde sa largeur utile : au-delà, elles passent à
              // la ligne (étapes à plat, téléphone).
              final fit = (c.maxWidth / cellMinWidth).floor().clamp(1, 6);
              final perRow = group.cells.length.clamp(1, fit);
              final width =
                  (c.maxWidth - AppDimensions.spacingS * (perRow - 1)) / perRow;
              return Wrap(
                spacing: AppDimensions.spacingS,
                runSpacing: AppDimensions.spacingS,
                children: [
                  for (final cell in group.cells)
                    SizedBox(
                      width: width,
                      child: ResultsFriseCell(
                        cell: cell,
                        selected: cell.key == selectedKey,
                        dashedUpcoming: dashedUpcoming,
                        onPick: onPick != null && cell.pickable
                            ? () => onPick!(cell.key)
                            : null,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
