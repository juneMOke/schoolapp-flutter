import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';

import 'ticket_test_labels.dart';

/// Le ticket de perception d'un versement du guichet v2 (Finances v2 §2.1,
/// §2.2, §2.3, §2.5, avenants A7 et A8).
void main() {
  TicketReceiptModel model({
    required List<TicketTenderLine> tenders,
    required List<TicketAllocationLine> allocations,
    List<Money> changeGiven = const [],
    String? payerRelationshipName,
    String? mobileMoneyMethodName,
    String? mobileMoneyOperatorName,
    String? externalReference,
  }) => TicketReceiptModel(
    schoolName: 'Complexe scolaire Eteelo',
    studentFullName: 'Mbala Kasa Amina',
    reference: 'CF-RC-2627-000900',
    isProvisional: false,
    paidAt: DateTime(2026, 12, 18, 9, 30),
    payerFullName: 'Mbala Paul',
    payerRelationshipName: payerRelationshipName,
    mobileMoneyMethodName: mobileMoneyMethodName,
    mobileMoneyOperatorName: mobileMoneyOperatorName,
    externalReference: externalReference,
    changeGiven: changeGiven,
    tenders: tenders,
    allocations: allocations,
    labels: ticketTestLabels,
  );

  String paper(TicketReceiptModel m) => TicketTextLayout.render(m).join('\n');

  group('un versement = un reçu, un bloc par devise de frais (A7)', () {
    final mixed = model(
      tenders: const [
        TicketTenderLine(
          amountInCents: 6000,
          currency: 'USD',
          pivotCurrency: 'USD',
        ),
        TicketTenderLine(
          amountInCents: 5000000,
          currency: 'CDF',
          pivotCurrency: 'CDF',
        ),
      ],
      allocations: const [
        TicketAllocationLine(
          label: 'Minerval',
          amountInCents: 6000,
          currency: 'USD',
        ),
        TicketAllocationLine(
          label: 'Frais divers',
          amountInCents: 5000000,
          currency: 'CDF',
        ),
      ],
    );

    test('deux blocs suffixés, sous un seul numéro', () {
      final out = paper(mixed);
      expect(out, contains(r'Répartition · $'));
      expect(out, contains('Répartition · FC'));
      expect('CF-RC-2627-000900'.allMatches(out).length, 1);
      // Chaque frais dans le bloc de sa devise.
      final dollars = out.indexOf(r'Répartition · $');
      final francs = out.indexOf('Répartition · FC');
      expect(out.indexOf('Minerval'), inInclusiveRange(dollars, francs));
      expect(out.indexOf('Frais divers'), greaterThan(francs));
    });

    test('une seule devise porte aussi son suffixe (arbitrage 18/12)', () {
      final out = paper(
        model(
          tenders: const [
            TicketTenderLine(
              amountInCents: 6000,
              currency: 'USD',
              pivotCurrency: 'USD',
            ),
          ],
          allocations: const [
            TicketAllocationLine(
              label: 'Minerval',
              amountInCents: 6000,
              currency: 'USD',
            ),
          ],
        ),
      );
      expect(out, contains('Répartition · \$'));
      expect(out, isNot(contains('Répartition · FC')));
    });
  });

  group('frais en francs réglé en dollars, avec rendu (§2.2 B)', () {
    // 84 000 FC à 2 850 : 29,47 $ exacts, le parent donne 30 $, on lui rend
    // 1 500 FC. Le taux inverse ne tient pas en micro-unités (A2).
    final caseB = model(
      tenders: const [
        TicketTenderLine(
          amountInCents: 3000,
          currency: 'USD',
          pivotCurrency: 'CDF',
          rateMicros: 351,
          rateText: '0.000350877193',
        ),
      ],
      allocations: const [
        TicketAllocationLine(
          label: 'Minerval',
          amountInCents: 8400000,
          currency: 'CDF',
        ),
      ],
      changeGiven: const [Money(150000, 'CDF')],
    );

    test('le taux se lit au taux exact, retourné', () {
      final out = paper(caseB);
      expect(out, contains(r'2 850,00 FC / $'));
      expect(out, isNot(contains(r'0,00 $ / FC')));
    });

    test('le rendu s imprime, et ce n est pas une avance', () {
      final out = paper(caseB);
      expect(out, contains('Rendu de monnaie'));
      expect(out, contains('1 500 FC'));
      expect(caseB.advance.isEmpty, isTrue);
      expect(out, isNot(contains('Avance')));
    });

    test('la dérivée du frais n absorbe pas le rendu', () {
      expect(
        caseB.derivedAmountOf(caseB.allocations.single),
        const Money(2947, 'USD'),
      );
    });

    test('un rendu arrondi passe dans l arrondi, pas dans l avance', () {
      // 84 100 FC : rendu exact 1 400, arrondi à 1 500 ; roundingInCents = −100 FC.
      final rounded = model(
        tenders: const [
          TicketTenderLine(
            amountInCents: 3000,
            currency: 'USD',
            pivotCurrency: 'CDF',
            rateMicros: 351,
            rateText: '0.000350877193',
            roundingInCents: -10000,
          ),
        ],
        allocations: const [
          TicketAllocationLine(
            label: 'Minerval',
            amountInCents: 8410000,
            currency: 'CDF',
          ),
        ],
        changeGiven: const [Money(150000, 'CDF')],
      );
      expect(rounded.advance.isEmpty, isTrue);
    });
  });

  test('frais en dollars réglé en francs arrondi au 500 : aucune avance', () {
    // 33 $ à 2 860 = 94 380 FC exacts, perçu 94 500 FC, arrondi +120 FC.
    final caseA = model(
      tenders: const [
        TicketTenderLine(
          amountInCents: 9450000,
          currency: 'CDF',
          pivotCurrency: 'USD',
          rateMicros: 2860000000,
          roundingInCents: 12000,
        ),
      ],
      allocations: const [
        TicketAllocationLine(
          label: 'Minerval',
          amountInCents: 3300,
          currency: 'USD',
        ),
      ],
    );
    expect(caseA.advance.isEmpty, isTrue);
    final out = paper(caseA);
    expect(out, contains(r'2 860,00 FC / $'));
    expect(out, isNot(contains('Avance')));
  });

  group('mobile money et payeur (§2.3, §2.5)', () {
    final mm = model(
      tenders: const [
        TicketTenderLine(
          amountInCents: 6000,
          currency: 'USD',
          pivotCurrency: 'USD',
        ),
      ],
      allocations: const [
        TicketAllocationLine(
          label: 'Minerval',
          amountInCents: 6000,
          currency: 'USD',
        ),
      ],
      payerRelationshipName: 'Oncle / tante',
      mobileMoneyMethodName: 'Mobile money',
      mobileMoneyOperatorName: 'M-Pesa',
      externalReference: 'MP-778',
    );

    test('le moyen, l opérateur et la référence', () {
      final out = paper(mm);
      expect(out, contains('Moyen : Mobile money'));
      expect(out, contains('Opérateur : M-Pesa'));
      expect(out, contains('Réf. opération : MP-778'));
      expect(out, isNot(contains('Rendu de monnaie')));
    });

    test('le lien du payeur à côté de son nom', () {
      expect(paper(mm), contains('PAYEUR : MBALA PAUL (Oncle / tante)'));
    });

    test('rien de tout cela sur un versement en espèces ordinaire', () {
      final out = paper(
        model(tenders: mm.tenders, allocations: mm.allocations),
      );
      expect(out, isNot(contains('Moyen :')));
      expect(out, isNot(contains('(')));
    });
  });
}
