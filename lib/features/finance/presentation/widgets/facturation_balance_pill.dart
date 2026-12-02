import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// État du solde affiché dans l'AppBar sombre (spec §06).
///
/// Dû → icône rouge + « {solde} dû ». À jour → icône verte + « À jour ».
///
/// **Une étiquette, pas une pastille** (audit FAC-06) : bordée et arrondie,
/// elle avait l'air d'un bouton et ne faisait rien. Sans cadre, elle se lit
/// comme un état ; le détail est dans les tuiles de la page.
class FacturationBalancePill extends StatelessWidget {
  final bool hasBalance;
  final String label;

  const FacturationBalancePill({
    super.key,
    required this.hasBalance,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasBalance
                ? Icons.account_balance_wallet_outlined
                : Icons.check_circle_outline,
            size: AppDimensions.detailMiniIconSize,
            // Teintes éclaircies : sur l'AppBar sombre, le rouge et le vert
            // de la page tomberaient sous 3:1 (WCAG 1.4.11).
            color: hasBalance
                ? AppColors.feeStatusDueOnDark
                : AppColors.feeStatusPaidOnDark,
          ),
          const SizedBox(width: AppDimensions.spacingXS),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
