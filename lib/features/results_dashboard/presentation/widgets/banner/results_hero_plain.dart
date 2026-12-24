import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau sans chiffres : son titre seul, au-dessus d'une erreur, ou un
/// bloc sombre plein pendant le premier chargement ([loading]).
class ResultsHeroPlain extends StatelessWidget {
  final bool loading;

  /// Le titre de la page ; celui du tableau de bord sans lui.
  final String? title;

  const ResultsHeroPlain({super.key, this.loading = false, this.title});

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const KubaBanner(
        stripe: false,
        goldFilet: true,
        side: AppDimensions.rdSide,
        child: SizedBox(
          width: double.infinity,
          height: AppDimensions.rdHeroLoading,
        ),
      );
    }
    final l10n = AppLocalizations.of(context)!;
    return ResultsBoardText(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.menuResultats.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.rdAlmostInk,
              letterSpacing: 1.2,
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              title ?? l10n.subMenuDashboard,
              style: AppTypography.rdHeroTitleCompact.copyWith(
                color: AppColors.bleuProfond,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
