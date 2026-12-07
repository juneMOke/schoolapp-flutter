import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_result.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_zone.dart';
import 'package:school_app_flutter/features/resultats/domain/usecases/get_periodes_scolaires_usecase.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../test_helpers/reference_formats.dart';
import 'bulletins_fakes.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

const directorPerms = [
  'academics.result.read',
  'academics.grade.seal',
  'editique.write',
];
const clerkPerms = ['academics.result.read', 'academics.grade.enter'];

class Harness {
  final FakeBulletinsRepository repo = FakeBulletinsRepository(
    list: Right([
      for (var i = 1; i <= 6; i++)
        bulletin('$i', rang: i, nom: 'MUKENDI-KALOMBO'),
      bulletin('7'),
      bulletin('8', nom: 'SUMBU'),
    ]),
    cloture: const Right(
      ClotureResult(
        terminal: false,
        emis: 8,
        ignores: 0,
        numeros: ['CPL-BU-2627-000017', 'CPL-BU-2627-000024'],
      ),
    ),
  );
  late final BulletinsCubit bulletins = BulletinsCubit(
    GetPeriodesScolairesUseCase(FakeResultatsRepository(Right(cplPeriodes()))),
    repo,
  );
  late final ClotureCubit cloture = ClotureCubit(repo);
  late final BulletinPrintCubit print = BulletinPrintCubit(repo);

  Future<void> close() async {
    await bulletins.close();
    await cloture.close();
    await print.close();
  }

  Widget app(List<String> permissions) {
    final auth = _MockAuthBloc();
    final state = AuthState(
      status: AuthStatus.authenticated,
      permissions: permissions,
    );
    when(() => auth.state).thenReturn(state);
    whenListen(auth, Stream<AuthState>.value(state), initialState: state);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider.value(value: bulletins),
        BlocProvider.value(value: cloture),
        BlocProvider.value(value: print),
      ],
      child: MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: BulletinsZone(
              classe: 'Grade 10 Science',
              effectif: 8,
              onChangeClass: () {},
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  testAtReferenceFormats('les étapes et la liste tiennent', (
    tester,
    format,
  ) async {
    final h = Harness();
    await tester.runAsync(() => h.bulletins.open('c'));
    await tester.pumpWidget(h.app(directorPerms));
    await tester.pump();
    expect(find.text('Imprimer toute la classe'), findsOneWidget);
    expect(find.text('Reprendre la clôture'), findsOneWidget);
    await tester.runAsync(h.close);
  });

  testWidgets('direction : la prochaine étape se clôture après confirmation', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 1400));
    final h = Harness();
    await tester.runAsync(() => h.bulletins.open('c', selectedId: 'e1'));
    await tester.pumpWidget(h.app(directorPerms));
    await tester.pump();

    expect(
      find.textContaining('Prochaine étape à clôturer : Étape 3'),
      findsOneWidget,
    );
    await tester.tap(find.text("Clôturer l'étape 3"));
    await tester.pumpAndSettle();
    expect(
      find.text("Clôturer l'étape 3 de Grade 10 Science ?"),
      findsOneWidget,
    );
    expect(find.textContaining('chacun des 8 élèves'), findsOneWidget);
    expect(find.textContaining('étapes 1 à 3 sont figées'), findsOneWidget);

    // Annuler ne part pas.
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(h.repo.closed, isEmpty);

    await tester.tap(find.text("Clôturer l'étape 3"));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text("Clôturer l'étape 3").last);
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump();
    expect(h.repo.closed.single.toQuery(), {
      'classroomId': 'c',
      'sousPeriodeId': 'e3',
    });
    expect(h.cloture.state.status, ClotureStatus.done);
    expect(find.textContaining('8 bulletins émis'), findsOneWidget);
    await tester.runAsync(h.close);
  });

  testWidgets(
    'compte de saisie : pas de bouton de clôture, la note à la place',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = Harness();
      await tester.runAsync(() => h.bulletins.open('c'));
      await tester.pumpWidget(h.app(clerkPerms));
      await tester.pump();
      expect(find.text('Reprendre la clôture'), findsNothing);
      expect(find.textContaining("Clôturer l'étape"), findsNothing);
      expect(
        find.textContaining('La clôture est réservée à la direction'),
        findsOneWidget,
      );
      // Il ouvre et imprime quand même.
      expect(find.text('Imprimer toute la classe'), findsOneWidget);
      expect(find.text('Ouvrir'), findsNWidgets(8));
      await tester.runAsync(h.close);
    },
  );
}
