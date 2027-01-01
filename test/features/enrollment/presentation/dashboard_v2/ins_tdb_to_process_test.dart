import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_point_card.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_to_process_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../dashboard_v2/enrollment_dashboard_v2_fixtures.dart';

ToProcess _toProcess() =>
    EnrollmentOverviewWire.fromJson(overviewJson()).toProcess;

const _empty = ToProcess(
  withoutGuardian: 0,
  incompleteDossiers: 0,
  missing: [],
  deactivated: 0,
);

Future<List<InsTdbTarget>> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  ToProcess? toProcess,
  int drafts = 2,
}) async {
  final opened = <InsTdbTarget>[];
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, c) => InsTdbToProcessPanel(
                toProcess: toProcess ?? _toProcess(),
                drafts: drafts,
                compact: c.maxWidth < 760,
                onOpen: opened.add,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  const formats = [
    Size(360, 740),
    Size(740, 360),
    Size(600, 960),
    Size(800, 1280),
    Size(960, 600),
    Size(1280, 800),
    Size(1440, 900),
    Size(1920, 1080),
  ];

  for (final size in formats) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient à ${size.width.toInt()}×${size.height.toInt()}, '
          'texte ×$scale, pli ouvert', (tester) async {
        await _pump(tester, size: size, textScale: scale);
        final fold = find.text('Ce qui manque, en détail');
        await tester.ensureVisible(fold);
        await tester.tap(fold);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Masquer le détail'), findsOneWidget);
      });
    }
  }

  testWidgets('le survol couvre toute la carte, plus haute que son texte', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));
    final card = find.byWidgetPredicate(
      (w) => w is InsTdbPointCard && w.title == '15 élèves sans tuteur',
    );
    final ink = find.descendant(of: card, matching: find.byType(InkWell));
    expect(tester.getSize(ink).height, tester.getSize(card).height);
  });

  testWidgets('six points, dans l’ordre, avec les textes de la spec', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.textContaining('6 points, du plus urgent'), findsOneWidget);
    expect(find.text('15 élèves sans tuteur'), findsOneWidget);
    expect(
      find.text('30 élèves de 2025-2026 pas encore réinscrits'),
      findsOneWidget,
    );
    expect(find.text('25 dossiers à compléter'), findsOneWidget);
    expect(
      find.textContaining('Il manque : tuteur (15), adresse (12)'),
      findsOneWidget,
    );
    expect(find.textContaining('dans 10 jours'), findsOneWidget);
    expect(find.textContaining('2 inscriptions commencées'), findsOneWidget);
    expect(
      find.text('7 élèves avec des arriérés de 2025-2026'),
      findsOneWidget,
    );
    expect(find.text('3 élèves désactivés'), findsOneWidget);
    // Dès 760, le libellé de l'action est écrit.
    expect(find.text('Voir la réinscription'), findsOneWidget);
  });

  testWidgets('sous 760 : la flèche seule', (tester) async {
    await _pump(tester, size: const Size(360, 740));
    expect(find.text('Voir les élèves'), findsNothing);
    expect(find.byIcon(Icons.arrow_forward), findsNWidgets(6));
  });

  testWidgets('toucher un point ouvre sa cible (I2)', (tester) async {
    final opened = await _pump(tester, size: const Size(1440, 900));
    await tester.tap(find.text('15 élèves sans tuteur'));
    await tester.tap(find.text('Voir la réinscription'));
    await tester.tap(find.text('Voir les brouillons'));
    expect(opened, hasLength(3));
    expect(
      opened[0],
      const InsTdbListTarget(FirstEnrollmentList.withoutGuardian),
    );
    expect(opened[1], isA<InsTdbReenrollmentTarget>());
    expect(opened[2], const InsTdbListTarget(FirstEnrollmentList.drafts));
  });

  testWidgets('un motif ouvre la liste filtrée sur lui (I3)', (tester) async {
    final opened = await _pump(tester, size: const Size(1440, 900));
    final fold = find.text('Ce qui manque, en détail');
    await tester.ensureVisible(fold);
    await tester.tap(fold);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('les nombres ne s’additionnent pas'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Adresse'));
    await tester.tap(find.text('Adresse'));
    expect(
      opened.single,
      const InsTdbListTarget(
        FirstEnrollmentList.incomplete,
        missing: DossierGap.address,
      ),
    );
  });

  testWidgets('rien à traiter : le panneau vert', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      toProcess: _empty,
      drafts: 0,
    );
    expect(
      find.text('Rien à traiter : tous les dossiers sont complets.'),
      findsOneWidget,
    );
  });
}
