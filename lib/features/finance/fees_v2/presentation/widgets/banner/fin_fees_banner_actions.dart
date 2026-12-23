import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les boutons du bandeau. Par classe : « Imprimer pour les parents »
/// (contour) puis « Nouveau frais » (terre cuite) ; grille : « Nouveau
/// frais » (contour) puis « Imprimer la grille tarifaire » (terre cuite).
/// Hors ligne, ils restent visibles et grisés, avec l'indice ; sans le droit
/// d'écrire, « Nouveau frais » n'existe pas (Q1).
class FinFeesBannerActions extends StatelessWidget {
  final FinFeesView view;
  final bool online;
  final VoidCallback? onCreate;
  final VoidCallback? onPrint;

  const FinFeesBannerActions({
    super.key,
    required this.view,
    required this.online,
    required this.onCreate,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final grid = view == FinFeesView.grid;
    final create = onCreate == null
        ? null
        : KubaBannerAction(
            label: l10n.finFeesNewFee,
            icon: Icons.add_rounded,
            primary: !grid,
            height: AppDimensions.finFeesBannerButton,
            tooltip: online ? null : l10n.finFeesNeedsNetwork,
            onPressed: online ? onCreate : null,
          );
    final print = onPrint == null
        ? null
        : KubaBannerAction(
            label: grid ? l10n.finFeesPrintGrid : l10n.finFeesPrintClass,
            icon: Icons.print_outlined,
            primary: grid,
            height: AppDimensions.finFeesBannerButton,
            tooltip: online ? null : l10n.finFeesPrintNeedsNetwork,
            onPressed: online ? onPrint : null,
          );
    final ordered = grid ? [create, print] : [print, create];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [...ordered.nonNulls],
    );
  }
}
