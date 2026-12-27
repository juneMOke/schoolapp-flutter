import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_list_query.dart';
import 'package:school_app_flutter/features/my_schools/presentation/pages/my_schools_page.dart';

import '../my_schools_samples.dart';
import 'my_schools_harness.dart';

void main() {
  setUpAll(loadFonts);

  Widget page() => MySchoolsPage(
    now: () => DateTime.utc(2026, 12, 11, 9),
    onAddress: (_) {},
  );

  for (final MapEntry(key: name, value: size) in kFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient sur $name, texte ×$scale', (tester) async {
        final bench = MySchoolsBench();
        await bench.pump(tester, page(), size: size, scale: scale);
        expect(tester.takeException(), isNull);
        expect(find.text('Bonjour, Junior'), findsOneWidget);
        if (scale == 1) await bench.shoot(tester, 'ecoles-$name');
      });
    }
  }

  testWidgets('une carte dit le rôle, les chiffres et les points', (
    tester,
  ) async {
    final bench = MySchoolsBench();
    await bench.pump(tester, page());
    expect(find.text('Vous : Directeur'), findsOneWidget);
    expect(find.text('Vous : Promoteur'), findsNWidgets(3));
    expect(find.text('Ouverte en dernier'), findsOneWidget);
    expect(find.text('Clôturée hier'), findsNWidgets(3));
    expect(find.text('Du 10/12 ouverte'), findsOneWidget);
    expect(find.text('Paie de novembre non versée'), findsOneWidget);
    expect(find.text('Incident grave signalé le 09/12'), findsOneWidget);
    expect(find.text('et 2 autres'), findsNWidgets(2));
    // Deux monnaies : deux taux, jamais une moyenne.
    expect(find.text('63 % \$'), findsOneWidget);
    expect(find.text('71 % FC'), findsOneWidget);
    expect(find.text('10 points à traiter, dont 3 urgents'), findsOneWidget);
  });

  testWidgets('au téléphone, texte ×1,3, le nom de chaque école est entier', (
    tester,
  ) async {
    final bench = MySchoolsBench();
    await bench.pump(tester, page(), size: const Size(360, 4600), scale: 1.3);
    // Le site finit le nom : c'est lui que la coupe effaçait.
    for (final site in ['Gombe', 'Limete', 'Ngaliema', 'Kintambo']) {
      final name = find.textContaining('· $site');
      expect(name, findsOneWidget);
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: name, matching: find.byType(RichText)),
      );
      expect(text.didExceedMaxLines, isFalse, reason: site);
    }
  });

  test(
    'jusqu à 8 écoles des cartes, à partir de 9 la liste et ses filtres',
    () {
      SchoolsListing of(int count) => SchoolsListing(
        MySchoolsWire.list({
          ...teamSchoolsJson(count: count),
          'audience': 'MEMBER',
        }),
        null,
        const SchoolsListQuery(),
      );
      expect(of(8).schools.schools, hasLength(8));
      expect(of(8).layout, SchoolsLayout.cards);
      expect(of(8).hasFilters, isFalse);
      expect(of(9).layout, SchoolsLayout.list);
      expect(of(9).hasFilters, isTrue);
    },
  );

  testWidgets('Entrer demande cette école, et un refus garde la page', (
    tester,
  ) async {
    final bench = MySchoolsBench()
      ..entry = const Left(SchoolNotOnDeviceFailure());
    await bench.pump(tester, page());
    await tester.tap(find.text('Entrer').at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(bench.entered, ['li']);
    expect(find.textContaining('jamais été ouverte'), findsOneWidget);
    expect(find.text('Bonjour, Junior'), findsOneWidget);
  });

  testWidgets('sans les chiffres, on peut quand même entrer', (tester) async {
    final bench = MySchoolsBench()
      ..repository.figures = const Left(ServerFailure());
    await bench.pump(tester, page());
    expect(find.text('Entrer'), findsNWidgets(4));
    expect(find.text('Recouvré'), findsNothing);
  });

  testWidgets('hors ligne, la date des chiffres se lit', (tester) async {
    final bench = MySchoolsBench();
    bench.repository
      ..list = Right(
        Dated(
          MySchoolsWire.list(mySchoolsJson()),
          savedAt: DateTime(2026, 12, 11),
        ),
      )
      ..figures = Right(
        Dated(
          MySchoolsWire.dashboard(dashboardJson()),
          savedAt: DateTime(2026, 12, 11),
        ),
      );
    await bench.pump(tester, page());
    expect(find.textContaining('Chiffres du 11 décembre 2026'), findsOneWidget);
    await bench.shoot(tester, 'ecoles-hors-ligne');
  });

  testWidgets('aucune école : on explique, on peut sortir', (tester) async {
    final bench = MySchoolsBench()
      ..repository.list = Right(
        Dated(MySchoolsWire.list(mySchoolsJson(count: 0))),
      );
    await bench.pump(tester, page());
    expect(find.text('Aucune école ne vous est rattachée'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });

  testWidgets('un refus ne propose pas de réessayer', (tester) async {
    final bench = MySchoolsBench()
      ..repository.list = const Left(UnauthorizedFailure('403'));
    await bench.pump(tester, page());
    expect(find.text('Accès refusé'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('une panne se réessaie', (tester) async {
    final bench = MySchoolsBench()
      ..repository.list = const Left(ServerFailure());
    await bench.pump(tester, page());
    bench.repository.list = Right(Dated(MySchoolsWire.list(mySchoolsJson())));
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour, Junior'), findsOneWidget);
  });
}
