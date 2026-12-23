import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_sheet.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_primitives.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

/// Le ticket de perception : le nom de l'élève en gras, les libellés en
/// maigre, leurs valeurs en gras (demande du 2026-12-23).
void main() {
  final model = TicketReceiptModel(
    schoolName: 'Complexe scolaire Eteelo',
    studentFullName: 'Banza Tshiala Patrick',
    matriculationNumber: 'MAT-0012',
    annualMatriculationNumber: '26-0451',
    classroomName: '2ème maternelle',
    cashierFullName: 'Ilunga Céline',
    payerFullName: 'Banza Lwanga Jonathan',
    reference: 'FA-2026-0049',
    isProvisional: false,
    paidAt: DateTime(2026, 9, 5, 10, 19),
    tenders: const [],
    allocations: const [],
    remainingBalance: MoneyBag.empty,
    labels: provisionalTicketLabels(AppLocalizationsFr()),
  );

  String strong(TicketLine l) => [
    for (final r in l.runs)
      if (r.bold) r.text.trim(),
  ].join();

  for (final columns in [48, 32]) {
    test('$columns colonnes : nom et valeurs en gras, libellés en maigre', () {
      final lines = TicketTextLayout.renderRich(model, columns: columns);
      final text = [for (final l in lines) l.text];
      expect(
        lines.firstWhere((l) => l.text == 'BANZA TSHIALA PATRICK').bold,
        isTrue,
      );
      for (final value in ['MAT-0012', '26-0451', 'FA-2026-0049']) {
        final line = lines.firstWhere((l) => l.text.contains(value));
        expect(strong(line), value);
        expect(line.runs.first.bold, isFalse);
      }
      // Le gras n'ajoute ni ne retire un caractère.
      for (final l in lines) {
        expect([for (final r in l.runs) r.text].join(), l.text);
      }
      expect(text, TicketTextLayout.render(model, columns: columns));
    });
  }

  test('une valeur repliée reste grasse, un libellé replié reste maigre', () {
    final sheet = TicketSheet(24, strongValues: true);
    const label = 'Un libelle vraiment tres long :';
    sheet.field(
      label,
      () => TicketTextPrimitives.addOptional(
        sheet.lines,
        label,
        'une valeur longue aussi',
        sheet.width,
      ),
    );
    final runs = [for (final l in sheet.build()) ...l.runs];
    String of(bool bold) => [
      for (final r in runs)
        if (r.bold == bold) r.text.trim(),
    ].join(' ');
    expect(of(false), label);
    expect(of(true), 'une valeur longue aussi');
  });

  test('sans la demander, un gabarit ne change pas (ticket de vente)', () {
    final sheet = TicketSheet(48);
    sheet.field('Date :', () => sheet.lines.add('Date : 05/09/2026'));
    expect(sheet.build().single, const TicketLine('Date : 05/09/2026'));
  });
}
