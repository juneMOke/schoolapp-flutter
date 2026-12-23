import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/ticket_preview_controller.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Fermer · Partager · Télécharger le PDF · Imprimer. Le PDF partagé ou
/// enregistré est celui qui est montré (format et contenu choisis).
class TicketPreviewFooter extends StatelessWidget {
  final TicketPreviewController controller;
  final bool narrow;
  final VoidCallback onPrint;
  final VoidCallback onClose;

  const TicketPreviewFooter({
    super.key,
    required this.controller,
    required this.narrow,
    required this.onPrint,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = controller;
    final printing = c.busy == TicketPreviewBusy.printing;
    // Dans un navigateur, « partager » télécharge : un seul bouton suffit.
    final share = kIsWeb
        ? null
        : ReceiptButton(
            label: l10n.documentViewerShareLabel,
            icon: Icons.arrow_forward_rounded,
            onPressed: c.isBusy ? null : () => _share(context),
          );
    final download = ReceiptButton(
      label: l10n.finReceiptDownload,
      icon: Icons.file_download_outlined,
      onPressed: c.isBusy ? null : () => _download(context),
    );
    final print = ReceiptButton(
      label: printing ? l10n.finReceiptPrinting : l10n.documentViewerPrintLabel,
      icon: Icons.print_outlined,
      tone: ReceiptButtonTone.primary,
      busy: printing,
      onPressed: c.isBusy ? null : onPrint,
    );
    const gap = SizedBox(width: AppSpacing.sm);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: narrow
            ? AppDimensions.finReceiptInset
            : AppDimensions.finReceiptHeadH,
        vertical: AppSpacing.sm,
      ),
      child: narrow
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (share != null) ...[
                      Expanded(flex: 2, child: share),
                      gap,
                    ],
                    Expanded(flex: 3, child: download),
                  ],
                ),
                print,
              ],
            )
          : Row(
              children: [
                ReceiptButton(
                  label: l10n.documentViewerCloseLabel,
                  icon: Icons.close_rounded,
                  onPressed: onClose,
                ),
                gap,
                // Un grand texte replie les gestes au lieu de les couper.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.sm,
                    children: [?share, download, print],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _share(BuildContext context) => _run(
    context,
    (bytes) => Printing.sharePdf(bytes: bytes, filename: controller.fileName),
  );

  Future<void> _download(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    return _run(context, (bytes) async {
      final path = await FilePicker.saveFile(
        fileName: controller.fileName,
        bytes: bytes,
      );
      // Le web télécharge sans rendre de chemin ; ailleurs, aucun chemin
      // veut dire que le caissier a renoncé.
      if (path != null || kIsWeb) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(l10n.finReceiptDownloaded(controller.fileName)),
          ),
        );
      }
    });
  }

  /// Un geste de plateforme dont l'échec se voit.
  Future<void> _run(
    BuildContext context,
    Future<void> Function(Uint8List bytes) action,
  ) async {
    final failed = AppLocalizations.of(context)!.documentViewerActionFailed;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await controller.withPdf(action);
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
