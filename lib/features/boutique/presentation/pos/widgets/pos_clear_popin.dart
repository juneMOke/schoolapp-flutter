import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Vider le panier ? » : rend `true` pour vider. Le bouton est à côté du
/// total, un appui de trop effacerait la vente en cours.
Future<bool> confirmClearCart(BuildContext context, int articleCount) async =>
    await showKubaPopin<bool>(context, _ClearPopin(articleCount)) ?? false;

class _ClearPopin extends StatelessWidget {
  final int articleCount;

  const _ClearPopin(this.articleCount);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.boutiquePosTitle,
      title: l10n.boutiquePosClearTitle,
      danger: true,
      width: AppDimensions.finCollectAbandonWidth,
      body: KubaPopinCard(
        child: Text(
          l10n.boutiquePosClearBody(l10n.boutiquePosArticles(articleCount)),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
      actions: [
        KubaButton(
          label: l10n.boutiquePosClearKeep,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: l10n.boutiquePosClear,
          icon: Icons.delete_outline_rounded,
          tone: KubaButtonTone.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
