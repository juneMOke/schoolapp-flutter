import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_rank_badge.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_rows.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/list/bulletins_row_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de la liste en carte, au téléphone.
class BulletinsCard extends StatelessWidget {
  final BulletinRow row;
  final int? seuil;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const BulletinsCard({
    super.key,
    required this.row,
    required this.seuil,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingS),
      decoration: BoxDecoration(
        color: selected ? AppColors.rtbSelectionBand : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingS),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: selected,
                  onChanged: (_) => onToggle(),
                  semanticLabel: l10n.bulletinsSelectStudent(row.nom),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ResultsRankBadge(place: row.place),
                          const SizedBox(width: AppDimensions.spacingS),
                          Expanded(
                            child: BulletinsStudentCell(row: row, nameLines: 2),
                          ),
                          const SizedBox(width: AppDimensions.spacingS),
                          BulletinsPercentText(row: row, seuil: seuil),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacingS),
                      Wrap(
                        spacing: AppDimensions.spacingS,
                        runSpacing: AppDimensions.spacingXS,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          BulletinsStatePill(row: row),
                          if (row.scelle) BulletinsNumberText(row: row),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
