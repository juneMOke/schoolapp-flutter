import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_register_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrival_card.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/everyone_marked.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_filters.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_identity.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_head.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_row.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_progress_ring.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_time_link.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/to_mark_row.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../test_helpers/reference_formats.dart';
import '../../staff/staff_builders.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockLoad extends Mock implements LoadStaffAttendanceUseCase {}

class _MockSignals extends Mock implements StaffSyncSignals {}

class _MockSave extends Mock implements SaveStaffAttendanceUseCase {}

class _MockGesture extends Mock
    implements RecordStaffAttendanceGestureUseCase {}

class _MockSettings extends Mock
    implements SaveStaffAttendanceSettingsUseCase {}

const _day = '2026-09-29';
const _step = Duration(milliseconds: 100);

/// La tablette simulée : ce qui s'enregistre se relit.
class _Tablet {
  final Map<String, Map<String, StaffAttendanceRecord>> records = {};
  final saved = <StaffAttendanceRecord>[];

  /// Tant qu'il n'est pas fini, la lecture attend.
  Completer<void>? reading;
  Failure? failure;

  void put(StaffAttendanceRecord record) =>
      (records[record.staffMemberId] ??= {})[record.workDate] = record;

  StaffAttendanceSnapshot get snapshot => StaffAttendanceSnapshot(
    members: [
      for (final (id, name) in const [
        ('m-1', 'Kalala'),
        ('m-2', 'Mayala'),
        ('m-3', 'Ngoyi'),
      ])
        member(
          id,
          lastName: name,
          firstName: 'Ruth',
          contracts: [period(StaffContractKind.permanent)],
        ),
    ],
    records: {
      for (final e in records.entries) e.key: {...e.value},
    },
    locks: const {},
    settings: StaffAttendanceSettings.defaults,
    schoolYear: const SchoolYearBounds(start: '2026-09-01'),
    hasEverSynced: true,
  );
}

StaffAttendanceRecord _record(
  String id,
  PresenceStatus status, {
  String? arrival,
  int late = 0,
  RecordSyncState sync = RecordSyncState.synced,
}) => StaffAttendanceRecord(
  id: 'r-$id',
  staffMemberId: id,
  workDate: _day,
  status: status,
  arrival: ClockTime.tryParse(arrival),
  lateMinutes: late,
  syncState: sync,
);

