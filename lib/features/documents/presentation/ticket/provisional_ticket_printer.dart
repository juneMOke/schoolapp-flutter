import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/documents/data/ticket/pdf_ticket_renderer.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_copies.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/build_provisional_ticket_use_case.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Compose puis remet à l'impression le reçu provisoire d'un encaissement.
///
/// C'est l'exigence terrain irréductible de l'ADR-012 : un parent qui verse des
/// espèces repart **avec un papier**, coupure réseau ou non. Rien ici ne touche
/// le réseau.
///
/// ## Le format vient du spouleur, il n'est pas imposé (AM-11)
///
/// `Printing.layoutPdf` remet le document au spouleur système, qui applique le
/// **papier choisi par l'utilisateur**. Lui remettre une page `roll80` sur un
/// poste sans imprimante thermique la faisait ressortir étirée sur A4 : un repli
/// étiré n'est pas un repli.
///
/// Le ticket est donc composé **pour le format que le spouleur annonce**
/// (`onLayout` reçoit le média réellement sélectionné, marges de zone imprimable
/// comprises) : bloc de 80 mm à l'échelle 1 sur une feuille de bureau, largeur
/// du rouleau respectée si une thermique est sélectionnée. `PdfPageFormat.a4`
/// n'est que la proposition initiale de la boîte de dialogue.
///
/// Renvoie `false` si rien n'a pu être produit ou remis au spouleur ; l'appelant
/// est responsable de le dire à l'utilisateur, jamais d'échouer en silence.
/// Compose le ticket du versement [paymentId] — ou dit pourquoi il ne peut pas
/// sortir (introuvable, annulé, numéro pas encore attribué).
///
/// Séparé de l'impression depuis que le ticket a **deux sorties possibles** :
/// la thermique d'abord, ce PDF en filet. Les deux doivent rendre le **même**
/// ticket — un repli qui recomposerait le sien pourrait, à la faveur d'une
/// écriture concurrente, remettre au parent un papier qui ne dit pas ce que la
/// thermique n'a pas réussi à imprimer.
Future<Either<Failure, TicketReceiptModel>> buildProvisionalTicket(
  BuildContext context, {
  required String paymentId,
}) {
  final labels = provisionalTicketLabels(AppLocalizations.of(context)!);

  return getIt<BuildProvisionalTicketUseCase>()(
    paymentId: paymentId,
    labels: labels,
  );
}

/// ⚠️ [cutNotice] est passée, pas lue d'un `BuildContext`. Le repli doit
/// pouvoir se déployer **après** la fermeture de la modale d'encaissement :
/// l'envoi thermique peut rester en vol une trentaine de secondes, et un
/// caissier qui referme entre-temps ne doit pas perdre le ticket d'un versement
/// déjà encaissé. Aucun élément d'interface n'est requis ici — le spouleur est
/// une surface système.
///
/// [copies] : autant d'exemplaires que le caissier en avait demandé à la
/// thermique — le repli sort le même nombre de papiers, chacun sur sa feuille.
Future<bool> printProvisionalTicket({
  required TicketReceiptModel model,
  required String cutNotice,
  TicketLogoBand? logoBand,
  int copies = TicketCopies.fallback,
  PdfPageFormat? format,
}) => printTicketLines(
  lines: TicketTextLayout.renderRich(model, columns: PdfTicketRenderer.columns),
  name: model.reference,
  cutNotice: cutNotice,
  logoBand: logoBand,
  copies: copies,
  format: format,
);

/// Le spouleur, pour tout ticket déjà composé en lignes : le ticket de caisse
/// comme le ticket d'annulation sortent par le même chemin.
Future<bool> printTicketLines({
  required List<TicketLine> lines,
  required String name,
  required String cutNotice,
  TicketLogoBand? logoBand,
  int copies = TicketCopies.fallback,
  PdfPageFormat? format,
}) => printTickets(
  tickets: [lines],
  name: name,
  cutNotice: cutNotice,
  logoBand: logoBand,
  copies: copies,
  format: format,
);

