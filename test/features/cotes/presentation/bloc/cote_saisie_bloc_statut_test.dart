import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';

import 'fake_cotes_repository.dart';

/// Abs / Disp, « C'est juste » et « Annuler » (spec Saisie v2, R7 et R8).
void main() {
  late FakeCotesRepository repository;
  late CoteSaisieBloc bloc;
  final key = demoKey('P1');

  CoteSaisieReady ready() => bloc.state as CoteSaisieReady;
  CoteCell cell() => ready().cells.cell('e1', 'fr', 'P1') ?? CoteCell(key: key);

  Future<void> open([List<CoteCell> cells = const []]) async {
    repository = FakeCotesRepository(cells: cells);
    bloc = CoteSaisieBloc(repository)..add(const CoteSaisieOpened('c1'));
    await pumpEventQueue();
  }

  Future<void> send(CoteSaisieEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> enter(String raw) async {
    final base = cell();
    bloc.add(CoteCellTyped(key, raw, base));
    await send(CoteCellCommitted(key, raw, base));
  }

  tearDown(() => bloc.close());

  test('Abs pose le statut, le redemander l\'enlève', () async {
    await open();
    await send(CoteStatutToggled(key, CoteStatut.absent));
    expect(cell().displayedStatut, CoteStatut.absent);
    expect(repository.statuts, [(key, CoteStatut.absent)]);

    await send(CoteStatutToggled(key, CoteStatut.absent));
    expect(cell().isBlank, isTrue);
    expect(repository.saved, [(key, null)]);
  });

  test('A en pleine frappe remplace la frappe', () async {
    await open();
    final base = cell();
    bloc.add(CoteCellTyped(key, '1', base));
    await send(CoteStatutToggled(key, CoteStatut.dispense, base: base));

    expect(cell().displayedStatut, CoteStatut.dispense);
    expect(bloc.uncommittedCell.value, isFalse);
    expect(ready().replacement, isNull);
  });

  test('« C\'est juste » garde la note et ne s\'annonce pas', () async {
    await open([CoteCell(key: key, serverCote: 0)]);
    await send(CoteValuesConfirmed([key]));

    expect((cell().ownValue, cell().isVerified), (0, true));
    expect(repository.confirmed, [key]);
    expect(ready().replacement, isNull);
  });

  test('une première note ne propose pas « Annuler »', () async {
    await open();
    await enter('12');

    expect(ready().replacement, isNull);
  });

  test('« Annuler » rend la note d\'avant, et sa confirmation', () async {
    await open([CoteCell(key: key, serverCote: 14, serverVerifiee: true)]);
    await enter('16');
    final replacement = ready().replacement!;
    expect((replacement.before.ownValue, replacement.after.ownValue), (14, 16));

    await send(CoteReplacementUndone(replacement));

    expect((cell().ownValue, cell().isVerified), (14, true));
    expect(repository.saved.last, (key, 14.0));
    expect(repository.confirmed, [key]);
    expect(ready().replacement, replacement);
  });

  test('« Annuler » trop tard : la case a changé depuis', () async {
    await open([CoteCell(key: key, serverCote: 14)]);
    await enter('16');
    final first = ready().replacement!;
    await enter('17');

    await send(CoteReplacementUndone(first));

    expect(cell().ownValue, 17);
  });

  test('l\'appareil refuse : la case revient, et cela se dit', () async {
    await open([CoteCell(key: key, serverCote: 14)]);
    repository.failWrites = true;
    await send(CoteStatutToggled(key, CoteStatut.absent));

    expect(cell().ownValue, 14);
    expect(ready().storageFailures, 1);
    expect(ready().replacement, isNull);
  });
}
