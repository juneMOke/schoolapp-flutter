import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_request.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';

import '../fake_fee_schedule_repository.dart';
import '../fee_schedule_fixture.dart';

void main() {
  late FakeFeeScheduleRepository repo;
  var ids = 0;

  FeeEditorCubit editorFor(FeeEditorRequest r) =>
      FeeEditorCubit(repo, r, newId: () => 'new-${++ids}');

  setUp(() => repo = FakeFeeScheduleRepository());

  group('création', () {
    test('rien ne part tant que le nom manque ; le refus tremble', () async {
      final c = editorFor(FeeEditorRequest.create(demoData, levelIds: {'p4'}));
      await c.save();
      expect(c.state.problem, FeeDraftProblem.nameRequired);
      expect(c.state.attempt, 1);
      await c.save();
      expect(c.state.attempt, 2);
      expect(repo.created, isEmpty);
      await c.close();
    });

    test('un frais complet part en ligne avec un id choisi une fois', () async {
      final c = editorFor(FeeEditorRequest.create(demoData, levelIds: {'p4'}))
        ..setName("Frais d'examen")
        ..setTotal(6000);
      final uid = c.state.rows.single.uid;
      c
        ..setDay(uid, DateTime(2026, 10, 1))
        ..setAmount(uid, 6000);
      repo.writeResult = const Left(NetworkFailure());
      await c.save();
      expect(c.state.status, FeeEditorStatus.failed);
      expect(c.state.name, "Frais d'examen");
      repo.writeResult = const Right(FeeWriteOutcome(feeItemId: 'new-1'));
      await c.save();
      expect(c.state.status, FeeEditorStatus.saved);
      expect(repo.created.map((w) => w.id).toSet(), {repo.created.first.id});
      final w = repo.created.last;
      expect(w.levelIds, ['p4']);
      expect(w.installments.single.amountInCents, 6000);
      expect(w.currency, 'USD');
      expect(w.academicYearId, demoYear.id);
      await c.close();
    });

    test('répartir à parts égales réécrit les montants (reste au dernier)', () {
      final c = editorFor(FeeEditorRequest.create(demoData))
        ..setTotal(1000)
        ..addRow()
        ..addRow();
      final rev = c.state.amountsRevision;
      c.splitEqually();
      expect([for (final r in c.state.rows) r.value.cents], [333, 333, 334]);
      expect(c.state.amountsRevision, rev + 1);
      c.close();
    });

    test('sans niveau choisi, le refus le dit', () async {
      final c = editorFor(FeeEditorRequest.create(demoData))
        ..setName('X')
        ..setTotal(100);
      final uid = c.state.rows.single.uid;
      c
        ..setDay(uid, DateTime(2026, 10, 1))
        ..setAmount(uid, 100);
      await c.save();
      expect(c.state.problem, FeeDraftProblem.levelsRequired);
      c.toggleLevel('p1');
      expect(c.state.problem, isNull);
      await c.close();
    });
  });

  group('modification', () {
    final scolarite = demoItems[1];

    test("préremplit l'échéancier de la classe", () {
      final c = editorFor(FeeEditorRequest.edit(demoData, scolarite, 'p4'));
      expect(c.state.mode, FeeEditorMode.edit);
      expect(c.state.totalCents, 24000);
      expect(c.state.rows, hasLength(3));
      c.close();
    });

    test('la portée « tout le cycle » envoie les six classes', () async {
      final c = editorFor(FeeEditorRequest.edit(demoData, scolarite, 'p4'))
        ..setScope(FeeEditScope.wholeCycle);
      await c.save();
      expect(repo.updated.single.levelIds, hasLength(6));
      expect(repo.updated.single.id, 'fi-sco');
      await c.close();
    });

    test('un frais absent de la classe s\'y ajoute, échéancier repris', () {
      final c = editorFor(FeeEditorRequest.edit(demoData, scolarite, 'm1'));
      expect(c.state.mode, FeeEditorMode.addToLevel);
      expect(c.state.rows, hasLength(3));
      expect(c.targetLevels, ['m1']);
      c.close();
    });

    test('supprimer retire le frais de la classe affichée', () async {
      final c = editorFor(FeeEditorRequest.edit(demoData, scolarite, 'p4'))
        ..askDelete();
      expect(c.state.confirmingDelete, isTrue);
      repo.writeResult = const Right(
        FeeWriteOutcome(feeItemId: 'fi-sco', archived: true),
      );
      await c.delete();
      expect(repo.deleted.single, ('fi-sco', 'p4'));
      expect(c.state.status, FeeEditorStatus.deleted);
      expect(c.state.outcome!.archived, isTrue);
      await c.close();
    });

    test(
      'un refus du serveur garde la saisie et referme la confirmation',
      () async {
        final c = editorFor(FeeEditorRequest.edit(demoData, scolarite, 'p4'))
          ..askDelete();
        repo.writeResult = const Left(UnauthorizedFailure());
        await c.delete();
        expect(c.state.status, FeeEditorStatus.failed);
        expect(c.state.confirmingDelete, isFalse);
        c.setName('Scolarité');
        expect(c.state.status, FeeEditorStatus.editing);
        await c.close();
      },
    );
  });
}
