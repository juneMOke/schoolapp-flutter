import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_change.dart';

const _today = '2026-12-26';

StaffContract _period(
  String id,
  String from, {
  String? until,
  int cents = 32000,
}) => StaffContract(
  id: id,
  staffMemberId: 'm-1',
  kind: StaffContractKind.permanent,
  effectiveFrom: from,
  endsOn: until,
  recordedAt: '2026-09-01T08:00:00Z',
  syncState: RecordSyncState.synced,
  amount: Money(cents, 'USD'),
);

/// Ce qu'une saisie fait au contrat — donc à la paie.
void main() {
  late List<StaffContract> contracts;
  late StaffContractDraft opening;

  void open(List<StaffContract> periods) {
    contracts = periods;
    opening = StaffContractChanges.openingOf(periods, _today);
  }

  /// La saisie, un geste après l'autre, comme la page l'enchaîne.
  StaffContractDraft type(
    List<StaffContractDraft Function(StaffContractDraft)> gestures,
  ) => gestures.fold(
    opening,
    (draft, gesture) => StaffContractChanges.follow(
      before: draft,
      after: gesture(draft),
      opening: opening,
      contracts: contracts,
    ),
  );

  StaffContractChange decide(StaffContractDraft draft) =>
      StaffContractChanges.decide(
        draft: draft,
        opening: opening,
        contracts: contracts,
      );

  StaffContractDraft from(StaffContractDraft d, String day) =>
      d.copyWith(effectiveFrom: () => day);

  test('contrat en vigueur : à compter d\'aujourd\'hui, rien ne part', () {
    open([_period('c-1', '2024-09-01')]);
    expect(opening.effectiveFrom, _today);
    expect(decide(opening), const NoStaffContractChange());
  });

  test('seule la fin change : le contrat en vigueur prend fin, il ne '
      'reprendra pas', () {
    open([_period('c-1', '2024-09-01')]);
    final draft = type([(d) => d.copyWith(endsOn: () => '2026-12-31')]);

    final change = decide(draft);
    expect(change, CorrectStaffContractPeriod(contracts.single));
    final sent = StaffContractChanges.submitted(draft, change);
    expect(sent.effectiveFrom, '2024-09-01');
    expect(sent.endsOn, '2026-12-31');
  });

  test('la fin retirée d\'un contrat en vigueur le corrige aussi', () {
    open([_period('c-1', '2024-09-01', until: '2027-06-30')]);
    final draft = type([(d) => d.copyWith(endsOn: () => null)]);
    expect(decide(draft), CorrectStaffContractPeriod(contracts.single));
  });

  group('contrat fini', () {
    setUp(() => open([_period('c-1', '2026-09-01', until: '2026-11-30')]));

    test('la date reste à choisir : la fiche seule ne reconduit rien', () {
      expect(opening.effectiveFrom, isNull);
      expect(opening.endsOn, isNull);
      expect(decide(opening), const NoStaffContractChange());
    });

    test('reconduit à l\'identique dès que la date est choisie', () {
      expect(
        decide(type([(d) => from(d, _today)])),
        const NewStaffContractPeriod(),
      );
    });

    for (final dateFirst in [true, false]) {
      test('son salaire corrigé garde sa fin (date d\'abord : $dateFirst)', () {
        StaffContractDraft date(StaffContractDraft d) => from(d, '2026-09-01');
        StaffContractDraft pay(StaffContractDraft d) =>
            d.copyWith(amount: '350');
        final draft = type(dateFirst ? [date, pay] : [pay, date]);

        expect(draft.endsOn, '2026-11-30');
        expect(draft.amount, '350');
        expect(decide(draft), CorrectStaffContractPeriod(contracts.single));
      });
    }

    test('la date changée d\'avis : la fin de la période visée ne suit '
        'pas', () {
      final draft = type([
        (d) => from(d, '2026-09-01'),
        (d) => from(d, _today),
      ]);
      expect(draft.endsOn, isNull);
      expect(decide(draft), const NewStaffContractPeriod());
    });
  });

  test('viser une période plus ancienne montre ses termes, pas ceux du '
      'contrat en cours', () {
    open([
      _period('c-1', '2024-09-01', until: '2025-08-31', cents: 25000),
      _period('c-2', '2025-09-01'),
    ]);
    final draft = type([(d) => from(d, '2024-09-01')]);
    expect(draft.endsOn, '2025-08-31');
    expect(decide(draft), const NoStaffContractChange());
  });

  group('une période de plus, avec une fin', () {
    test('l\'ancienne, restée ouverte, reprendra : on le dit', () {
      open([_period('c-1', '2024-09-01')]);
      final draft = type([
        (d) => d.copyWith(amount: '400', endsOn: () => '2027-01-31'),
      ]);
      expect(decide(draft), const NewStaffContractPeriod());
      expect(StaffContractChanges.resumingAfter(draft, contracts)?.id, 'c-1');
    });

    test('rien ne reprend sans fin, après une période finie, ou si une '
        'autre prend la suite', () {
      open([_period('c-1', '2024-09-01')]);
      final endless = type([(d) => d.copyWith(amount: '400')]);
      expect(StaffContractChanges.resumingAfter(endless, contracts), isNull);

      final ended = endless.copyWith(endsOn: () => '2027-01-31');
      expect(
        StaffContractChanges.resumingAfter(ended, [
          _period('c-1', '2024-09-01', until: '2027-01-15'),
        ]),
        isNull,
      );
      expect(
        StaffContractChanges.resumingAfter(ended, [
          _period('c-1', '2024-09-01'),
          _period('c-2', '2027-01-15'),
        ]),
        isNull,
      );
    });
  });
}
