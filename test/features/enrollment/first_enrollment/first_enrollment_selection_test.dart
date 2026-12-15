import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/selection/first_enrollment_selection_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'first_enrollment_fixtures.dart';
import 'first_enrollment_harness.dart';

Widget _app(Widget child, {double width = 1280}) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('fr'),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(width: width, child: child),
    ),
  ),
);

const _newest = FirstEnrollmentQuery(sort: FirstEnrollmentSort.newest);

/// R10, A7 : la sélection et sa barre.
void main() {
  group('barre', () {
    testWidgets('« Désactiver (n) » ne compte pas les déjà désactivés', (
      tester,
    ) async {
      var cancelled = false;
      await tester.pumpWidget(
        _app(
          FirstEnrollmentSelectionBar(
            count: 3,
            deactivatable: 2,
            print: FeSelectionGesture(() {}),
            excel: FeSelectionGesture(() {}),
            deactivate: FeSelectionGesture(() {}),
            onCancel: () => cancelled = true,
          ),
        ),
      );
      expect(find.text('3 élèves sélectionnés'), findsOneWidget);
      expect(find.text('Désactiver (2)'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      expect(cancelled, isTrue);
    });

    testWidgets('un geste grisé dit pourquoi ; sans droit, il disparaît', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FirstEnrollmentSelectionBar(
            count: 120,
            deactivatable: 0,
            print: FeSelectionGesture(
              () {},
              enabled: false,
              reason: '100 fiches au plus par impression',
            ),
            excel: FeSelectionGesture(() {}),
            deactivate: null,
            onCancel: () {},
          ),
        ),
      );
      final print = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text('Imprimer les fiches'),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(print.onPressed, isNull);
      expect(
        find.byTooltip('100 fiches au plus par impression'),
        findsOneWidget,
      );
      expect(find.textContaining('Désactiver'), findsNothing);
    });

    testWidgets('au téléphone, sur deux lignes, sans débordement', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FirstEnrollmentSelectionBar(
            count: 3,
            deactivatable: 3,
            print: FeSelectionGesture(() {}),
            excel: FeSelectionGesture(() {}),
            deactivate: FeSelectionGesture(() {}),
            onCancel: () {},
          ),
          width: 328,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('cases du tableau', () {
    late FirstEnrollmentHarness h;
    setUp(() => h = FirstEnrollmentHarness());
    tearDown(() => h.dispose());

    testWidgets(
      'cocher une ligne la sélectionne ; un brouillon n’a pas de case',
      (tester) async {
        // Les plus récents : un brouillon tombe en page 1.
        await h.pump(tester, window: const Size(1280, 3000), query: _newest);
        // 15 lignes dont un brouillon : 14 cases, plus « tout sélectionner ».
        expect(find.byType(Checkbox), findsNWidgets(15));
        await tester.tap(find.byType(Checkbox).at(1));
        await tester.pump();
        expect(h.selection.state, hasLength(1));
      },
    );

    testWidgets('« Tout sélectionner » porte sur la page seulement (A7)', (
      tester,
    ) async {
      await h.pump(tester, window: const Size(1280, 3000), query: _newest);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      expect(h.selection.state, hasLength(14));
      expect(demoRows().length, greaterThan(14));
    });
  });
}
