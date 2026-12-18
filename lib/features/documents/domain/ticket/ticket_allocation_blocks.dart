import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_charset.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_money_sections.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_sheet.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_primitives.dart';

/// La répartition du versement sur le ticket de perception (zone Z5).
///
/// **Un versement = un numéro de reçu** (contrat Finances v2 §2.1) : un
/// passage au guichet qui règle des frais en dollars et des frais en francs
/// reste une seule pièce, mais la répartition s'y imprime **en un bloc par
/// devise de frais réglée** (avenant A7), titré « Répartition · \$ » puis
/// « Répartition · FC ». Un versement d'une seule devise garde son bloc
/// unique, sans suffixe : il n'y a rien à distinguer.
abstract final class TicketAllocationBlocks {
  static void render(TicketSheet sheet, TicketReceiptModel model) {
    // ⚠️ Uniquement quand une ventilation est IMPRIMÉE : sans bloc
    // « Répartition », le lecteur n'a aucune soustraction à faire, et une ligne
    // d'avance seule ne ferait que dupliquer le montant reçu.
    if (model.allocations.isEmpty) return;
    final width = sheet.width;
    final lines = sheet.lines;
    final labels = model.labels;

    // Les devises dans l'ordre d'arrivée des lignes : deux tirages du même
    // versement sortent identiques.
    final currencies = <String>[];
    for (final allocation in model.allocations) {
      final code = CurrencyCode.normalize(allocation.currency);
      if (!currencies.contains(code)) currencies.add(code);
    }
    final split = currencies.length > 1;

    for (final currency in currencies) {
      final title = split
          ? labels.allocationsByCurrencyLabels[currency] ??
                labels.allocationsLabel
          : labels.allocationsLabel;
      lines.add('');
      sheet.emphasised(() => lines.add(TicketCharset.printable(title)));
      // Un filet sous le titre : sans lui, la première ligne se lit comme un
      // prolongement du mot « Répartition ».
      lines.add(TicketTextPrimitives.rule(width));
      for (final allocation in model.allocations) {
        if (CurrencyCode.normalize(allocation.currency) != currency) continue;
        TicketTextPrimitives.addPair(
          lines,
          '  ${allocation.label}',
          TicketMoneySections.formatAmount(
            allocation.amountInCents,
            allocation.currency,
          ),
          width,
        );
        // Ce que ce poste vaut dans la monnaie posée sur le comptoir, sur une
        // ligne à part : 32 colonnes en 58 mm n'en tiennent pas trois.
        final derived = model.derivedAmountOf(allocation);
        if (derived == null) continue;
        TicketTextPrimitives.addPair(
          lines,
          '    ${labels.derivedAmountPrefix}',
          TicketMoneySections.formatAmount(
            derived.amountInCents,
            derived.currency,
          ),
          width,
        );
      }
    }

    // La part du reçu qu'aucune créance n'absorbe, en devise reçue, sous le
    // dernier bloc : elle ferme l'écart entre le reçu et la ventilation. Un
    // écart négatif est une saisie incohérente, pas une avance.
    for (final advance in model.advance.entries) {
      if (advance.amountInCents <= 0) continue;
      TicketTextPrimitives.addPair(
        lines,
        '  ${labels.advanceLabel}',
        TicketMoneySections.formatAmount(
          advance.amountInCents,
          advance.currency,
        ),
        width,
      );
    }
  }
}
