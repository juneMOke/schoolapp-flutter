import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_personnel_file_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';

import '../hr_file_fixture.dart';
import '../hr_personnel_builders.dart';
import 'hr_dashboard_harness.dart';
import 'hr_personnel_harness.dart';

/// Les seuils de la spec (§4.1) : la disposition étroite sous 600 de fenêtre,
/// deux colonnes de panneaux dès 2 × 360 ; et le mouvement (§6.2, M1 et M2).
void main() {
  final rows = [
    for (var i = 0; i < 14; i++)
      serverRow(
        'm$i',
        lastName: 'AGENT ${'$i'.padLeft(2, '0')}',
        dossier: HrDossierCount(provided: i.isEven ? 3 : 2, required: 3),
      ),
  ];

  /// Les cibles du bandeau gardent 48 dp.
  void expectTall(WidgetTester tester, Finder finder) => expect(
    tester
        .getSize(
          find.ancestor(of: finder, matching: find.byType(InkWell)).first,
        )
        .height,
    greaterThanOrEqualTo(AppDimensions.minTouchTarget),
  );

  for (final scale in [1.0, 1.3]) {
    for (final width in [360.0, 599.0, 600.0, 740.0, 800.0]) {
      final narrow = width < 600;
      final rail = width >= 760;

      testWidgets('tableau de bord, fenêtre $width, texte ×$scale', (
        tester,
      ) async {
        scaleText(tester, scale);
        await pumpHrDashboard(
          tester,
          server: FakeHrStaffDashboard(rows),
          local: snapshotOf([agent('m0', syncState: RecordSyncState.pending)]),
          size: Size(width, 2600),
          rail: rail,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final labels = tester
            .widgetList<BannerTile>(find.byType(BannerTile))
            .map((tile) => tile.label);
        expect(labels, contains(narrow ? 'Dossiers' : 'Dossiers à compléter'));
        expect(labels, contains(narrow ? 'Ancienneté' : 'Ancienneté moyenne'));
        expect(find.text(narrow ? 'Vue' : "Vue d'ensemble"), findsOneWidget);

        final title = tester.getRect(find.text("Qui travaille à l'école ?"));
        final open = tester.getRect(find.text('Ouvrir le fichier'));
        // À côté du titre, ou dessous.
        expect(open.left > title.left + 100, !narrow);
        expectTall(tester, find.text('Ouvrir le fichier'));

        final list = find.text(narrow ? 'Liste' : 'Qui sont-ils');
        expectTall(tester, list);
        await tester.tap(list);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectTall(tester, find.text('Plus anciens'));
      });

      testWidgets('fichier, fenêtre $width, texte ×$scale', (tester) async {
        scaleText(tester, scale);
        await pumpHrScreen(
          tester,
          snapshot: mockupFile(),
          screen: Padding(
            padding: EdgeInsets.only(left: rail ? 84 : 0),
            child: const HrPersonnelFileScreen(),
          ),
          size: Size(width, 2600),
          network: networkAt(SyncStatus.offline),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final labels = tester
            .widgetList<BannerTile>(find.byType(BannerTile))
            .map((tile) => tile.label);
        expect(labels, contains(narrow ? 'Dossiers' : 'Dossiers à compléter'));
        expect(labels.contains("Personnel d'appui"), !narrow);
        // La catégorie est un mot, ou son icône.
        expect(find.text('Administratif').evaluate().isNotEmpty, !narrow);
        expectTall(tester, find.text('Nouvel agent'));
      });
    }
  }

  testWidgets('960 × 600 : panneaux et tuiles vont deux par deux', (
    tester,
  ) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(rows),
      size: const Size(960, 600),
      rail: true,
    );
    await tester.pumpAndSettle();
    Offset at(String text) => tester.getTopLeft(find.text(text).first);

    expect(at('Par catégorie').dy, at('Parité').dy);
    expect(at('Par catégorie').dx, lessThan(at('Parité').dx));
    expect(at('Effectif').dy, at('Enseignants').dy);
    expect(at('Dossiers à compléter').dy, greaterThan(at('Effectif').dy));
    expect(at('Dossiers à compléter').dy, at('Ancienneté moyenne').dy);
  });

  testWidgets('800 en portrait : une seule colonne de panneaux', (
    tester,
  ) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(rows),
      size: const Size(800, 2600),
      rail: true,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Parité')).dy,
      greaterThan(tester.getTopLeft(find.text('Par catégorie')).dy),
    );
  });

  for (final width in [1100.0, 1160.0, 1280.0]) {
    testWidgets('la recherche garde 240 dp, fenêtre $width, texte ×1,3', (
      tester,
    ) async {
      scaleText(tester, 1.3);
      await pumpHrDashboard(
        tester,
        server: FakeHrStaffDashboard([
          ...rows,
          serverRow('x', category: HrCategoryKey.administrative),
          serverRow('y', category: HrCategoryKey.support),
        ]),
        size: Size(width, 1400),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Qui sont-ils'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(DebouncedSearchField)).width,
        greaterThanOrEqualTo(240),
      );
      expect(tester.takeException(), isNull);
    });
  }

  group('le mouvement', () {
    double row(WidgetTester tester, int i) => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find
                    .descendant(
                      of: find.byType(HrRosterTable),
                      matching: find.byType(ResultsCascade),
                    )
                    .at(i),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

    testWidgets('les lignes arrivent l\'une après l\'autre', (tester) async {
      await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Qui sont-ils'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(row(tester, 0), greaterThan(0));
      expect(row(tester, 11), 0);
      await tester.pumpAndSettle();
      expect(row(tester, 11), 1);
    });

    testWidgets('les panneaux montent l\'un après l\'autre', (tester) async {
      await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      var apart = false;
      for (var i = 0; i < 40 && !apart; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        apart = (top('Par catégorie') - top('Parité')).abs() > 0.5;
      }
      expect(apart, isTrue);
      await tester.pumpAndSettle();
      expect(top('Par catégorie'), top('Parité'));
    });

    testWidgets('réduit : tout est en place d\'emblée', (tester) async {
      reduceMotion(tester);
      await pumpHrDashboard(tester, server: FakeHrStaffDashboard(rows));
      await tester.tap(find.text('Qui sont-ils'));
      await tester.pump();
      expect(row(tester, 0), 1);
      expect(row(tester, 11), 1);
    });
  });
}
