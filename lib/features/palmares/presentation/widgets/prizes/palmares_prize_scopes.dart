import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Prix décernés pour » : le niveau de la classe, son cycle, ou toute
/// l'école. Au téléphone, le libellé passe au-dessus et la bascule défile.
class PalmaresPrizeScopes extends StatelessWidget {
  final PalmaresPrizeScope value;
  final List<(PalmaresPrizeScope, String)> items;
  final ValueChanged<PalmaresPrizeScope> onChanged;

  const PalmaresPrizeScopes({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = ResultsHeroFrame.isNarrow(context);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.workspace_premium_outlined,
          size: AppDimensions.rdTabIcon - 2,
          color: AppColors.terreCuite,
        ),
        const SizedBox(width: AppSpacing.sm - 1),
        Flexible(
          child: Text(
            l10n.rpvAwardedFor,
            style: AppTypography.resultsBannerControl.copyWith(
              color: AppColors.bleuProfond,
            ),
          ),
        ),
      ],
    );
    final segments = ResultsBoardSegments<PalmaresPrizeScope>(
      value: value,
      items: items,
      onChanged: onChanged,
    );
    return ResultsBoardCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.rdTilePad,
        vertical: AppDimensions.rdFriseGap,
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicWidth(child: segments),
                ),
              ],
            )
          : Row(
              children: [
                label,
                const SizedBox(width: AppDimensions.rdFriseGap),
                Flexible(child: segments),
              ],
            ),
    );
  }
}
