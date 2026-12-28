import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/pages/class_timetable_page.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_day_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/states/class_timetable_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../../helpers/capture_bench.dart';
import 'support/live_timetable.dart';
import 'support/timetable_bench.dart';
import 'support/timetable_samples.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  group('l’adresse', () {
    testWidgets('classe, vue, jour et semaine s’y lisent (ET26)', (
      tester,
    ) async {
      final cubit = timetableCubit(sampleState(published7a()));
      when(() => cubit.load(pull: any(named: 'pull'))).thenAnswer((_) async {});
      GetIt.instance.registerFactory<ClassTimetableCubit>(() => cubit);
      addTearDown(() => GetIt.instance.unregister<ClassTimetableCubit>());
      final router = GoRouter(
        initialLocation: '/et?classe=7a&vue=day&jour=THU&semaine=2027-01-18',
        routes: [
          GoRoute(
            path: '/et',
            builder: (_, _) =>
                Scaffold(body: ClassTimetablePage(clock: () => sampleNow)),
          ),
        ],
      );
      addTearDown(router.dispose);
      tester.view
        ..physicalSize = const Size(1280, 1800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      verify(() => cubit.selectClass('7a')).called(1);
      verify(() => cubit.setWeek(DateTime.utc(2027, 1, 18))).called(1);
      verify(() => cubit.setMode(ClassTimetableMode.day)).called(1);
      verify(() => cubit.setDay(Weekday.thu)).called(1);
    });

    late LiveTimetable live;
    late GoRouter router;

    Future<void> openAt(WidgetTester tester, String address) async {
      GetIt.instance.registerFactory<ClassTimetableCubit>(live.cubit);
      addTearDown(() => GetIt.instance.unregister<ClassTimetableCubit>());
      router = GoRouter(
        initialLocation: address,
        routes: [
          GoRoute(
            path: '/et',
            builder: (_, _) =>
                Scaffold(body: ClassTimetablePage(clock: () => sampleNow)),
          ),
        ],
      );
      addTearDown(router.dispose);
      tester.view
        ..physicalSize = const Size(1280, 1800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
    }

    Map<String, String> query() =>
        router.routeInformationProvider.value.uri.queryParameters;

    testWidgets('un geste s’y écrit, Précédent le défait', (tester) async {
      live = LiveTimetable();
      await openAt(tester, '/et?classe=7a');
      await tester.tap(find.text('Jour').last);
      await tester.pumpAndSettle();
      expect(query(), {'classe': '7a', 'vue': 'day'});
      await tester.binding.handlePushRoute('/et?classe=7a');
      await tester.pumpAndSettle();
      expect(query(), {'classe': '7a'});
      expect(find.byType(ClassDayView), findsNothing);
    });

    testWidgets('la classe reprise de la mémoire s’y corrige sans entrée '
        'd’historique', (tester) async {
      live = LiveTimetable();
      when(() => live.memory.read()).thenAnswer((_) async => '7a');
      final kinds = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        (call) async {
          if (call.method == 'routeInformationUpdated') {
            final args = call.arguments as Map;
            kinds.add((args['uri'], args['replace']));
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.navigation,
          null,
        ),
      );
      await openAt(tester, '/et');
      expect(query(), {'classe': '7a'});
      expect(kinds.last, ('/et?classe=7a', true));

      await tester.tap(find.text('Jour').last);
      await tester.pumpAndSettle();
      expect(kinds.last, ('/et?classe=7a&vue=day', false));
    });

    testWidgets('une classe inconnue en sort', (tester) async {
      live = LiveTimetable();
      await openAt(tester, '/et?classe=partie');
      expect(query(), isEmpty);
      verifyNever(() => live.memory.write(any()));
    });
  });

  group('erreurs', () {
    const failures = <String, (Failure, bool)>{
      'réseau': (NetworkFailure(), true),
      '401': (InvalidCredentialsFailure(), false),
      '403': (UnauthorizedFailure(), false),
      '500': (ServerFailure(), true),
    };
    for (final MapEntry(key: name, value: (failure, retry))
        in failures.entries) {
      testWidgets('$name : ${retry ? '' : 'pas de '}« Réessayer »', (
        tester,
      ) async {
        await CaptureBench.pump(
          tester,
          Scaffold(
            body: ClassTimetableErrorState(failure: failure, onRetry: () {}),
          ),
        );
        expect(find.text('Réessayer'), retry ? findsOneWidget : findsNothing);
        await CaptureBench.shoot(tester, 'erreur-$name');
      });
    }
  });

  group('droits', () {
    Future<void> openAs(
      WidgetTester tester,
      List<String> permissions,
      ClassTimetableState state,
    ) async {
      final auth = _MockAuthBloc();
      when(() => auth.state).thenReturn(
        AuthState(status: AuthStatus.authenticated, permissions: permissions),
      );
      await CaptureBench.pump(
        tester,
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: timetableScreen(timetableCubit(state)),
        ),
        size: const Size(1280, 1800),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('`schedule.read` consulte et imprime, sans construire', (
      tester,
    ) async {
      await openAs(tester, ['schedule.read'], sampleState(published7a()));
      expect(find.text('Imprimer'), findsWidgets);
      expect(find.text('Modifier'), findsNothing);
      expect(find.text('Copier…'), findsNothing);
    });

    testWidgets('un brouillon ne se montre pas à qui consulte', (tester) async {
      await openAs(tester, [
        'schedule.read',
        'schedule.write',
      ], sampleState(draft8b()));
      expect(find.text('Cours à placer'), findsOneWidget);
      await openAs(tester, ['schedule.read'], sampleState(draft8b()));
      expect(find.text('Cours à placer'), findsNothing);
      expect(find.textContaining('Brouillon'), findsNothing);
      expect(find.text("Créer l'emploi du temps"), findsNothing);
    });

    testWidgets('`schedule.write` construit', (tester) async {
      await openAs(tester, [
        'schedule.read',
        'schedule.write',
      ], sampleState(published7a()));
      expect(find.text('Modifier'), findsWidgets);
    });
  });
}
