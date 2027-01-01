import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/documents/data/printing/thermal_printer_permission.dart';
import 'package:school_app_flutter/features/documents/data/ticket/pdf_ticket_renderer.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/resolve_ticket_copies_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/ticket_print_trace_use_cases.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_printer.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/thermal_ticket_outcome.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/thermal_ticket_printer.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_copies_stepper.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/features/school/data/school_logo_band_loader.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sort le ticket provisoire du versement [paymentId] : **la thermique
/// d'abord, le PDF en filet**.
///
/// L'ordre vient de l'ADR-012 (AM-11) : le PDF n'est pas une seconde sortie
/// qu'on proposerait au choix, c'est ce qui reste quand la thermique ne peut
/// pas. Sur le parc ETEELO la NT-8003DD est **invisible du spouleur Android**,
/// faute de service d'impression constructeur — le PDF sert donc à enregistrer,
/// partager, ou sortir sur une imprimante de bureau, jamais à alimenter la
/// thermique.
///
/// ## Ce que chaque issue déclenche
///
/// * **Imprimé** — rien. Le papier est sorti.
/// * **Annulé** — rien non plus. Ouvrir le spouleur derrière serait insister là
///   où le caissier vient de renoncer.
/// * **Échec** — la cause exacte, puis le repli. Les quatre causes sont
///   distinctes parce que le geste qu'elles appellent l'est : accorder une
///   permission, allumer le Bluetooth, appairer une imprimante, rallumer la
///   machine. Un message unique ferait chercher la mauvaise panne au guichet.
///
/// Le repli reçoit le **modèle déjà composé**, jamais un `paymentId` à
/// recomposer : les deux sorties doivent rendre le même ticket, et une écriture
/// concurrente entre les deux remettrait au parent un papier qui ne dit pas ce
/// que la thermique n'a pas réussi à imprimer.
///
/// Une seule condition court-circuite les deux sorties : un **nom d'élève
/// vide** (ADR-015 F1). Le refus est alors motivé, et c'est la seule exception
/// à AM-11 — voir la garde elle-même.
///
/// ⚠️ Rien ici n'est un échec d'encaissement : le versement est **déjà écrit
/// localement**. Tout ce qui suit ne coûte que du papier.
/// [previewBuilder] substitue l'aperçu, et c'est la seule façon de tester ce
/// flux : le vrai `PdfPreview` rasterise par canal de plateforme, et son gabarit
/// de chargement anime en boucle — `pumpAndSettle` n'y rendrait jamais la main.
///
/// [openPreview] remplace la visionneuse partagée par un écran propre au
/// module (la fiche du reçu Finances v2) ; `null`, le défaut : la visionneuse.
/// Les contrôles, l'impression et la trace restent les mêmes.
Future<void> printProvisionalTicketWithFallback(
  BuildContext context, {
  required String paymentId,
  required ScaffoldMessengerState? messenger,
  Widget Function(BuildContext context, PrintableDocument document)?
  previewBuilder,
  TicketPreviewOpener? openPreview,
}) async {
  final l10n = AppLocalizations.of(context)!;
  // Tout ce qui vient du contexte est prélevé MAINTENANT. Ce qui suit doit
  // pouvoir aboutir alors que la modale a disparu : l'envoi thermique peut
  // rester en vol une trentaine de secondes (15 s de connexion + 20 s
  // d'écriture), sans indicateur à l'écran, et un caissier qui referme pour
  // servir le parent suivant ne doit pas perdre le ticket d'un versement déjà
  // encaissé — il n'existe aucun chemin de réimpression.
  final cutNotice = l10n.ticketCutNotice;

  final built = await buildProvisionalTicket(context, paymentId: paymentId);
  final model = built.fold((_) => null, (model) => model);

  if (model == null) {
    // Sans numéro définitif, ce n'est pas une panne : le ticket attend la
    // synchronisation, et c'est ce qu'il faut dire (continuité RC, lot D).
    final awaiting = built.fold(
      (failure) => failure is ReceiptAwaitingNumberFailure,
      (_) => false,
    );
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          awaiting ? l10n.ticketAwaitingNumber : l10n.ticketPrintFailed,
        ),
      ),
    );
    return;
  }

  // Zone élève vide → aucun papier, ni thermique ni PDF (ADR-015 F1).
  //
  // Le gabarit n'imprime pas une ligne blanche pour un nom vide, il n'émet
  // AUCUNE ligne (`ticket_text_layout.dart`, `_wrapped`) : le ticket sort avec
  // deux séparateurs qui se touchent et rien qui signale le trou. Ce papier ne
  // nomme personne — ce n'est pas un justificatif dégradé, c'est un
  // justificatif qui n'atteste rien, et le parent repart avec.
  //
  // Le refus porte sur les DEUX sorties parce que le PDF part du même gabarit :
  // le replier ici ne ferait que produire le même papier anonyme par l'autre
  // chemin. C'est l'unique exception à la doctrine AM-11 (« le parent repart
  // avec un papier »), et elle est de son côté : AM-11 protège la preuve d'un
  // versement, or un ticket sans nom n'en est pas une.
  //
  // La cause est presque toujours la même : la table `students` n'est hydratée
  // que par le pull d'Inscription, gardé sur `enrollment.read`. D'où le motif,
  // qui dit quoi attendre plutôt que d'accuser l'imprimante.
  //
  // ⚠️ L'encaissement, lui, est déjà écrit localement et reste intact. Le
  // rattrapage reste ouvert (aucun `MarkTicketPrintedUseCase` ici) : le
  // caissier réimprimera quand la donnée sera descendue.
  if (model.studentFullName.trim().isEmpty) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.ticketRefusedUnknownStudent)),
    );
    return;
  }

  // La bande de logo, chargée UNE fois et partagée par les deux sorties : le
  // papier doit être le même quel que soit le chemin emprunté.
  //
  // ⚠️ `null` sur tout — pas d'école, pas de ligne en cache, octets illisibles.
  // Le renderer n'ajoute alors rien, et le flux redevient identique à l'octet
  // près à celui d'avant ce lot. Le logo ne peut pas faire rater un papier.
  final logoBand = await getIt<SchoolLogoBandLoader>().thermalBand(
    getIt<CurrentUserContext>().schoolId,
  );

  // Le point de départ du compteur d'exemplaires : le réglage de l'école, ou
  // un. Résolu avec le reste, AVANT la surface — le repli sans écran juste
  // en dessous en a besoin autant que le sélecteur.
  final defaultCopies = await getIt<ResolveTicketCopiesUseCase>()();

  // Même raison qu'au-dessus, un cran plus tôt : sans surface, on ne peut plus
  // demander l'imprimante, ni montrer quoi que ce soit — mais on peut encore
  // remettre un papier.
  if (!context.mounted) {
    await printProvisionalTicket(
      model: model,
      cutNotice: cutNotice,
      logoBand: logoBand,
      copies: defaultCopies,
    );
    return;
  }

  if (openPreview != null) {
    await openPreview(
      context,
      PaymentTicketPreview(
        model: model,
        logoBand: logoBand,
        cutNotice: cutNotice,
        initialCopies: defaultCopies,
        onPrint: ({required model, required copies, required format}) =>
            printsTicketsThroughSpooler || format == TicketPaperFormat.sheet
            ? _sendTicketToSpooler(
                paymentId: paymentId,
                model: model,
                cutNotice: cutNotice,
                logoBand: logoBand,
                copies: copies,
                messenger: messenger,
                l10n: l10n,
                format: format == TicketPaperFormat.sheet
                    ? PdfPageFormat.a4
                    : tillRollSpoolerFormat,
                // Sur tablette, le spouleur ne prouve aucun papier.
                marks: printsTicketsThroughSpooler,
              )
            : _sendTicketToPrinter(
                context,
                model: model,
                paymentId: paymentId,
                cutNotice: cutNotice,
                logoBand: logoBand,
                defaultCopies: copies,
                messenger: messenger,
                l10n: l10n,
              ),
      ),
    );
    return;
  }

  // ## L'aperçu d'abord, et c'est LUI qui décide
  //
  // Le caissier voit le ticket avant qu'il ne sorte, comme pour toute autre
  // pièce de l'application — puis c'est le pied de la visionneuse qui lance
  // l'impression. Rien ne part tant qu'il n'a pas appuyé : refermer l'aperçu
  // sans imprimer ne consomme pas de papier.
  //
  // ⚠️ L'aperçu se compose sur une **feuille** : le rouleau a une hauteur
  // infinie, que la rastérisation d'une visionneuse ne sait pas mesurer. Les
  // octets montrés viennent du MÊME modèle que ceux qui partiront à
  // l'imprimante — le papier montré est le papier tiré.
  final preview = await PdfTicketRenderer.render(
    model,
    format: PdfPageFormat.a4,
    cutNotice: cutNotice,
    logoBand: logoBand,
  );
  if (!context.mounted) return;

  final copies = ValueNotifier(defaultCopies);
  await showEteeloDocumentViewer(
    context,
    title: model.labels.documentTitle,
    document: PrintableDocument(
      bytes: preview,
      fileName: '${model.reference}.pdf',
      reference: model.reference,
    ),
    previewBuilder: previewBuilder,
    // Les exemplaires de cette impression-ci, partis du réglage.
    printOptions: TicketCopiesOption(copies: copies),
    // Le papier est sorti (ou la cause est dite) : garder l'aperçu n'a plus
    // d'objet, et le message d'échec doit redevenir atteignable.
    closeAfterPrint: true,
    // ⚠️ **Jamais le spouleur ici sur tablette.** Sur le parc ETEELO la
    // NT-8003DD lui est invisible : l'impression d'un ticket est thermique, et
    // le PDF n'est que le filet (AM-11). Le poste de bureau et le navigateur,
    // sans thermique Bluetooth, n'ont QUE le spouleur.
    onPrint: () => printsTicketsThroughSpooler
        ? _sendTicketToSpooler(
            paymentId: paymentId,
            model: model,
            cutNotice: cutNotice,
            logoBand: logoBand,
            copies: copies.value,
            messenger: messenger,
            l10n: l10n,
          )
        : _sendTicketToPrinter(
            context,
            model: model,
            paymentId: paymentId,
            cutNotice: cutNotice,
            logoBand: logoBand,
            defaultCopies: copies.value,
            messenger: messenger,
            l10n: l10n,
          ),
  );
  copies.dispose();
}

