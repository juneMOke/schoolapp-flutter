import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_change.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_validator.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_rights.dart';

import '../../staff_builders.dart';
import '../pages/staff_agent_harness.dart';

const _today = '2026-12-26';
const _contract = StaffContract(
  id: 'c-1',
  staffMemberId: 'm-1',
  kind: StaffContractKind.permanent,
  effectiveFrom: '2025-09-01',
  recordedAt: '2025-09-01T08:00:00Z',
  syncState: RecordSyncState.synced,
  amount: Money(32000, 'USD'),
);
const _noPay = StaffAgentRights(profile: true, payRead: false, payWrite: false);
const _salary = StaffContractDraft(
  kind: StaffContractKind.permanent,
  effectiveFrom: '2026-12-01',
  amount: '250',
);

void main() {
  late StaffAgentHarness h;

  setUpAll(StaffAgentHarness.registerFallbacks);
  setUp(() {
    h = StaffAgentHarness()..stub();
    when(() => h.load(any())).thenAnswer(
      (call) async => Right(member(call.positionalArguments.single as String)),
    );
  });

  StaffAgentCubit creating({
    StaffMemberDraft draft = const StaffMemberDraft(id: 'new'),
    StaffAgentRights rights = StaffAgentRights.all,
    List<StaffMember> others = const [],
  }) {
    final cubit = StaffAgentCubit(
      ports: h.ports(),
      others: others,
      today: _today,
      draft: draft,
      rights: rights,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  Future<StaffAgentCubit> editing({
    List<StaffContract> contracts = const [_contract],
    StaffAgentRights rights = StaffAgentRights.all,
    StaffMember? agent,
  }) async {
    final existing =
        agent ??
        member('m-1', contracts: [for (final c in contracts) c.asPeriod]);
    when(
      () => h.loadContracts(any()),
    ).thenAnswer((_) async => Right(contracts));
    when(() => h.load(any())).thenAnswer((_) async => Right(existing));
    final cubit = StaffAgentCubit(
      ports: h.ports(),
      others: const [],
      today: _today,
      draft: StaffMemberDraft.of(existing),
      rights: rights,
      member: existing,
    );
    addTearDown(cubit.close);
    await cubit.start();
    await cubit.startEdit();
    return cubit;
  }

  group('création', () {
    test('aucune erreur au premier regard, puis on reste sur l étape', () {
      final cubit = creating();
      expect(cubit.state.visibleErrors, isEmpty);

      cubit.next();
      expect(cubit.state.step, 0);
      expect(cubit.state.visibleErrors.keys.every((f) => f.step == 0), isTrue);
      expect(cubit.state.visibleErrorSteps, {0});
    });

    test('on n atteint une étape qu après avoir validé la précédente', () {
      final cubit = creating(draft: completeDraft())..goTo(2);
      expect(cubit.state.step, 0);

      cubit
        ..next()
        ..next()
        ..goTo(0)
        ..goTo(2);
      expect(cubit.state.step, 2);
    });

    test('le contrat est exigé, et prend la date d entrée', () async {
      final cubit = creating(draft: completeDraft());
      expect(await cubit.save(), isFalse);
      expect(cubit.state.step, StaffAgentState.jobStep);
      expect(
        cubit.state.visibleContractErrors.keys,
        contains(StaffContractField.kind),
      );
      verifyNever(() => h.save(any()));

      cubit.updateDraft((d) => d.copyWith(entryDate: () => '2026-12-01'));
      cubit.updateContract(
        (d) => d.copyWith(
          kind: () => StaffContractKind.permanent,
          effectiveFrom: () => '2026-12-01',
        ),
      );
      cubit.updateDraft((d) => d.copyWith(entryDate: () => '2026-12-05'));
      expect(cubit.state.contract?.effectiveFrom, '2026-12-05');
    });

    test('sans droit sur la paie : aucun contrat demandé ni posé', () async {
      final cubit = creating(draft: completeDraft(), rights: _noPay);

      expect(await cubit.save(), isTrue);
      expect(cubit.state.notice, StaffAgentNotice.created);
      verifyNever(() => h.addContract(any(), any()));
      verifyNever(() => h.loadContracts(any()));
    });

    test('la fiche, puis son contrat, une seule fois', () async {
      final cubit = creating(draft: completeDraft())
        ..updateContract((_) => _salary);

      expect(await cubit.save(), isTrue);
      verifyInOrder([() => h.save(any()), () => h.addContract('new', _salary)]);
      expect(cubit.state.mode, StaffAgentMode.view);
      expect(cubit.state.contract, isNull);
      expect(await cubit.save(), isFalse);
      verifyNever(() => h.addContract(any(), any()));
    });

    test('un échec d écriture reste en saisie, sans rien perdre', () async {
      when(
        () => h.save(any()),
      ).thenAnswer((_) async => const Left(StorageFailure()));
      final cubit = creating(draft: completeDraft(), rights: _noPay);

      expect(await cubit.save(), isFalse);
      expect(cubit.state.mode, StaffAgentMode.create);
      expect(cubit.state.notice, StaffAgentNotice.saveFailed);
      expect(cubit.state.draft, completeDraft());
    });

    test('contrat en échec : la fiche ne se crée pas deux fois', () async {
      when(
        () => h.addContract(any(), any()),
      ).thenAnswer((_) async => const Left(StorageFailure()));
      final cubit = creating(draft: completeDraft())
        ..updateContract((_) => _salary);

      expect(await cubit.save(), isFalse);
      expect(cubit.state.mode, StaffAgentMode.edit);
      expect(cubit.state.contract, _salary);

      when(
        () => h.addContract(any(), any()),
      ).thenAnswer((_) async => const Right(unit));
      expect(await cubit.save(), isTrue);
      verify(() => h.save(any())).called(1);
      verify(() => h.addContract('new', _salary)).called(2);
    });

    test('quitter Enseignant efface les matières', () {
      final cubit = creating(
        draft: completeDraft().copyWith(branches: const ['Physique']),
      )..updateDraft((d) => d.copyWith(category: () => StaffCategory.support));

      expect(cubit.state.draft.branches, isEmpty);
    });
  });

  group('brouillon', () {
    final kept = StaffCreationDraft(member: completeDraft(), step: 1);

    test('repris de lui-même sur une page vierge', () async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(kept));
      final cubit = creating();
      await cubit.start();

      expect(cubit.state.draft, completeDraft());
      expect(cubit.state.step, 1);
      expect(cubit.state.draftStatus, StaffDraftStatus.restored);
    });

    test('proposé, jamais imposé, sur une page préremplie', () async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(kept));
      final cubit = creating(
        draft: const StaffMemberDraft(id: 'new', lastName: 'Zola'),
      );
      await cubit.start();
      expect(cubit.state.draft.lastName, 'Zola');
      expect(cubit.state.draftStatus, StaffDraftStatus.offered);

      cubit.resumeDraft();
      expect(cubit.state.draft, completeDraft());
    });

    test('oublié si la fiche existe déjà', () async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(kept));
      final cubit = creating(others: [member('new')]);
      await cubit.start();

      expect(cubit.state.draftStatus, StaffDraftStatus.none);
      verify(() => h.clearDraft()).called(1);
    });

    test(
      'gardé en partant, effacé à l abandon et à l enregistrement',
      () async {
        final leaving = creating()
          ..updateDraft((d) => d.copyWith(firstName: 'Paul'));
        await leaving.keepDraftAndLeave();
        final written =
            verify(() => h.saveDraft(captureAny())).captured.single
                as StaffCreationDraft;
        expect(written.member.firstName, 'Paul');

        final dropping = creating()
          ..updateDraft((d) => d.copyWith(firstName: 'Paul'));
        await dropping.abandonCreation();
        await dropping.close();
        verify(() => h.clearDraft()).called(1);
        verifyNever(() => h.saveDraft(any()));

        await creating(draft: completeDraft(), rights: _noPay).save();
        verify(() => h.clearDraft()).called(1);
      },
    );
  });

  group('modification', () {
    test('rien changé : rien ne part', () async {
      final cubit = await editing();

      expect(cubit.state.contract?.effectiveFrom, _today);
      expect(await cubit.save(), isTrue);
      expect(cubit.state.notice, StaffAgentNotice.unchanged);
      verifyNever(() => h.save(any()));
      verifyNever(() => h.addContract(any(), any()));
    });

    test('l identité seule : le contrat ne bouge pas', () async {
      final cubit = await editing(
        agent: member(
          'm-1',
          contracts: [_contract.asPeriod],
        ).withContracts([_contract.asPeriod]),
      );
      // Une fiche incomplète ne se laisse pas enregistrer : on la complète.
      cubit.updateDraft((_) => completeDraft().copyWith(firstName: 'Paul'));
      expect(cubit.state.contractChange, const NoStaffContractChange());

      expect(await cubit.save(), isTrue);
      verify(() => h.save(any())).called(1);
      verifyNever(() => h.addContract(any(), any()));
      verifyNever(
        () => h.correctContract(
          any(),
          reason: any(named: 'reason'),
          replacement: any(named: 'replacement'),
        ),
      );
    });

    test(
      'même date, autre montant : une correction, motif facultatif',
      () async {
        final cubit = await editing(rights: _payOnly)
          ..updateContract(
            (d) => d.copyWith(effectiveFrom: () => '2025-09-01', amount: '400'),
          );
        expect(
          cubit.state.contractChange,
          const CorrectStaffContractPeriod(_contract),
        );

        expect(await cubit.save(), isTrue);
        verify(
          () => h.correctContract(
            _contract,
            reason: '',
            replacement: any(named: 'replacement'),
          ),
        ).called(1);
        verifyNever(() => h.addContract(any(), any()));
      },
    );

    test('autre date : une nouvelle période', () async {
      final cubit = await editing(rights: _payOnly)
        ..updateContract((d) => d.copyWith(amount: '400'));

      expect(await cubit.save(), isTrue);
      verify(() => h.addContract('m-1', any())).called(1);
    });

    test('écarter un refus relit le serveur aussitôt', () async {
      final cubit = await editing();
      when(
        () => h.discardContract(_contract),
      ).thenAnswer((_) async => const Right(unit));

      expect(await cubit.discardContract(_contract), isTrue);

      expect(cubit.state.notice, StaffAgentNotice.contractDiscarded);
      verify(h.source.pull).called(1);
    });

    group('fin prévue', () {
      const dated = StaffContract(
        id: 'c-1',
        staffMemberId: 'm-1',
        kind: StaffContractKind.permanent,
        effectiveFrom: '2025-09-01',
        endsOn: '2027-06-30',
        recordedAt: '2025-09-01T08:00:00Z',
        syncState: RecordSyncState.synced,
        amount: Money(32000, 'USD'),
      );
      Future<StaffAgentCubit> open() =>
          editing(contracts: const [dated], rights: _payOnly);

      test('lue telle quelle : rien ne part', () async {
        final cubit = await open();

        expect(cubit.state.contract?.endsOn, '2027-06-30');
        expect(cubit.state.contractChange, const NoStaffContractChange());
      });

      test('gardée par une nouvelle période', () async {
        final cubit = await open()
          ..updateContract((d) => d.copyWith(amount: '400'));

        expect(await cubit.save(), isTrue);
        final sent =
            verify(() => h.addContract('m-1', captureAny())).captured.single
                as StaffContractDraft;
        expect(sent.endsOn, '2027-06-30');
      });

      test('gardée par une correction', () async {
        final cubit = await open()
          ..updateContract(
            (d) => d.copyWith(
              effectiveFrom: () => dated.effectiveFrom,
              amount: '400',
            ),
          );

        expect(await cubit.save(), isTrue);
        final sent =
            verify(
                  () => h.correctContract(
                    any(),
                    reason: any(named: 'reason'),
                    replacement: captureAny(named: 'replacement'),
                  ),
                ).captured.single
                as StaffContractDraft;
        expect(sent.endsOn, '2027-06-30');
      });
    });

    test('« 320 » et « 320,00 » sont le même salaire', () async {
      final cubit = await editing()
        ..updateContract((d) => d.copyWith(amount: '320,00'));

      expect(cubit.state.contractChange, const NoStaffContractChange());
    });

    test(
      'sans voir les montants, un contrat existant ne se saisit pas',
      () async {
        final cubit = await editing(
          rights: const StaffAgentRights(
            profile: true,
            payRead: false,
            payWrite: true,
          ),
        );

        expect(cubit.state.contract, isNull);
      },
    );

    test('Annuler rend la fiche', () async {
      final cubit = await editing()
        ..updateDraft((d) => d.copyWith(firstName: 'Paul'));
      expect(cubit.hasChanges, isTrue);

      cubit.cancelEdit();
      expect(cubit.state.mode, StaffAgentMode.view);
      expect(cubit.state.draft.firstName, 'Jean');
    });

    test('une fiche fautive saute à sa section', () async {
      final cubit = await editing(agent: member('m-1'));
      cubit
        ..updateDraft((_) => completeDraft().copyWith(district: ''))
        ..goTo(3);

      expect(await cubit.save(), isFalse);
      expect(cubit.state.step, 1);
      expect(cubit.state.visibleErrors.keys, [StaffField.district]);
    });
  });

  test(
    'renvoyer une fiche au numéro déjà pris la retrouve sous le nouveau',
    () async {
      final cubit = await editing(
        agent: member('m-1', syncState: RecordSyncState.failed),
      );
      cubit.cancelEdit();
      when(() => h.save(any())).thenAnswer((_) async => const Right('m-2'));
      when(() => h.load('m-2')).thenAnswer((_) async => Right(member('m-2')));

      expect(await cubit.retryMember(), isTrue);
      expect(cubit.state.member?.id, 'm-2');
    },
  );
}

const _payOnly = StaffAgentRights(
  profile: false,
  payRead: true,
  payWrite: true,
);
