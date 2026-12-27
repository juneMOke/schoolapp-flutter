import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_parts.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_register_page.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/usecases/staff_attendance_use_cases.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_commands.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrivals_timeline.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_banner.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_row.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/to_mark_row.dart';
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

void main() {
  setUpAll(() => registerFallbackValue(<StaffAttendanceRecord>[]));

  final snapshot = StaffAttendanceSnapshot(
    members: [
      member(
        'm-1',
        lastName: 'Kalala',
        firstName: 'Didier',
        contracts: [
          period(StaffContractKind.vacataire, payMode: StaffPayMode.hourly),
        ],
      ),
      member('m-2', lastName: 'Mayala', firstName: 'Ruth'),
    ],
    records: const {},
    locks: const {},
    settings: StaffAttendanceSettings.defaults,
    schoolYear: const SchoolYearBounds(start: '2026-09-01'),
    hasEverSynced: true,
  );

  late GoRouter router;
  final saved = <List<StaffAttendanceRecord>>[];

  /// Monte l'écran. [permissions] : `null` monte sans session (la porte
  /// laisse tout passer). [location] : monté sous un routeur, à cette adresse.
  Future<StaffAttendanceCubit> pump(
    WidgetTester tester, {
    List<String>? permissions,
    String? location,
    StaffAttendanceSnapshot? data,
    DateTime Function()? clock,
  }) async {
    final now = clock ?? () => DateTime(2026, 9, 29, 7, 35);
    saved.clear();
    final load = _MockLoad();
    final save = _MockSave();
    when(() => save(any())).thenAnswer((call) async {
      saved.add(call.positionalArguments.first as List<StaffAttendanceRecord>);
      return const Right(unit);
    });
    final signals = _MockSignals();
    when(() => signals.watch(any())).thenReturn(() {});
    when(() => signals.pull()).thenAnswer((_) async {});
    when(
      () => load(
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => Right(data ?? snapshot));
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
    Widget screen = BlocProvider.value(
      value: cubit..load(),
      child: HrPresenceRegisterScreen(now: now),
    );
    if (permissions != null) {
      final auth = _MockAuthBloc();
      final state = AuthState(
        status: AuthStatus.authenticated,
        permissions: permissions,
      );
      when(() => auth.state).thenReturn(state);
      whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
      screen = BlocProvider<AuthBloc>.value(value: auth, child: screen);
    }
    final page = Scaffold(body: screen);
    if (location == null) {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: page,
        ),
      );
    } else {
      router = GoRouter(
        initialLocation: location,
        routes: [
          GoRoute(path: '/rh-presences/:ecran', builder: (_, _) => page),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
    }
    await tester.pump();
    await tester.pump();
    return cubit;
  }

  String address() => router.routerDelegate.currentConfiguration.uri.toString();

  Future<void> showList(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Liste détaillée'));
    await tester.tap(find.text('Liste détaillée'));
    await tester.pumpAndSettle();
  }

  testWidgets('la file d\'arrivée d\'abord, deux colonnes sur un poste', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    await pump(tester);

    expect(find.byType(ToMarkRow), findsNWidgets(2));
    expect(find.byType(ArrivalsTimeline), findsOneWidget);
    expect(find.byType(RegisterListRow), findsNothing);
    expect(find.textContaining('Le préfet ou le censeur pointe'), findsOne);
  });

  testWidgets('sans contrat ce jour-là, l\'agent reste affiché mais n\'est '
      'pas attendu', (tester) async {
    setTestWindow(tester, const Size(1280, 900));
    final contract = [period(StaffContractKind.permanent)];
    final cubit = await pump(
      tester,
      data: StaffAttendanceSnapshot(
        members: [
          member('m-1', lastName: 'Kalala', contracts: contract),
          member('m-2', lastName: 'Mayala', contracts: const []),
        ],
        records: const {},
        locks: const {},
        settings: StaffAttendanceSettings.defaults,
        schoolYear: const SchoolYearBounds(start: '2026-09-01'),
        hasEverSynced: true,
      ),
    );

    expect(find.byType(ToMarkRow), findsNWidgets(2));
    expect(cubit.state.register.expected.single.member.id, 'm-1');
    expect(find.textContaining(' / 1', findRichText: true), findsOneWidget);
  });

  testAtReferenceFormats('la file d\'arrivée tient', (tester, format) async {
    await pump(tester);
    expect(find.byType(ToMarkRow), findsWidgets);
    expect(
      find.byType(ArrivalsTimeline),
      format.size.width >= 1280 ? findsOneWidget : anything,
    );
  });

  testAtReferenceFormats('la liste détaillée tient', (tester, format) async {
    await pump(tester);
    await showList(tester);
    expect(find.byType(RegisterListRow), findsWidgets);
  });

  testWidgets('à l\'heure puis en retard : le bouton « Arrivé » suit '
      'l\'horloge', (tester) async {
    setTestWindow(tester, const Size(1280, 900));
    await pump(tester, clock: () => DateTime(2026, 9, 29, 7, 35));
    expect(find.text('Arrivé'), findsNWidgets(2));

    await pump(tester, clock: () => DateTime(2026, 9, 29, 7, 52));
    expect(find.text('Arrivé · en retard'), findsNWidgets(2));
    expect(find.textContaining('La tolérance est passée'), findsOneWidget);
  });

  testWidgets('« Absent » demande si l\'absence est justifiée ; fermer ne '
      'pointe personne', (tester) async {
    setTestWindow(tester, const Size(1280, 900));
    await pump(tester);
    await tester.tap(find.text('Absent').first);
    await tester.pumpAndSettle();
    expect(find.text('L’absence est-elle justifiée ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
  });

  testWidgets('« Arrivé » pointe l\'agent et propose « Annuler »', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 900));
    await pump(tester);
    await tester.tap(find.text('Arrivé').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(saved.single.single.status, PresenceStatus.present);
    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Arrivée à 07:35'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(saved.last.single.status, PresenceStatus.none);
  });

  testWidgets('au téléphone, glisser à droite pointe ; un petit glissé '
      'revient', (tester) async {
    setTestWindow(tester, const Size(360, 740));
    await pump(tester);
    final row = find.byType(ToMarkRow).first;
    await tester.ensureVisible(row);
    await tester.drag(row, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);

    await tester.drag(row, const Offset(140, 0));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(saved.single.single.status, PresenceStatus.present);
  });

  testWidgets('sans le droit d\'écrire, la file se lit et le geste dit '
      'pourquoi', (tester) async {
    setTestWindow(tester, const Size(1280, 900));
    await pump(tester, permissions: [Perm.hrAttendanceRead.wire]);
    expect(find.text('Tous présents'), findsNothing);
    expect(find.text('Valider le rapport'), findsNothing);
    await tester.tap(find.text('Arrivé').first);
    await tester.pump();
    expect(saved, isEmpty);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  group('l\'adresse', () {
    testWidgets('un lien rouvre son jour, sa vue et ses filtres', (
      tester,
    ) async {
      final cubit = await pump(
        tester,
        location:
            '/rh-presences/registre?jour=2026-09-25&vue=list'
            '&categorie=teacher&statut=none',
      );
      await tester.pumpAndSettle();

      expect(cubit.state.day, '2026-09-25');
      expect(cubit.state.viewMode, CollectionViewMode.list);
      expect(cubit.state.dayQuery.category, StaffCategory.teacher);
      expect(cubit.state.dayQuery.status, PresenceStatus.none);
    });

    testWidgets('la date ouvre le calendrier ; le jour choisi s\'inscrit', (
      tester,
    ) async {
      await pump(tester, location: '/rh-presences/registre');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Choisir un jour'));
      await tester.pumpAndSettle();
      final dialog = find.byType(DatePickerDialog);
      final picker = tester.widget<DatePickerDialog>(dialog);
      // Bornes des flèches : la rentrée → le dernier jour ouvré.
      expect(picker.firstDate, DateTime(2026, 9, 1));
      expect(picker.lastDate, DateTime(2026, 9, 29));
      expect(picker.selectableDayPredicate!(DateTime(2026, 9, 26)), isFalse);
      Navigator.of(tester.element(dialog)).pop(DateTime(2026, 9, 22));
      await tester.pumpAndSettle();

      expect(address(), '/rh-presences/registre?jour=2026-09-22');
    });

    testWidgets('Précédent du navigateur après un geste pose la question ; '
        '« Rester » remet l\'adresse sur le jour affiché', (tester) async {
      // Ruth est déjà pointée en retard ; pointer Didier touche le jour.
      final cubit = await pump(
        tester,
        location: '/rh-presences/registre',
        data: StaffAttendanceSnapshot(
          members: snapshot.members,
          records: const {
            'm-2': {
              '2026-09-29': StaffAttendanceRecord(
                id: 'r-2',
                staffMemberId: 'm-2',
                workDate: '2026-09-29',
                status: PresenceStatus.late,
                lateMinutes: 22,
              ),
            },
          },
          locks: const {},
          settings: StaffAttendanceSettings.defaults,
          schoolYear: const SchoolYearBounds(start: '2026-09-01'),
          hasEverSynced: true,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Arrivé').first);
      await tester.tap(find.text('Arrivé').first);
      await tester.pumpAndSettle();

      // Ce que fait Précédent : l'adresse change, la route reste.
      router.go('/rh-presences/registre?jour=2026-09-25');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Registre du mardi 29 septembre 2026.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Rester'));
      await tester.pumpAndSettle();

      expect(cubit.state.day, '2026-09-29');
      expect(address(), '/rh-presences/registre');
    });

    testWidgets('passer en liste s\'inscrit dans l\'adresse', (tester) async {
      await pump(tester, location: '/rh-presences/registre');
      await tester.pumpAndSettle();

      await showList(tester);

      expect(address(), '/rh-presences/registre?vue=list');
    });

    testWidgets('changer de jour s\'inscrit ; « Aujourd\'hui » rend '
        'l\'adresse nue', (tester) async {
      await pump(tester, location: '/rh-presences/registre');
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Jour précédent'));
      await tester.pumpAndSettle();
      expect(address(), '/rh-presences/registre?jour=2026-09-28');

      await tester.tap(find.text('Aujourd\'hui'));
      await tester.pumpAndSettle();
      expect(address(), '/rh-presences/registre');
    });

    testWidgets('un samedi recule au vendredi ; un jour illisible ou à venir '
        'garde le dernier jour ouvré', (tester) async {
      final cubit = await pump(
        tester,
        location: '/rh-presences/registre?jour=2026-09-26',
      );
      await tester.pumpAndSettle();
      expect(cubit.state.day, '2026-09-25');

      router.go('/rh-presences/registre?jour=2026-02-30');
      await tester.pumpAndSettle();
      expect(cubit.state.day, '2026-09-29');

      router.go('/rh-presences/registre?jour=2026-10-05');
      await tester.pumpAndSettle();
      expect(cubit.state.day, '2026-09-29');
    });

    testWidgets('un jour d\'avant l\'année scolaire revient au dernier jour '
        'ouvré', (tester) async {
      final cubit = await pump(
        tester,
        location: '/rh-presences/registre?jour=2026-08-28',
      );
      await tester.pumpAndSettle();
      expect(cubit.state.day, '2026-09-29');
    });
  });

  group('les réglages (E2)', () {
    testWidgets('sans hr.attendance.manage, l\'horaire se lit sans s\'ouvrir', (
      tester,
    ) async {
      await pump(
        tester,
        permissions: [Perm.hrAttendanceRead.wire, Perm.hrAttendanceWrite.wire],
      );

      final inBanner = find.descendant(
        of: find.byType(RegisterBanner),
        matching: find.byIcon(Icons.wb_twilight),
      );
      expect(inBanner, findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsNothing);
      await tester.tap(find.textContaining('tolérance'));
      await tester.pumpAndSettle();
      expect(find.byType(KubaPopin), findsNothing);
    });

    testWidgets('la direction ouvre les réglages', (tester) async {
      await pump(
        tester,
        permissions: [
          Perm.hrAttendanceRead.wire,
          Perm.hrAttendanceWrite.wire,
          Perm.hrAttendanceManage.wire,
        ],
      );

      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      await tester.tap(find.textContaining('tolérance'));
      await tester.pumpAndSettle();
      expect(find.byType(KubaPopin), findsOneWidget);
    });
  });

  testWidgets('les flèches du jour offrent 48 dp au doigt', (tester) async {
    await pump(tester);

    for (final button in tester.widgetList(find.byType(RegisterBannerButton))) {
      final size = tester.getSize(find.byWidget(button));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    expect(find.byType(RegisterBannerButton), findsWidgets);
  });
}
