import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau sans chiffres : son titre seul, au-dessus d'une erreur, ou un
/// bloc sombre plein pendant le premier chargement ([loading]).
class ResultsHeroPlain extends StatelessWidget {
  final bool loading;

  const ResultsHeroPlain({super.key, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaBanner(
      stripe: false,
      goldFilet: true,
      side: AppDimensions.rdSide,
      child: SizedBox(
        height: loading ? AppDimensions.rdHeroLoading : null,
        child: loading
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.menuResultats,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: AppColors.orDoux,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.subMenuDashboard,
                      style: AppTypography.rdHeroTitleCompact.copyWith(
                        color: AppColors.kubaBannerOn,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
