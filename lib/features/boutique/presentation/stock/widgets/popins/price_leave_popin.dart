import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Quitter la saisie des prix avec des changements. Rend `true` pour les
/// abandonner.
class PriceLeavePopin extends StatelessWidget {
  final int changes;

  const PriceLeavePopin({super.key, required this.changes});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.boutiqueStockTabPrices,
      title: l10n.boutiqueStockLeaveTitle,
      width: AppDimensions.boutiqueStockGesturePopin,
      body: Text(
        changes == 0
            ? l10n.boutiqueStockLeaveInvalid
            : l10n.boutiqueStockLeaveMessage(changes),
        style: AppTypography.bodyMedium.copyWith(color: AppColors.financeInk),
      ),
      actions: [
        KubaButton(
          label: l10n.boutiqueStockLeaveStay,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: l10n.boutiqueStockLeaveDiscard,
          icon: Icons.undo_rounded,
          tone: KubaButtonTone.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
