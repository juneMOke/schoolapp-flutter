import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied : les deux papiers à gauche, l'annulation à droite.
class ShopSaleFoot extends StatefulWidget {
  final ShopSaleSheet sheet;
  final bool canCancel;
  final bool cancelOpen;
  final bool cancelling;
  final Future<void> Function(BuildContext context) onTicket;
  final Future<void> Function(BuildContext context, ShopSaleSheet sheet)
  onReceipt;
  final ValueChanged<bool> onCancelOpen;

  /// `null` : le motif manque.
  final VoidCallback? onConfirm;

  const ShopSaleFoot({
    super.key,
    required this.sheet,
    required this.canCancel,
    required this.cancelOpen,
    required this.cancelling,
    required this.onTicket,
    required this.onReceipt,
    required this.onCancelOpen,
    required this.onConfirm,
  });

  @override
  State<ShopSaleFoot> createState() => _ShopSaleFootState();
}

enum _Paper { ticket, receipt }

class _ShopSaleFootState extends State<ShopSaleFoot> {
  _Paper? _busy;

  Future<void> _run(_Paper paper, Future<void> Function() action) async {
    if (_busy != null) return;
    setState(() => _busy = paper);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final papers = [
      KubaButton(
        label: l10n.shopSaleTicket,
        icon: Icons.print_outlined,
        tone: KubaButtonTone.outline,
        busy: _busy == _Paper.ticket,
        // Annulée, la vente n'a plus de ticket valable.
        onPressed: widget.sheet.isCancelled
            ? null
            : () => _run(_Paper.ticket, () => widget.onTicket(context)),
      ),
      // Le reçu scellé vit sur le serveur.
      KubaButton(
        label: l10n.shopSaleReceipt,
        icon: Icons.description_outlined,
        tone: KubaButtonTone.outline,
        busy: _busy == _Paper.receipt,
        onPressed: widget.sheet.fromDevice
            ? null
            : () => _run(
                _Paper.receipt,
                () => widget.onReceipt(context, widget.sheet),
              ),
      ),
    ];
    final cancel = !widget.canCancel
        ? const <Widget>[]
        : widget.cancelOpen
        ? [
            KubaButton(
              label: l10n.shopSaleCancelBack,
              tone: KubaButtonTone.outline,
              onPressed: widget.cancelling
                  ? null
                  : () => widget.onCancelOpen(false),
            ),
            KubaButton(
              label: l10n.shopSaleCancelConfirm,
              icon: Icons.block_rounded,
              tone: KubaButtonTone.danger,
              busy: widget.cancelling,
              onPressed: widget.onConfirm,
            ),
          ]
        : [
            KubaButton(
              label: l10n.shopSaleCancel,
              icon: Icons.block_rounded,
              tone: KubaButtonTone.outline,
              onPressed: () => widget.onCancelOpen(true),
            ),
          ];
    Widget group(List<Widget> children) => Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: children,
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Étroite, la fiche garde la place pour le motif : les papiers
        // reviennent avec « Revenir ».
        final alone =
            widget.cancelOpen && box.maxWidth < AppDimensions.shopSalePairMin;
        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (!alone) group(papers),
            if (cancel.isNotEmpty) group(cancel),
          ],
        );
      },
    );
  }
}
