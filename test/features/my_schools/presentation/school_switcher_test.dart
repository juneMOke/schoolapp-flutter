import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_switcher_button.dart';

import '../my_schools_samples.dart';
import 'my_schools_harness.dart';

class _MockSync extends MockCubit<SyncStatusState> implements SyncStatusCubit {}

void main() {
  setUpAll(loadFonts);

  Widget bar() => const Scaffold(
    backgroundColor: Color(0xFF14405A),
    body: Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: SchoolSwitcherButton(),
      ),
    ),
  );

  MySchoolsBench bench() => MySchoolsBench(status: AuthStatus.authenticated);

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byType(SchoolSwitcherButton));
    await tester.pumpAndSettle();
  }

  testWidgets('la liste nomme les écoles et leurs points', (tester) async {
    final b = bench();
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await open(tester);
    expect(find.text("CHANGER D'ÉCOLE"), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Toutes mes écoles'), findsOneWidget);
    // L'école ouverte porte sa coche, pas son nombre de points.
    expect(find.text('4'), findsNWidgets(2));
    await b.shoot(tester, 'selecteur');
  });

  for (final MapEntry(key: name, value: size) in kFormats.entries) {
    testWidgets('tient sur $name, texte ×1,3', (tester) async {
      final b = bench();
      await b.pump(tester, bar(), size: size, scale: 1.3);
      await open(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Toutes mes écoles').hitTestable(), findsOneWidget);
      if (name == 'telephone') await b.shoot(tester, 'selecteur-telephone');
    });
  }

  testWidgets('une seule école : rien à ouvrir', (tester) async {
    final b = bench()
      ..repository.list = Right(
        Dated(MySchoolsWire.list(mySchoolsJson(count: 1))),
      );
    await b.pump(tester, bar(), size: const Size(1280, 800));
    expect(find.byIcon(Icons.unfold_more_rounded), findsNothing);
    await open(tester);
    expect(find.text("CHANGER D'ÉCOLE"), findsNothing);
  });

  testWidgets('choisir une école demande à y entrer', (tester) async {
    final b = bench();
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await open(tester);
    await tester.tap(find.text('Limete'));
    await tester.pumpAndSettle();
    expect(b.entered, ['li']);
  });

  testWidgets('choisir l’école ouverte ne fait rien', (tester) async {
    final b = bench();
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await open(tester);
    await tester.tap(find.text('Gombe').last);
    await tester.pumpAndSettle();
    expect(b.entered, isEmpty);
  });

  testWidgets('« Toutes mes écoles » quitte l’école sans déconnecter', (
    tester,
  ) async {
    final b = bench();
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await open(tester);
    await tester.tap(find.text('Toutes mes écoles'));
    await tester.pumpAndSettle();
    verify(() => b.auth.add(const AuthSchoolListRequested())).called(1);
  });

  testWidgets('accès retiré : cela se dit, et la liste reste à un appui', (
    tester,
  ) async {
    final b = bench();
    final sync = _MockSync();
    whenListen(
      sync,
      Stream.value(const SyncStatusState(status: SyncStatus.accessRevoked)),
      initialState: const SyncStatusState(status: SyncStatus.synced),
    );
    await b.pump(
      tester,
      BlocProvider<SyncStatusCubit>.value(value: sync, child: bar()),
      size: const Size(360, 740),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining("Vous n'avez plus accès"), findsOneWidget);
    await tester.tap(find.text('Toutes mes écoles'));
    await tester.pumpAndSettle();
    verify(() => b.auth.add(const AuthSchoolListRequested())).called(1);
  });

  testWidgets('école ouverte sortie de la liste : on peut en changer', (
    tester,
  ) async {
    final all = MySchoolsWire.list(mySchoolsJson());
    final b = bench()
      ..repository.list = Right(
        Dated(
          MySchools(
            isPlatform: false,
            groupName: all.groupName,
            schools: [all.schools.firstWhere((s) => s.id == 'li')],
          ),
        ),
      );
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await tester.tap(find.byType(SchoolSwitcherButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Limete'));
    await tester.pumpAndSettle();
    expect(b.entered, ['li']);
  });

  testWidgets('Échap referme la liste', (tester) async {
    final b = bench();
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text("CHANGER D'ÉCOLE"), findsNothing);
  });

  testWidgets('des saisies en attente s’annoncent ; « Rester » reste', (
    tester,
  ) async {
    final b = bench()..pending = 2;
    await b.pump(tester, bar(), size: const Size(1280, 800));
    await open(tester);
    await tester.tap(find.text('Limete'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 saisies de cette école'), findsOneWidget);
    await tester.tap(find.text('Rester'));
    await tester.pumpAndSettle();
    expect(b.entered, isEmpty);

    await open(tester);
    await tester.tap(find.text('Limete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Quitter l'école"));
    await tester.pumpAndSettle();
    expect(b.entered, ['li']);
  });
}
