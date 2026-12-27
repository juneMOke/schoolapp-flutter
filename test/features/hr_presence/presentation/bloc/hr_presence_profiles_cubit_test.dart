import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';
import 'package:school_app_flutter/features/hr_presence/domain/usecases/hr_attendance_stats_use_cases.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

import '../../hr_presence_builders.dart';

class _MockGet extends Mock implements GetHrAttendanceProfilesUseCase {}

void main() {
  late _MockGet get;

  setUpAll(() => registerFallbackValue(const HrProfileScope.year()));

  setUp(() {
    get = _MockGet();
    when(() => get(any())).thenAnswer((_) async => Right(profilesOf()));
  });

  HrPresenceProfilesCubit build() {
    final cubit = HrPresenceProfilesCubit(
      getProfiles: get,
      yearStart: DateTime(2026, 9, 1),
      now: () => DateTime(2026, 10, 23, 10),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  List<String> ids(HrPresenceProfilesState state) =>
      state.visibleRows.map((r) => r.agent.staffMemberId).toList();

  test('s\'ouvre sur le mois en cours ; l\'année relit le serveur', () async {
    final cubit = build();
    await cubit.load();
    verify(() => get(const HrProfileScope.month('2026-10'))).called(1);

    await cubit.setYearly(true);
    verify(() => get(const HrProfileScope.year())).called(1);
    // Le mois est gardé pour le retour à la vue mensuelle.
    expect(cubit.state.month, '2026-10');
  });

  test('les tuiles comptent tout le personnel, filtres ou pas', () async {
    final cubit = build();
    await cubit.load();
    const counts = {
      PresenceProfile.exemplary: 1,
      PresenceProfile.regular: 1,
      PresenceProfile.late: 0,
      PresenceProfile.absentee: 1,
      PresenceProfile.notEvaluated: 0,
    };
    expect(cubit.state.profileCounts, counts);
    cubit
      ..toggleProfile(PresenceProfile.exemplary)
      ..setText('ruth');
    expect(ids(cubit.state), ['a-2']);
    expect(cubit.state.profileCounts, counts);
    // Un second appui retire le filtre.
    cubit
      ..toggleProfile(PresenceProfile.exemplary)
      ..setText('');
    expect(ids(cubit.state), ['a-3', 'a-2', 'a-1']);
  });

  test('recherche (nom, fonction, matricule) et catégorie', () async {
    final cubit = build();
    await cubit.load();
    cubit.setText('secretaire');
    expect(ids(cubit.state), ['a-1']);
    cubit.setText('AG-a-3');
    expect(ids(cubit.state), ['a-3']);
    cubit
      ..setText('')
      ..setCategory(StaffCategory.teacher);
    expect(ids(cubit.state), ['a-3', 'a-2']);
    cubit.clearFilters();
    expect(cubit.state.hasFilters, isFalse);
  });

  test('un tri prend son sens d\'usage, puis s\'inverse ; la page revient '
      'à la première', () async {
    final cubit = build();
    await cubit.load();
    cubit
      ..setPage(2)
      ..sortBy(HrProfileSort.rate);
    expect(cubit.state.page, 1);
    expect(ids(cubit.state), ['a-1', 'a-3', 'a-2']);
    cubit.sortBy(HrProfileSort.rate);
    expect(ids(cubit.state), ['a-2', 'a-3', 'a-1']);
    cubit.sortBy(HrProfileSort.late);
    expect(cubit.state.ascending, isFalse);
  });

  test('le mois en cours est celui de l\'école, pas de la tablette', () {
    // 1er novembre 00:30 à Lubumbashi = 31 octobre 23:30 à Kinshasa.
    final cubit = HrPresenceProfilesCubit(
      getProfiles: get,
      now: () => DateTime.utc(2026, 10, 31, 22, 30),
    );
    addTearDown(cubit.close);
    expect(cubit.state.currentMonth, '2026-10');
  });

  test('le mois ne passe ni le mois en cours ni la rentrée', () async {
    final cubit = build();
    await cubit.load();
    await cubit.stepMonth(1);
    expect(cubit.state.month, '2026-10');
    await cubit.stepMonth(-1);
    expect(cubit.state.month, '2026-09');
    expect(cubit.state.canStepBack, isFalse);
  });

  test('l\'adresse : l\'année, ou un mois lisible et permis', () async {
    final cubit = build();
    await cubit.load();
    await cubit.applyLocation(yearly: false, month: '2026-09');
    expect(cubit.state.month, '2026-09');
    await cubit.applyLocation(yearly: false, month: '2027-01');
    expect(cubit.state.month, '2026-10');
    await cubit.applyLocation(yearly: true);
    expect(cubit.state.yearly, isTrue);
  });

  test('l\'adresse : tri, sens, et l\'agent ouvert sur son mois ou son '
      'année', () async {
    final cubit = build();
    await cubit.load();
    await cubit.applyLocation(
      yearly: true,
      sort: HrProfileSort.late,
      ascending: true,
      agentId: 'a-2',
    );
    expect(cubit.state.sort, HrProfileSort.late);
    expect(cubit.state.ascending, isTrue);
    expect(cubit.state.openAgent, (id: 'a-2', annual: true));
    await cubit.applyLocation(yearly: true, month: '2026-09', agentId: 'a-2');
    expect(cubit.state.openAgent, (id: 'a-2', annual: false));
    expect(cubit.state.month, '2026-09');
  });

  test(
    'la fenêtre change de mois : en mensuel la page relit, en annuel non',
    () async {
      final cubit = build();
      await cubit.load();
      cubit.openAgent('a-1');
      expect(cubit.state.openAgent, (id: 'a-1', annual: false));
      await cubit.followScope('2026-09', annual: false);
      verify(() => get(const HrProfileScope.month('2026-09'))).called(1);
      cubit.closeAgent();

      await cubit.setYearly(true);
      clearInteractions(get);
      cubit.openAgent('a-1');
      expect(cubit.state.openAgent, (id: 'a-1', annual: true));
      // Le même mois : seule la bascule change.
      await cubit.followScope(cubit.state.month, annual: false);
      expect(cubit.state.openAgent, (id: 'a-1', annual: false));
      await cubit.followScope('2026-10', annual: true);
      expect(cubit.state.openAgent, (id: 'a-1', annual: true));
      await cubit.followScope('2026-10', annual: false);
      expect(cubit.state.openAgent, (id: 'a-1', annual: false));
      expect(cubit.state.yearly, isTrue);
      verifyNever(() => get(any()));
      // Une case de l'année ouvre son mois.
      cubit
        ..closeAgent()
        ..openAgent('a-3', month: '2026-09');
      expect(cubit.state.month, '2026-09');
      expect(cubit.state.openAgent, (id: 'a-3', annual: false));
    },
  );

  test('la relecture silencieuse garde la liste sur un échec', () async {
    final cubit = build();
    await cubit.load();
    when(
      () => get(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('—')));
    final seen = <HrPresenceProfilesStatus>[];
    final sub = cubit.stream.listen((state) => seen.add(state.status));
    await cubit.refresh();
    await sub.cancel();
    expect(seen, isEmpty);
    expect(cubit.state.status, HrPresenceProfilesStatus.ready);
    expect(cubit.state.staff, hasLength(3));
  });
}
