import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_stepper.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';

/// Une taille : ce qui reste, ce que le panier en tient déjà, et le compteur.
class PosAddSizeRow extends StatelessWidget {
  final BoutiqueArticle article;
  final BoutiqueStock stock;

  /// `null` : article sans taille.
  final String? size;
  final int picked;
  final int inCart;
  final ValueChanged<int> onPicked;

  const PosAddSizeRow({
    super.key,
    required this.article,
    required this.stock,
    required this.size,
    required this.picked,
    required this.inCart,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = this.size;
    final label = size == null ? article.label : articleSizeText(l10n, size);
    final available = PosText.availability(
      article,
      stock,
      l10n,
      size: size,
      inCart: inCart,
      picked: picked,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      if (available case (final text, final EtTone tone))
                        TextSpan(
                          text: text,
                          style: TextStyle(color: tone.strong),
                        ),
                      if (inCart > 0)
                        TextSpan(
                          text:
                              '${available == null ? '' : ' · '}'
                              '${l10n.boutiquePosInCart(inCart)}',
                        ),
                    ],
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          BoutiqueStepper(
            value: picked,
            semanticLabel: label,
            onChanged: onPicked,
          ),
        ],
      ),
    );
  }
}
