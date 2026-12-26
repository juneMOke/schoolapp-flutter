import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_personnel_file_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_card.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_states.dart';
import 'package:school_app_flutter/core/components/controls/collection_view_mode.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';

import '../hr_file_fixture.dart';
import '../hr_personnel_builders.dart';
import 'hr_personnel_harness.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  late MockStaffSnapshotSource source;

  setUp(() {
    source = MockStaffSnapshotSource();
    when(() => source.watch(any())).thenReturn(() {});
    when(source.pull).thenAnswer((_) async {});
  });

  Future<HrPersonnelCubit> pump(
    WidgetTester tester, {
    List<BlocProvider> providers = const [],
  }) => pumpHrScreen(
    tester,
    snapshot: snapshotOf(const []),
    source: source,
    extraProviders: providers,
    screen: const HrPersonnelFileScreen(),
  );

  Future<void> pumpFailure(
    WidgetTester tester,
    Failure failure, {
    List<BlocProvider> providers = const [],
  }) async {
    when(source.read).thenAnswer((_) async => Left(failure));
    await pump(tester, providers: providers);
    await tester.pumpAndSettle();
    // Un échec ne laisse ni chiffres ni filtres, et n'écrit rien.
    expect(find.byType(BannerTile), findsNothing);
    expect(find.byType(EditableText), findsNothing);
  }

  testWidgets('la première lecture : huit fantômes, sans tuile ni pied', (
    tester,
  ) async {
    final read = Completer<Either<Failure, StaffFileSnapshot>>();
    when(source.read).thenAnswer((_) => read.future);
    final cubit = await pump(tester);
    // Le départ de l'entrée, puis sa fin : à opacité nulle, rien ne se lit.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(HrFileSkeleton), findsOneWidget);
    expect(
      find.bySemanticsLabel('Chargement du fichier du personnel'),
      findsOneWidget,
    );
    expect(find.byType(BannerTile), findsNothing);
    expect(find.text('Permanents'), findsOneWidget);
    expect(find.byType(EditableText), findsOneWidget);
    expect(find.textContaining('au fichier'), findsNothing);

    cubit.setViewMode(CollectionViewMode.list);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(EteeloListSkeleton), findsOneWidget);

    cubit.setViewMode(CollectionViewMode.grid);
    read.complete(Right(mockupFile()));
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(12));
  });

  testWidgets('jamais téléchargé : « Réessayer » retire puis montre', (
    tester,
  ) async {
    var file = snapshotOf(const [], hasEverSynced: false);
    when(source.read).thenAnswer((_) async => Right(file));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(
      find.textContaining("n'a encore jamais été téléchargé"),
      findsOneWidget,
    );

    when(source.pull).thenAnswer((_) async => file = mockupFile());
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(12));
  });

  testWidgets('session expirée : « Se reconnecter » ramène à la connexion', (
    tester,
  ) async {
    final auth = _MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: const AuthState(status: AuthStatus.authenticated),
    );
    await pumpFailure(
      tester,
      const AuthFailure('401'),
      providers: [BlocProvider<AuthBloc>.value(value: auth)],
    );
    expect(find.text('Session expirée'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
    await tester.tap(find.text('Se reconnecter'));
    verify(() => auth.add(const AuthLogoutRequested())).called(1);
  });

  testWidgets('accès refusé : aucun « Réessayer »', (tester) async {
    await pumpFailure(tester, const UnauthorizedFailure('403'));
    expect(find.text('Accès refusé'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('erreur du serveur : son code, et « Réessayer »', (tester) async {
    await pumpFailure(
      tester,
      const ApiServerFailure(incidentId: 'ETL-500-RH71'),
    );
    expect(find.text('Erreur du serveur'), findsOneWidget);
    expect(find.text('Code incident : ETL-500-RH71'), findsOneWidget);

    when(source.read).thenAnswer((_) async => Right(mockupFile()));
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(12));
  });
}
