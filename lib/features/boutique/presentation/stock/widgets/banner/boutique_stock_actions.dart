import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_gestures.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les boutons du bandeau, selon l'onglet et le compte. Un catalogue vide n'a
/// rien à recevoir ni à compter : seul « Nouvel article » reste, en avant
/// (Q6).
class BoutiqueStockActions extends StatelessWidget {
  final BoutiqueStockTab tab;
  final bool catalogEmpty;

  /// Les prix sont en cours de saisie : les gestes sont dans la barre du bas.
  final bool editingPrices;
  final double pageWidth;
  final BoutiqueStockGestures gestures;

  const BoutiqueStockActions({
    super.key,
    required this.tab,
    required this.catalogEmpty,
    required this.editingPrices,
    required this.pageWidth,
    required this.gestures,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final phone = pageWidth < AppBreakpoints.dataTableCardsMax;
    final g = gestures;
    KubaBannerAction action(
      String label,
      IconData icon,
      VoidCallback? onPressed, {
      bool primary = false,
      bool needsNetwork = true,
    }) {
      final blocked = needsNetwork && !g.online;
      return KubaBannerAction(
        label: label,
        icon: icon,
        primary: primary,
        height: phone ? null : AppDimensions.finFeesBannerButton,
        tooltip: blocked ? l10n.boutiqueStockNeedsNetwork : null,
        onPressed: blocked ? null : onPressed,
      );
    }

    final prices = tab == BoutiqueStockTab.prices;
    final receive = g.receive;
    final count = g.count;
    final buttons = <Widget>[
      if (g.print != null && !catalogEmpty)
        action(
          g.printing
              ? l10n.boutiqueStockCatalogPreparing
              : l10n.boutiqueStockActionCatalog,
          Icons.print_outlined,
          g.printing ? null : g.print,
        ),
      if (prices) ...[
        if (g.editPrices != null && !editingPrices && !catalogEmpty)
          action(
            l10n.boutiqueStockActionPrices,
            Icons.edit_outlined,
            g.editPrices,
            primary: true,
          ),
      ] else ...[
        if (g.create != null)
          action(
            l10n.boutiqueStockActionNew,
            Icons.add_rounded,
            g.create,
            primary: catalogEmpty,
          ),
        if (count != null && !catalogEmpty)
          action(
            l10n.boutiqueStockActionInventory,
            Icons.checklist_rounded,
            () => count(null),
            needsNetwork: false,
          ),
        if (receive != null && !catalogEmpty)
          action(
            l10n.boutiqueStockActionReception,
            Icons.download_rounded,
            () => receive(null),
            primary: true,
            needsNetwork: false,
          ),
      ],
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: pageWidth >= AppBreakpoints.sideBySideMin
          ? WrapAlignment.end
          : WrapAlignment.start,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: buttons,
    );
  }
}