/// Le poste de bureau et le navigateur : le spouleur EST leur imprimante. Un
/// travail accepté vaut papier sorti — sans cette trace, chaque réimpression
/// porterait « ORIGINAL » (audit FAC-14) et le rattrapage ne partirait jamais.
Future<void> _sendTicketToSpooler({
  required String paymentId,
  required TicketReceiptModel model,
  required String cutNotice,
  required TicketLogoBand? logoBand,
  required int copies,
  required ScaffoldMessengerState? messenger,
  required AppLocalizations l10n,
  PdfPageFormat? format,
  bool marks = true,
}) async {
  final printed = await sendTicketToSystemPrinter(
    model: model,
    cutNotice: cutNotice,
    logoBand: logoBand,
    copies: copies,
    messenger: messenger,
    l10n: l10n,
    format: format,
  );
  if (printed && marks) await getIt<MarkTicketPrintedUseCase>()(paymentId);
}

/// Sort le papier : la thermique, puis le filet PDF si elle n'a pas pu.
///
/// Extrait du flux parce que c'est désormais le **geste du pied de la
/// visionneuse**, et non la suite automatique de la composition.
Future<void> _sendTicketToPrinter(
  BuildContext context, {
  required TicketReceiptModel model,
  required String paymentId,
  required String cutNotice,
  required TicketLogoBand? logoBand,
  required int defaultCopies,
  required ScaffoldMessengerState? messenger,
  required AppLocalizations l10n,
}) async {
  final outcome = await printThermalTicket(
    context,
    model: model,
    logoBand: logoBand,
    initialCopies: defaultCopies,
  );

  switch (outcome) {
    // Le seul signal qui prouve qu'un papier existe sur tablette (le spouleur
    // du poste de bureau a le sien, [_sendTicketToSpooler]) : c'est lui qui
    // retirera le rattrapage d'impression du détail de ce versement.
    case ThermalTicketPrinted(:final printer):
      if (printer != null) {
        messenger?.showSnackBar(
          SnackBar(content: Text(l10n.ticketSentToPrinter(printer.label))),
        );
      }
      await getIt<MarkTicketPrintedUseCase>()(paymentId);
      return;

    case ThermalTicketCancelled():
      return;

    // Personne n'a renoncé : la surface a disparu pendant la préparation.
    // Le repli, silencieux — il n'y a aucune cause à annoncer, et plus d'écran
    // pour la lire.
    case ThermalTicketNoSurface():
      await printProvisionalTicket(
        model: model,
        cutNotice: cutNotice,
        logoBand: logoBand,
        copies: defaultCopies,
      );

    case ThermalTicketFailed(problem: final problem, copies: final copies):
      messenger?.showSnackBar(
        SnackBar(
          content: Text(thermalPrinterProblemMessage(l10n, problem)),
          // Une permission refusée définitivement ne se redemande plus : Android
          // ne réaffiche jamais la boîte de dialogue, et sans ce raccourci le
          // caissier n'a plus aucun chemin vers les réglages depuis
          // l'application. L'action est portée par le message plutôt que
          // déclenchée d'office : le papier passe d'abord, la maintenance
          // ensuite — basculer sur les réglages ferait sortir le spouleur
          // derrière une application passée en arrière-plan.
          action: problem == ThermalPrinterProblem.permissionDenied
              ? SnackBarAction(
                  label: l10n.settings,
                  onPressed: () =>
                      getIt<ThermalPrinterPermission>().openSettings(),
                )
              : null,
        ),
      );

      // Le messenger vient du `ScaffoldMessenger` de l'application, jamais
      // démonté : il a été capturé avant le premier await précisément pour
      // survivre à la modale. Le spouleur, lui, n'a besoin d'aucun widget.
      // Le compteur, s'il a été vu, décide ; sinon le défaut — l'échec est
      // alors survenu avant que le caissier ait pu dire combien.
      final printed = await printProvisionalTicket(
        model: model,
        cutNotice: cutNotice,
        logoBand: logoBand,
        copies: copies ?? defaultCopies,
      );
      // Le filet a lâché à son tour : le dire, plutôt que laisser le caissier
      // croire le papier parti. Un appui qui ne produit rien du tout est le
      // seul cas vraiment intenable au guichet.
      if (!printed) {
        messenger?.showSnackBar(
          SnackBar(content: Text(l10n.ticketPrintFailed)),
        );
      }
  }
}

