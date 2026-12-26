import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_pdf_preview.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre l'aperçu d'un document déjà produit : **on voit, puis on décide**.
///
/// C'est le geste que le module `documents` possédait seul et que toutes les
/// sorties papier partagent désormais — registre, rapport de caisse, liste de
/// relance, feuille d'appel, ticket. Le document arrive **composé** : cette
/// visionneuse ne produit rien, ne demande rien au serveur, et ne connaît
/// aucun domaine.
///
/// [onPrint] est le cœur de la généralisation. Par défaut le document part au
/// spouleur système ; les tickets, eux, passent leur propre flux — thermique
/// d'abord, PDF en filet — sans quoi les faire entrer dans l'aperçu casserait
/// la doctrine AM-11 (« le parent repart avec un papier »).
///
/// ⚠️ **Cette visionneuse ne passe PAS par `EteeloDialogBody`**, et ce n'est pas
/// un oubli : son corps n'est pas un document qui coule, c'est un aperçu qui
/// gère son propre défilement et exige une hauteur **bornée**. La disposition
/// défilante du socle lui offrirait une hauteur infinie — soit une exception de
/// layout, soit un défilement dans un défilement. Le clavier est abaissé à
/// l'ouverture : une pièce à lire n'a rien à saisir.
///
/// [previewBuilder] est la couture de test, et elle est exposée **ici aussi**
/// parce que c'est ce point d'entrée que les écrans empruntent : sans elle,
/// aucun test ne pourrait exercer le parcours réel — ouvrir, agir, refermer.
/// ⚠️ Le vrai aperçu interdit `pumpAndSettle` : son gabarit de chargement est
/// un shimmer qui ne s'arrête jamais.
Future<void> showEteeloDocumentViewer(
  BuildContext context, {
  required String title,
  required PrintableDocument document,
  String? eyebrow,
  String? description,
  Widget? status,
  Future<void> Function()? onPrint,
  bool canShare = true,
  bool canPrint = true,
  bool closeAfterPrint = false,
  VoidCallback? onPrinted,
  VoidCallback? onShared,
  Widget? printOptions,
  Widget Function(BuildContext context, PrintableDocument document)?
  previewBuilder,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showEteeloAdaptiveDialog<void>(
    context: context,
    builder: (_) => EteeloDocumentViewerView(
      title: title,
      document: document,
      eyebrow: eyebrow,
      description: description,
      status: status,
      onPrint: onPrint,
      canShare: canShare,
      canPrint: canPrint,
      closeAfterPrint: closeAfterPrint,
      onPrinted: onPrinted,
      onShared: onShared,
      printOptions: printOptions,
      previewBuilder: previewBuilder,
    ),
  );
}

/// Contenu de la visionneuse : en-tête, aperçu, pied d'actions.
class EteeloDocumentViewerView extends StatelessWidget {
  /// Ce que le lecteur a sous les yeux (« Registre des inscrits »).
  final String title;

  final PrintableDocument document;

  /// Un sur-titre au-dessus de [title] (« Calendrier 2025-2026 · version
  /// publiée »), et une phrase sur le contenu sous l'en-tête. `null` : rien.
  final String? eyebrow;
  final String? description;

  /// Où en est la pièce (une pastille), sous l'aperçu. `null` : rien.
  final Widget? status;

  /// Le geste d'impression. `null` ⇒ remise au spouleur système.
  final Future<void> Function()? onPrint;

  /// ⚠️ `Printing.sharePdf` écrit la pièce **en clair** dans le cache de
  /// l'application ; seule la fin de session l'efface (`SharedDocumentCache`).
  /// Le drapeau existe pour qu'un appelant puisse refuser ce dépôt.
  final bool canShare;

  /// Le spouleur système offre « Enregistrer en PDF » et, sur iOS, le
  /// partage : pour une pièce qui ne doit pas quitter la tablette (pièce
  /// d'identité, diplôme), imprimer est une sortie comme une autre.
  final bool canPrint;

  /// Referme la visionneuse une fois l'impression rendue.
  ///
  /// Vrai pour un **ticket** : le papier est sorti, garder l'aperçu n'a plus
  /// d'objet — et surtout, un message d'échec rendu sous une modale est
  /// inatteignable. Faux pour un rapport, qu'on peut vouloir imprimer **puis**
  /// partager sans le rouvrir.
  final bool closeAfterPrint;

  /// Appelés quand l'impression, ou le partage, a abouti — sans échec, et
  /// sans annulation quand le canal la rapporte. ⚠️ Le partage rend la main
  /// dès que la feuille du système s'est ouverte : un partage abandonné
  /// ensuite compte comme partagé. Un appelant y journalise la diffusion
  /// d'une pièce.
  final VoidCallback? onPrinted;
  final VoidCallback? onShared;

  /// Un réglage de cette impression-ci, posé au-dessus du pied : le nombre
  /// d'exemplaires d'un ticket. `null` pour les autres pièces.
  final Widget? printOptions;

  /// Point d'injection de l'aperçu.
  ///
  /// [EteeloPdfPreview] rasterise par canal de plateforme et ne se monte pas en
  /// test widget : sans cette couture, aucun test ne pourrait exercer l'en-tête,
  /// le pied, ni l'échec d'une action.
  final Widget Function(BuildContext context, PrintableDocument document)?
  previewBuilder;

  const EteeloDocumentViewerView({
    super.key,
    required this.title,
    required this.document,
    this.eyebrow,
    this.description,
    this.status,
    this.onPrint,
    this.canShare = true,
    this.canPrint = true,
    this.closeAfterPrint = false,
    this.onPrinted,
    this.onShared,
    this.printOptions,
    this.previewBuilder,
  });

  void _close(BuildContext context) => Navigator.of(context).maybePop();

  /// Une impression à la fois : un second Ctrl+P (ou un double clic)
  /// pendant les trente secondes d'une thermique sortirait deux papiers.
  static bool _printing = false;

  Future<void> _print(BuildContext context) async {
    if (_printing) return;
    _printing = true;
    try {
      await _printOnce(context);
    } finally {
      _printing = false;
    }
  }

  Future<void> _printOnce(BuildContext context) async {
    final print = onPrint;
    // Capturé AVANT l'await : l'impression peut durer — une trentaine de
    // secondes sur une thermique — et le contexte du dialogue a pu disparaître
    // entre-temps.
    final navigator = Navigator.of(context);

    final printed = await _runPlatformAction(
      context,
      print ??
          () => Printing.layoutPdf(
            onLayout: (_) => document.bytes,
            name: document.fileName,
          ),
    );
    if (printed) onPrinted?.call();

    // ⚠️ **La visionneuse s'efface, et c'est ce qui rend le message utilisable.**
    // Un SnackBar posé pendant qu'une modale est ouverte reste visible mais
    // INATTEIGNABLE : la barrière du dialogue avale les appuis, si bien que
    // l'action « Paramètres » d'une permission refusée ne se déclenche jamais.
    // Constaté par le test du flux ticket, pas supposé.
    if (closeAfterPrint) navigator.maybePop();
  }

  Future<void> _share(BuildContext context) async {
    final shared = await _runPlatformAction(
      context,
      () =>
          Printing.sharePdf(bytes: document.bytes, filename: document.fileName),
    );
    if (shared) onShared?.call();
  }

  /// Exécute une action de plateforme en rendant son échec visible.
  ///
  /// Imprimer et partager passent par un canal natif qui peut ne pas répondre —
  /// binaire installé antérieur à la dépendance, ou plateforme sans service
  /// d'impression. Sans cette prise en charge, l'appui ne produit **rien du
  /// tout** : ni action, ni message, et l'exception part en erreur asynchrone
  /// non capturée.
  ///
  /// Rend `true` si le geste a abouti : ni exception, ni annulation (`false`
  /// rendu par le canal).
  Future<bool> _runPlatformAction(
    BuildContext context,
    Future<Object?> Function() action,
  ) async {
    // Prélevé AVANT le premier `await` : l'action peut survivre à la modale —
    // un envoi thermique reste en vol une trentaine de secondes — et le
    // `ScaffoldMessenger` de l'application, lui, ne se démonte pas.
    final message = AppLocalizations.of(context)!.documentViewerActionFailed;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      return await action() != false;
    } catch (_) {
      // Le document est intact et toujours à l'écran : seul le geste a échoué.
      messenger?.showSnackBar(SnackBar(content: Text(message)));
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final maxHeight = screen.height * AppDimensions.dialogMaxHeightRatio;
    final maxWidth = (screen.width * AppDimensions.documentViewerWidthRatio)
        .clamp(
          AppDimensions.documentViewerMaxWidth,
          AppDimensions.documentViewerWideMaxWidth,
        )
        .toDouble();
    final preview = previewBuilder;

    return PageActionShortcut(
      action: PageAction.print,
      onInvoke: canPrint ? () => _print(context) : null,
      // Téléphone : plein écran — centrée, la page A4 n'avait que ~310 dp.
      child: EteeloAdaptiveDialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(AppDimensions.spacingL),
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DocumentViewerHeader(
              title: title,
              eyebrow: eyebrow,
              subtitle: document.reference,
              onClose: () => _close(context),
            ),
            if (description case final text?)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spacingM,
                  0,
                  AppDimensions.spacingM,
                  AppDimensions.spacingM,
                ),
                child: Text(
                  text,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: preview == null
                  ? EteeloPdfPreview(
                      bytes: document.bytes,
                      fileName: document.fileName,
                    )
                  : preview(context, document),
            ),
            const Divider(height: 1, color: AppColors.border),
            if (status case final pill?)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spacingM,
                  AppDimensions.spacingM,
                  AppDimensions.spacingM,
                  0,
                ),
                child: pill,
              ),
            if (printOptions case final options? when canPrint) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingM,
                ),
                child: options,
              ),
              const Divider(height: 1, color: AppColors.border),
            ],
            DocumentViewerFooter(
              canShare: canShare,
              canPrint: canPrint,
              onPrint: () => _print(context),
              onShare: () => _share(context),
              onClose: () => _close(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ce qu'on regarde, et sous quelle référence.
class DocumentViewerHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final VoidCallback onClose;

  const DocumentViewerHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final reference = subtitle;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (eyebrow case final over?) ...[
                  Text(
                    over.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.terreCuite,
                      letterSpacing: AppTypography.eyebrowLetterSpacing,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXS),
                ],
                Text(
                  title,
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (reference != null && reference.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    reference,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded),
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

/// Imprimer · Partager · Fermer — les deux premiers selon l'appelant.
class DocumentViewerFooter extends StatelessWidget {
  final bool canShare;
  final bool canPrint;

  /// `null` **désarme** le bouton : c'est ce dont l'éditique a besoin tant que
  /// le serveur n'a pas rendu la pièce — imprimer ce qui n'est pas arrivé n'a
  /// pas de sens, et un bouton qui ne fait rien est pire qu'un bouton éteint.
  final VoidCallback? onPrint;
  final VoidCallback? onShare;
  final VoidCallback onClose;

  /// Sur le web, « partager » un PDF le **télécharge** : il n'y a pas de
  /// feuille de partage, le navigateur enregistre le fichier. Le bouton dit
  /// donc ce qu'il fait.
  final bool sharingDownloads;

  const DocumentViewerFooter({
    super.key,
    this.canShare = true,
    this.canPrint = true,
    required this.onPrint,
    required this.onShare,
    required this.onClose,
    this.sharingDownloads = kIsWeb,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: AppDimensions.spacingS,
        runSpacing: AppDimensions.spacingS,
        children: [
          // `fullWidth: false` obligatoire hors colonne : le thème rend les
          // boutons pleine largeur, ce qui casse une disposition en ligne.
          if (canPrint)
            EteeloButton.secondary(
              label: l10n.documentViewerPrintLabel,
              icon: Icons.print_outlined,
              onPressed: onPrint,
              fullWidth: false,
            ),
          if (canShare)
            EteeloButton.secondary(
              label: sharingDownloads
                  ? l10n.documentViewerDownloadLabel
                  : l10n.documentViewerShareLabel,
              icon: sharingDownloads
                  ? Icons.download_rounded
                  : Icons.share_outlined,
              onPressed: onShare,
              fullWidth: false,
            ),
          EteeloButton.primary(
            label: l10n.documentViewerCloseLabel,
            icon: Icons.check_rounded,
            onPressed: onClose,
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}
