import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/header/results_frise_cell.dart';

/// La frise de l'année (spec §4.8) : un groupe par trimestre (ou semestre)
/// avec sa moyenne ; une case par période — numéro, statut, moyenne, jauge de
/// réussite. La cible choisie est en or ; une case à venir, en pointillés.
/// Toucher une case ou un titre de groupe le sélectionne (I3).
class ResultsFriseView extends StatelessWidget {
  final ResultsFrise frise;
  final String selectedKey;

  /// `null` : la frise se lit sans se toucher (rythme mixte à l'école).
  final ValueChanged<String>? onPick;

  /// Montrée au-dessus des groupes en rythme mixte (« Primaire »).
  final String? caption;

  const ResultsFriseView({
    super.key,
    required this.frise,
    required this.selectedKey,
    this.onPick,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final groups = [
          for (final (i, g) in frise.groupes.indexed)
            EteeloEntrance(
              index: 2 + i,
              child: _Group(
                group: g,
                selectedKey: selectedKey,
                onPick: onPick,
                flat: frise.isFlat,
              ),
            ),
        ];
        final body = stacked || groups.length == 1
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, g) in groups.indexed) ...[
                    if (i > 0) const SizedBox(height: AppDimensions.spacingS),
                    g,
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, g) in groups.indexed) ...[
                    if (i > 0) const SizedBox(width: AppDimensions.spacingS),
                    Expanded(
                      flex: frise.groupes[i].cases.length.clamp(1, 6),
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
  final ResultsFriseGroup group;
  final String selectedKey;
  final ValueChanged<String>? onPick;
  final bool flat;

  const _Group({
    required this.group,
    required this.selectedKey,
    required this.onPick,
    required this.flat,
  });

  @override
  Widget build(BuildContext context) {
    final selected =
        group.cibleKey == selectedKey ||
        group.cases.any((c) => c.cibleKey == selectedKey);
    final pickable =
        onPick != null && group.cibleKey != null && group.selectionnable;
    final title = group.libelle;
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
              onTap: pickable ? () => onPick!(group.cibleKey!) : null,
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
                        group.moyenne == null
                            ? '—'
                            : '${ResultsFormat.whole(group.moyenne)} %',
                        style: AppTextStyles.bodyStrong.copyWith(
                          color: group.moyenne == null
                              ? AppColors.textMuted
                              : AppColors.bleuProfond,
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
              final fit = (c.maxWidth / AppDimensions.rtbCellMinWidth)
                  .floor()
                  .clamp(1, 6);
              final perRow = group.cases.length.clamp(1, fit);
              final width =
                  (c.maxWidth - AppDimensions.spacingS * (perRow - 1)) / perRow;
              return Wrap(
                spacing: AppDimensions.spacingS,
                runSpacing: AppDimensions.spacingS,
                children: [
                  for (final cell in group.cases)
                    SizedBox(
                      width: width,
                      child: ResultsFriseCell(
                        cell: cell,
                        selected: cell.cibleKey == selectedKey,
                        onPick: onPick != null && cell.selectionnable
                            ? () => onPick!(cell.cibleKey)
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
