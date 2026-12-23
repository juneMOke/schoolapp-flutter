import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Remet les octets du PDF montré à un geste (partager, enregistrer).
typedef ReaderFile =
    Future<void> Function(Future<void> Function(Uint8List bytes) action);

/// Fermer · Partager · Télécharger le PDF · Imprimer. Un geste nul est éteint :
/// la pièce n'est pas encore là, ou un autre geste est en vol.
class ReaderFooter extends StatelessWidget {
  final String fileName;
  final ReaderFile? onFile;
  final VoidCallback? onPrint;
  final bool printing;
  final VoidCallback onClose;

  /// Un fichier qui ne s'imprime pas (feuille Excel) : un seul geste, celui-ci.
  final String? saveOnlyLabel;

  const ReaderFooter({
    super.key,
    required this.fileName,
    required this.onFile,
    required this.onPrint,
    required this.onClose,
    this.printing = false,
    this.saveOnlyLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final off = onFile == null;
    // Dans un navigateur, « partager » télécharge : un seul bouton suffit.
    final saveOnly = saveOnlyLabel;
    final share = kIsWeb || saveOnly != null
        ? null
        : ReaderButton(
            label: l10n.documentViewerShareLabel,
            icon: Icons.arrow_forward_rounded,
            onPressed: off ? null : () => _share(context),
          );
    final download = ReaderButton(
      label: saveOnly ?? l10n.finReceiptDownload,
      tone: saveOnly == null
          ? ReaderButtonTone.outline
          : ReaderButtonTone.primary,
      icon: Icons.file_download_outlined,
      onPressed: off ? null : () => _download(context),
    );
    final print = ReaderButton(
      label: printing ? l10n.finReceiptPrinting : l10n.documentViewerPrintLabel,
      icon: Icons.print_outlined,
      tone: ReaderButtonTone.primary,
      busy: printing,
      onPressed: onPrint,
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
                if (saveOnly == null) print,
              ],
            )
          : Row(
              children: [
                ReaderButton(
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
                    children: [?share, download, if (saveOnly == null) print],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _share(BuildContext context) => _run(
    context,
    (bytes) => Printing.sharePdf(bytes: bytes, filename: fileName),
  );

  Future<void> _download(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    return _run(context, (bytes) async {
      final path = await FilePicker.saveFile(fileName: fileName, bytes: bytes);
      // Le web télécharge sans rendre de chemin ; ailleurs, aucun chemin
      // veut dire que l'agent a renoncé.
      if (path != null || kIsWeb) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              saveOnlyLabel == null
                  ? l10n.finReceiptDownloaded(fileName)
                  : l10n.treasuryReportSaved(fileName),
            ),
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
      await onFile?.call(action);
    } catch (_) {
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