void main() {
  setUpAll(() => registerFallbackValue(<StaffAttendanceRecord>[]));

  late _Tablet tablet;
  late _MockAuthBloc auth;
  setUp(() => tablet = _Tablet());

  Future<StaffAttendanceCubit> pump(
    WidgetTester tester, {
    DateTime Function()? clock,
    bool reduced = false,
    Size size = const Size(1280, 900),
  }) async {
    setTestWindow(tester, size);
    final now = clock ?? () => DateTime(2026, 9, 29, 7, 35);
    final load = _MockLoad();
    when(
      () => load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async {
      await tablet.reading?.future;
      final failure = tablet.failure;
      return failure == null ? Right(tablet.snapshot) : Left(failure);
    });
    final save = _MockSave();
    when(() => save(any())).thenAnswer((call) async {
      for (final record
          in call.positionalArguments.first as List<StaffAttendanceRecord>) {
        tablet
          ..saved.add(record)
          ..put(record);
      }
      return const Right(unit);
    });
    final signals = _MockSignals();
    when(() => signals.watch(any())).thenReturn(() {});
    when(() => signals.pull()).thenAnswer((_) async {});
    final cubit = StaffAttendanceCubit(
      load: load,
      signals: signals,
      commands: StaffAttendanceCommands(
        save: save,
        gesture: _MockGesture(),
        settings: _MockSettings(),
        now: now,
      ),
      now: now,
    );
    addTearDown(cubit.close);
    auth = _MockAuthBloc();
    final session = AuthState(
      status: AuthStatus.authenticated,
      permissions: [
        Perm.hrAttendanceRead.wire,
        Perm.hrAttendanceWrite.wire,
        Perm.hrAttendanceManage.wire,
      ],
    );
    when(() => auth.state).thenReturn(session);
    whenListen(auth, const Stream<AuthState>.empty(), initialState: session);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child!,
        ),
        home: BlocProvider<AuthBloc>.value(
          value: auth,
          child: Scaffold(
            body: BlocProvider.value(
              value: cubit..load(),
              child: HrPresenceRegisterScreen(now: now),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return cubit;
  }

  Finder inCard(String text) => find.descendant(
    of: find.byType(ArrivalCard),
    matching: find.textContaining(text, findRichText: true),
  );

  Finder rowOf(String name) => find.ancestor(
    of: find.textContaining(name),
    matching: find.byType(ToMarkRow),
  );

  Future<void> arrive(WidgetTester tester, String name) => tester.tap(
    find.descendant(of: rowOf(name), matching: find.text('Arrivé')),
  );

  Future<void> run(WidgetTester tester, int milliseconds) async {
    for (var i = 0; i < milliseconds; i += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  group('l\'envoi refusé', () {
    testWidgets('se voit et se relance depuis la file d\'arrivée', (
      tester,
    ) async {
      tablet
        ..put(
          _record(
            'm-1',
            PresenceStatus.present,
            arrival: '07:14',
            sync: RecordSyncState.failed,
          ),
        )
        ..put(
          _record('m-2', PresenceStatus.absent, sync: RecordSyncState.failed),
        );
      await pump(tester);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Envoi refusé'), findsNWidgets(2));
      final retry = find.text('Envoi refusé — Réessayer');
      expect(retry, findsNWidgets(2));
      final button = find.ancestor(
        of: retry.first,
        matching: find.byWidgetPredicate((w) => w is TextButton),
      );
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));

      await tester.ensureVisible(retry.first);
      await tester.tap(retry.first);
      await tester.pump();
      expect(tablet.saved.single.staffMemberId, 'm-1');
      expect(tablet.saved.single.status, PresenceStatus.present);
      expect(tablet.saved.single.arrival?.wire, '07:14');
      await tester.pumpAndSettle();
    });

    testWidgets('dit son motif en clair dans la liste détaillée aussi', (
      tester,
    ) async {
      tablet.put(
        _record(
          'm-1',
          PresenceStatus.present,
          arrival: '07:14',
          sync: RecordSyncState.failed,
        ),
      );
      await pump(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Liste détaillée'));
      await tester.pumpAndSettle();

      final retry = find.text('Envoi refusé — Réessayer');
      expect(retry, findsOneWidget);
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(tablet.saved.single.staffMemberId, 'm-1');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('session expirée : « Se reconnecter » ferme la session', (
    tester,
  ) async {
    tablet.failure = const AuthFailure();
    await pump(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Se reconnecter'));
    verify(() => auth.add(const AuthLogoutRequested())).called(1);
  });

  group('le chargement', () {
    testWidgets('garde le jour et les filtres, et se dit', (tester) async {
      tablet.reading = Completer<void>();
      final handle = tester.ensureSemantics();
      await pump(tester);

      expect(find.text('Mardi 29 septembre 2026'), findsOneWidget);
      expect(find.byType(RegisterFilters), findsOneWidget);
      expect(find.text('À pointer'), findsOneWidget);
      expect(find.byType(RegisterProgressRing), findsNothing);
      expect(find.textContaining('tolérance'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('Chargement du registre')),
        findsOneWidget,
      );
      handle.dispose();

      // Le mot tapé pendant la lecture reste après.
      await tester.enterText(find.byType(TextField), 'kal');
      tablet.reading!.complete();
      await tester.pumpAndSettle();
      expect(find.text('kal'), findsOneWidget);
      expect(find.byType(ToMarkRow), findsOneWidget);
    });

    testWidgets('en liste, l\'en-tête est déjà là', (tester) async {
      tablet.reading = Completer<void>();
      await pump(tester);
      await tester.tap(find.text('Liste détaillée'));
      await tester.pump();
      expect(find.byType(RegisterListHeader), findsOneWidget);
      tablet.reading!.complete();
      await tester.pumpAndSettle();
    });
  });

  group('les messages', () {
    testWidgets('un retard dit ses minutes', (tester) async {
      await pump(tester, clock: () => DateTime(2026, 9, 29, 7, 52));
      await tester.tap(find.text('Arrivé · en retard').first);
      await tester.pump();
      await tester.pump();
      expect(find.text('Arrivée à 07:52 (22 min)'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('une absence dit ce qu\'elle devient en paie', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Absent').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Absent · non justifié'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text('Non justifiée : compte dans la retenue du mois'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('« Tous présents » dit où en est l\'envoi ; effacer dit '
        '« remis à pointer »', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Tous présents'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Envoi au serveur en cours'), findsOneWidget);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Remettre à pointer').first);
      // L'annonce d'avant s'efface d'abord.
      await run(tester, 600);
      expect(find.textContaining('remis à pointer'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('en liste, pointé ou non, une ligne a la même hauteur et '
      'l\'heure 48 dp', (tester) async {
    tablet.put(_record('m-1', PresenceStatus.present, arrival: '07:14'));
    await pump(tester);
    await tester.tap(find.text('Liste détaillée'));
    await tester.pumpAndSettle();

    final heights = {
      for (final element in find.byType(RegisterListRow).evaluate())
        element.size!.height,
    };
    expect(heights, hasLength(1));
    final row = tester.getRect(find.byType(RegisterListRow).first);
    final name = tester.getRect(
      find.descendant(
        of: find.byType(RegisterIdentity).first,
        matching: find.textContaining('KALALA', findRichText: true),
      ),
    );
    final hour = tester.getRect(find.text('07:14'));
    expect((name.top + hour.bottom) / 2, closeTo(row.center.dy, 2));
    final link = find.byType(RegisterTimeLink).first;
    expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
    // Le haut de la zone, remontée sur le nom, répond aussi.
    await tester.tapAt(tester.getRect(link).topCenter + const Offset(0, 4));
    await tester.pumpAndSettle();
    expect(find.byType(KubaPopin), findsOneWidget);
  });

  testWidgets('à 1172, le jour, l\'horaire et les gestes tiennent sur une '
      'rangée', (tester) async {
    await pump(tester, size: const Size(1172, 900));
    final day = tester.getRect(find.text('Mardi 29 septembre 2026'));
    final hours = tester.getCenter(find.textContaining('tolérance 10').first);
    expect(day.height, lessThan(40));
    expect((hours.dy - day.center.dy).abs(), lessThan(24));
  });

  testWidgets('le passage au retard s\'annonce', (tester) async {
    await pump(tester, clock: () => DateTime(2026, 9, 29, 7, 52));
    final live = find.ancestor(
      of: find.textContaining('La tolérance est passée'),
      matching: find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.liveRegion ?? false),
      ),
    );
    expect(live, findsOneWidget);
    await tester.pumpAndSettle();
  });

  group('le mouvement', () {
    testWidgets('« Arrivé » est écrit avant que la ligne parte ; elle entre '
        'ensuite dans « Arrivés »', (tester) async {
      await pump(tester);
      await tester.pumpAndSettle();
      await arrive(tester, 'KALALA');
      await tester.pump();
      await tester.pump();
      expect(tablet.saved.single.status, PresenceStatus.present);
      expect(rowOf('KALALA'), findsOneWidget);
      expect(inCard('KALALA'), findsNothing);

      await run(tester, 600);
      expect(inCard('KALALA'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(rowOf('KALALA'), findsNothing);
    });

    testWidgets('« Annuler » pendant le départ rend la ligne, qui se pointe '
        'encore', (tester) async {
      await pump(tester);
      await tester.pumpAndSettle();
      await arrive(tester, 'KALALA');
      await tester.pump();
      await tester.pump(_step);
      final action = tester.widget<SnackBarAction>(find.byType(SnackBarAction));
      action.onPressed();
      await tester.pump();
      await tester.pump();
      expect(tablet.saved.last.status, PresenceStatus.none);
      await tester.pumpAndSettle();
      expect(rowOf('KALALA'), findsOneWidget);
      expect(inCard('KALALA'), findsNothing);

      await arrive(tester, 'KALALA');
      await tester.pumpAndSettle();
      expect(tablet.saved.last.status, PresenceStatus.present);
      expect(inCard('KALALA'), findsOneWidget);
    });

    testWidgets('trois agents pointés à la suite : tous écrits, aucune ligne '
        'ne bouge sous le doigt, « Annuler » porte sur le dernier', (
      tester,
    ) async {
      await pump(tester);
      await tester.pumpAndSettle();
      final last = tester.getTopLeft(rowOf('NGOYI'));
      await arrive(tester, 'KALALA');
      await run(tester, 80);
      await arrive(tester, 'MAYALA');
      await run(tester, 80);
      expect(tester.getTopLeft(rowOf('NGOYI')), last);
      await arrive(tester, 'NGOYI');
      await tester.pump();
      await tester.pump();
      expect(tablet.saved, hasLength(3));
      await run(tester, 1500);
      expect(find.byType(ArrivalCard), findsNWidgets(3));
      expect(find.byType(EveryoneMarked), findsOneWidget);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(tablet.saved.last.staffMemberId, 'm-3');
      expect(rowOf('NGOYI'), findsOneWidget);
      expect(find.byType(ArrivalCard), findsNWidgets(2));
    });

    testWidgets('mouvement réduit : la ligne passe d\'un coup', (tester) async {
      await pump(tester, reduced: true);
      await arrive(tester, 'KALALA');
      await tester.pump();
      await tester.pump();
      expect(rowOf('KALALA'), findsNothing);
      expect(inCard('KALALA'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('au téléphone, au-delà de 90 px la ligne part ; « Absent » '
        'annulé la ramène', (tester) async {
      await pump(tester, size: const Size(360, 740));
      await tester.pumpAndSettle();
      final row = rowOf('KALALA');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      final name = find.textContaining('KALALA');
      final home = tester.getTopLeft(name);

      await tester.drag(row, const Offset(-140, 0));
      await tester.pumpAndSettle();
      expect(find.text('L’absence est-elle justifiée ?'), findsOneWidget);
      await tester.ensureVisible(find.text('Annuler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('L’absence est-elle justifiée ?'), findsNothing);
      expect(tablet.saved, isEmpty);
      expect(tester.getTopLeft(name.first), home);

      final drag = await tester.startGesture(tester.getCenter(row));
      await drag.moveBy(const Offset(40, 0));
      await drag.moveBy(const Offset(110, 0));
      await tester.pump();
      expect(find.text('Présent'), findsOneWidget);
      await drag.up();
      await tester.pump();
      expect(tablet.saved.single.status, PresenceStatus.present);
      await tester.pumpAndSettle();
      expect(row, findsNothing);
      expect(find.text('Arrivés · 1'), findsOneWidget);
    });
  });
}