/// Le spouleur pour un lot : un seul document, un ticket par page.
Future<bool> printTickets({
  required List<List<TicketLine>> tickets,
  required String name,
  required String cutNotice,
  TicketLogoBand? logoBand,
  int copies = TicketCopies.fallback,
  PdfPageFormat? format,
}) async {
  {
    try {
      // Rendu de référence produit AVANT de solliciter le spouleur : une
      // composition impossible se dit tout de suite, plutôt qu'après avoir
      // ouvert une boîte de dialogue d'impression qui se refermera seule.
      final fallback = await PdfTicketRenderer.renderTickets(
        tickets,
        format: format ?? _initialFormat,
        cutNotice: cutNotice,
        logoBand: logoBand,
        copies: copies,
      );

      await Printing.layoutPdf(
        onLayout: (paper) async {
          try {
            return await PdfTicketRenderer.renderTickets(
              tickets,
              format: paper,
              cutNotice: cutNotice,
              logoBand: logoBand,
              copies: copies,
            );
          } catch (_) {
            // Média annoncé trop exigu pour composer le bloc : mieux vaut le
            // ticket de référence, juste mais peut-être mis à l'échelle, que
            // pas de ticket du tout — le repli est le filet, il ne doit pas
            // casser à son tour. Sans cette reprise, l'exception annulerait
            // toute la tâche d'impression.
            return fallback;
          }
        },
        name: name,
        format: format ?? _initialFormat,
      );
      return true;
    } catch (_) {
      // Canal de plateforme absent, service d'impression indisponible : la
      // pièce est intacte, seul le geste a échoué.
      return false;
    }
  }
}

/// Le geste « Imprimer » du poste de bureau : le spouleur du système, et lui
/// seul.
///
/// Le poste n'a pas de thermique Bluetooth — le paquet ne sait y parler qu'en
/// BLE, nos imprimantes sont en Bluetooth Classic. Une thermique installée
/// sous Windows ou CUPS y devient en revanche une imprimante ordinaire, que le
/// spouleur sert au format du rouleau.
///
/// ⚠️ Aucune trace d'impression, même ici où le spouleur est la sortie
/// principale : il rend la main dès qu'il accepte le document, « Enregistrer
/// en PDF » compris. Le rattrapage du versement reste donc ouvert.
Future<bool> sendTicketToSystemPrinter({
  required TicketReceiptModel model,
  required String cutNotice,
  required TicketLogoBand? logoBand,
  required int copies,
  required ScaffoldMessengerState? messenger,
  required AppLocalizations l10n,
  PdfPageFormat? format,
}) async {
  final printed = await printProvisionalTicket(
    model: model,
    cutNotice: cutNotice,
    logoBand: logoBand,
    copies: copies,
    format: format,
  );
  if (!printed) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.ticketPrintFailed)));
  }
  return printed;
}

/// Proposition initiale de la boîte de dialogue — jamais une contrainte : c'est
/// le média annoncé par `onLayout` qui décide de la composition. A4 est le
/// papier de bureau par défaut de la cible.
///
/// Sauf dans un navigateur : il n'annonce pas le média, `onLayout` n'y est
/// appelé qu'une fois, avec ce format-ci. Composé en A4 puis imprimé sur une
/// thermique, le ticket ressortait réduit, illisible : on le compose donc au
/// rouleau de 80 mm, le papier des caisses.
final PdfPageFormat _initialFormat = kIsWeb
    ? PdfPageFormat.roll80
    : PdfPageFormat.a4;

/// Le rouleau de caisse proposé au spouleur. Un poste de bureau lit une
/// hauteur de papier : l'infini du rouleau n'y a pas de sens, on lui propose
/// donc une page de 80 mm de large, et le pilote annonce ensuite la sienne.
/// Le navigateur, lui, garde le rouleau sans fin.
final PdfPageFormat tillRollSpoolerFormat = kIsWeb
    ? PdfPageFormat.roll80
    : PdfPageFormat.roll80.copyWith(height: PdfPageFormat.a4.height);
