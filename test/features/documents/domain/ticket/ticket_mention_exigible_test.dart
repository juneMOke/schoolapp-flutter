import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Audit FAC-14 / FAC-15 : la mention du tirage et l'exigible restant.
void main() {
  final labels = provisionalTicketLabels(
    lookupAppLocalizations(const Locale('fr')),
  );

  TicketReceiptModel model({TicketPrintMention? mention, MoneyBag? exigible}) =>
      TicketReceiptModel(
        schoolName: 'Complexe La Fontaine',
        studentFullName: 'MBALA Kasa Amina',
        reference: 'CF-RC-2627-000802',
        isProvisional: false,
        paidAt: DateTime(2026, 8, 4, 14, 7),
        tenders: const [],
        printMention: mention,
        exigibleAfter: exigible,
        labels: labels,
      );

  String flat(TicketReceiptModel m) =>
      TicketTextLayout.render(m, columns: 32).join('\n');

  test('le premier papier dit ORIGINAL, une réimpression DUPLICATA', () {
    expect(
      flat(model(mention: TicketPrintMention.original)),
      contains('*** ORIGINAL ***'),
    );
    expect(
      flat(model(mention: TicketPrintMention.duplicate)),
      contains('*** DUPLICATA ***'),
    );
    expect(flat(model()), isNot(contains('***')));
  });

  test('l exigible restant s imprime par devise', () {
    final out = flat(
      model(exigible: MoneyBag.of(const [Money(230000, 'CDF')])),
    );
    expect(out, contains('Exigible restant'));
    expect(out, contains('2 300'));
  });

  test('rien d exigible : « Échéances à jour »', () {
    expect(flat(model(exigible: MoneyBag.empty)), contains('Échéances à jour'));
    expect(flat(model()), isNot(contains('Échéances')));
  });
}