/// La cause d'une panne d'imprimante, dans la langue de l'écran.
String thermalPrinterProblemMessage(
  AppLocalizations l10n,
  ThermalPrinterProblem problem,
) => switch (problem) {
  ThermalPrinterProblem.permissionDenied => l10n.ticketPrinterProblemPermission,
  ThermalPrinterProblem.bluetoothOff => l10n.ticketPrinterProblemBluetoothOff,
  ThermalPrinterProblem.noPrinterSelected => l10n.ticketPrinterProblemNoPrinter,
  ThermalPrinterProblem.unreachable => l10n.ticketPrinterProblemUnreachable,
};

/// La seule cause, sans la suite : là où rien ne part en PDF (l'impression
/// par lot de « Tickets à imprimer » s'arrête), annoncer un repli serait faux.
String thermalPrinterProblemCause(
  AppLocalizations l10n,
  ThermalPrinterProblem problem,
) => switch (problem) {
  ThermalPrinterProblem.permissionDenied => l10n.ticketPrinterCausePermission,
  ThermalPrinterProblem.bluetoothOff => l10n.ticketPrinterCauseBluetoothOff,
  ThermalPrinterProblem.noPrinterSelected => l10n.ticketPrinterCauseNoPrinter,
  ThermalPrinterProblem.unreachable => l10n.ticketPrinterCauseUnreachable,
};
