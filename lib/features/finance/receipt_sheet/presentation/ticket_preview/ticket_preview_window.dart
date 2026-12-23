import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_controller.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_desk.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_footer.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_header.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_options.dart';

/// La fenêtre « Reçu de paiement » : le ticket à gauche, ses réglages à
/// droite. Sur téléphone, plein écran, les réglages en feuille.
class TicketPreviewWindow extends StatefulWidget {
  final TicketPreviewRequest request;

  const TicketPreviewWindow({super.key, required this.request});

  @override
  State<TicketPreviewWindow> createState() => _TicketPreviewWindowState();
}

class _TicketPreviewWindowState extends State<TicketPreviewWindow> {
  late final _controller = TicketPreviewController(widget.request);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  Future<void> _print() async {
    if (_controller.isBusy) return;
    // Pris avant l'envoi : une thermique peut répondre trente secondes plus
    // tard, la fenêtre déjà refermée.
    final route = ModalRoute.of(context);
    final navigator = Navigator.of(context);
    await _controller.print();
    // Le papier est sorti, ou la cause est dite : l'aperçu n'a plus d'objet.
    if (mounted && (route?.isCurrent ?? false)) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < AppBreakpoints.detailCompactMax;
    final content = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TicketPreviewHeader(model: widget.request.model, onClose: _close),
          const Divider(height: 1, color: AppColors.finReceiptBorder),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: TicketPreviewDesk(
                    controller: _controller,
                    onOptions: narrow
                        ? () => showTicketPreviewOptions(context, _controller)
                        : null,
                  ),
                ),
                if (!narrow)
                  Container(
                    width: AppDimensions.finReceiptPreviewSide,
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: AppColors.finReceiptBorder),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: TicketPreviewOptions(controller: _controller),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.finReceiptBorder),
          TicketPreviewFooter(
            controller: _controller,
            narrow: narrow,
            onPrint: _print,
            onClose: _close,
          ),
        ],
      ),
    );
    return PageActionShortcut(
      action: PageAction.print,
      onInvoke: _print,
      child: Center(
        child: SizedBox(
          width: narrow
              ? size.width
              : math.min(
                  size.width * AppDimensions.finReceiptPreviewMaxPart,
                  AppDimensions.finReceiptPreviewWidth,
                ),
          height: narrow
              ? size.height
              : math.min(
                  size.height * AppDimensions.finReceiptPreviewMaxPart,
                  AppDimensions.finReceiptPreviewHeight,
                ),
          child: Material(
            color: AppColors.surfaceRaised,
            clipBehavior: Clip.antiAlias,
            borderRadius: narrow ? BorderRadius.zero : AppRadius.brCard,
            child: narrow ? SafeArea(child: content) : content,
          ),
        ),
      ),
    );
  }
}
