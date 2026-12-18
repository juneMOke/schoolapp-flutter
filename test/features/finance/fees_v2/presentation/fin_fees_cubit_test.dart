import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_cubit.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_address.dart';

import '../fake_fee_schedule_repository.dart';
import '../fee_schedule_fixture.dart';

void main() {
  final context = AcademicYearContext(
    academicYear: demoYear,
    schoolLevelGroups: demoCycles,
  );
  late FakeFeeScheduleRepository repo;
  late FinFeesCubit cubit;

  setUp(() {
    repo = FakeFeeScheduleRepository();
    cubit = FinFeesCubit(repo, now: () => DateTime.utc(2026, 9, 5, 9));
  });

  tearDown(() => cubit.close());

  test(
    'le premier chargement pose le premier cycle qui a des classes',
    () async {
      await cubit.load(context);
      expect(cubit.state.status, FinFeesStatus.ready);
      expect(cubit.state.cycleId, 'mat');
      expect(cubit.state.levelId, 'm1');
    },
  );

  test("l'adresse choisit la classe et en déduit le cycle", () async {
    cubit.applyAddress(view: FinFeesView.grid, levelId: 'p4');
    await cubit.load(context);
    expect(cubit.state.view, FinFeesView.grid);
    expect(cubit.state.cycleId, 'pri');
    expect(cubit.state.levelId, 'p4');
  });

  test('une classe inconnue de l\'adresse retombe sur la première', () async {
    cubit.applyAddress(levelId: 'zz');
    await cubit.load(context);
    expect(cubit.state.levelId, 'm1');
  });

  test('changer de cycle prend sa première classe', () async {
    await cubit.load(context);
    cubit.selectCycle('pri');
    expect(cubit.state.levelId, 'p1');
  });

  test(
    'ouvrir une classe depuis la grille revient à la vue par classe',
    () async {
      await cubit.load(context);
      cubit
        ..setView(FinFeesView.grid)
        ..openLevel('p4');
      expect(cubit.state.view, FinFeesView.byClass);
      expect(cubit.state.levelId, 'p4');
    },
  );

  test(
    'retrouver un frais le déplie et rejoue le halo à chaque demande',
    () async {
      await cubit.load(context);
      cubit.toggleCollapsed('fi-sco');
      expect(cubit.state.collapsed, contains('fi-sco'));
      cubit.highlight('fi-sco', rank: 2);
      final first = cubit.state.highlight!;
      expect(cubit.state.collapsed, isNot(contains('fi-sco')));
      expect(first.rank, 2);
      cubit.highlight('fi-sco', rank: 2);
      expect(cubit.state.highlight!.seq, isNot(first.seq));
    },
  );

  test('un échec de lecture garde la panne', () async {
    repo.loadFailure = const StorageFailure('db');
    await cubit.load(context);
    expect(cubit.state.status, FinFeesStatus.failure);
    expect(cubit.state.failure, isA<StorageFailure>());
  });

  test('le jour de l\'école est celui de Kinshasa', () {
    final late = FinFeesCubit(
      repo,
      now: () => DateTime.utc(2026, 9, 4, 23, 30),
    );
    expect(late.today, DateTime(2026, 9, 5));
    late.close();
  });

  test("l'adresse s'écrit en clair", () async {
    await cubit.load(context);
    cubit
      ..selectLevel('p4')
      ..setView(FinFeesView.grid);
    expect(FinFeesAddress.toParams(cubit.state), {
      'vue': 'grille',
      'cycle': 'pri',
      'classe': 'p4',
    });
    expect(FinFeesAddress.viewOf('grille'), FinFeesView.grid);
    expect(FinFeesAddress.viewOf('nimporte'), isNull);
  });
}
