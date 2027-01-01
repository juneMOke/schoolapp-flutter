import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_movement.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/movement_row.dart';

import '../../treasury_fixtures.dart';

void main() {
  (String, String?) split(MovementSource source, String label) =>
      MovementColumns.split(
        CashMovement(
          id: 'mv',
          registerId: usdRegister.id,
          currency: usdRegister.currency,
          cashDay: demoDay,
          businessDay: demoDay,
          occurredAt: DateTime.utc(2026, 10, 22, 8),
          direction: MovementDirection.inflow,
          amountInCents: 2000,
          source: source,
          nature: MovementNature.entry,
          label: label,
        ),
      );

  test('un frais dont le nom porte un tiret garde l élève à part', () {
    expect(
      split(
        MovementSource.fees,
        'Minerval — tranche 1/7 — Kabongo Mwamba · 6e A',
      ),
      ('Minerval — tranche 1/7', 'Kabongo Mwamba · 6e A'),
    );
    expect(split(MovementSource.fees, 'Minerval'), ('Minerval', null));
  });

  test('une dépense dont l intitulé porte un tiret garde son type', () {
    expect(split(MovementSource.expense, 'Divers — Goûter — réunion'), (
      'Divers',
      'Goûter — réunion',
    ));
  });
}
