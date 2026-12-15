import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/controls/filter_list_nav.dart';

/// La colonne « Listes » (Première inscription v2, bloc C).
void main() {
  Widget host({
    required String selected,
    String? sub,
    required ValueChanged<String> onSelected,
    required ValueChanged<String?> onSub,
    int? count = 46,
    bool reduceMotion = true,
    double textScale = 1,
  }) => MediaQuery(
    data: MediaQueryData(
      disableAnimations: reduceMotion,
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 264,
          child: SingleChildScrollView(
            child: FilterListNav<String, String>(
              title: 'Listes',
              selected: selected,
              selectedSub: sub,
              onSelected: onSelected,
              onSubSelected: onSub,
              footer: 'Les dossiers à compléter sont inscrits.',
              items: [
                const FilterListNavItem(
                  value: 'all',
                  icon: Icons.people,
                  tone: Colors.blue,
                  toneSoft: Colors.white,
                  label: 'Tous les élèves',
                  count: 478,
                ),
                FilterListNavItem(
                  value: 'incomplete',
                  icon: Icons.error_outline,
                  tone: Colors.orange,
                  toneSoft: Colors.white,
                  label: 'Dossiers à compléter',
                  count: count,
                  subs: const [
                    FilterListNavSub(
                      value: 'GUARDIAN',
                      label: 'Tuteur',
                      count: 21,
                    ),
                    FilterListNavSub(
                      value: 'ADDRESS',
                      label: 'Adresse',
                      count: 40,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('les motifs ne se déroulent que sous la liste active', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(selected: 'all', onSelected: (_) {}, onSub: (_) {}),
    );
    expect(find.text('Tuteur'), findsNothing);
    expect(find.text('478'), findsOneWidget);

    await tester.pumpWidget(
      host(selected: 'incomplete', onSelected: (_) {}, onSub: (_) {}),
    );
    expect(find.text('Tuteur'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
  });

  testWidgets('choisir une liste, un motif, puis le retirer', (tester) async {
    String? chosen;
    String? sub = 'none';
    await tester.pumpWidget(
      host(
        selected: 'incomplete',
        sub: 'GUARDIAN',
        onSelected: (v) => chosen = v,
        onSub: (v) => sub = v,
      ),
    );

    await tester.tap(find.text('Tous les élèves'));
    expect(chosen, 'all');

    await tester.tap(find.text('Adresse'));
    expect(sub, 'ADDRESS');

    await tester.tap(find.text('Tuteur'));
    expect(sub, isNull);
  });

  testWidgets('un compteur en attente affiche « … »', (tester) async {
    await tester.pumpWidget(
      host(selected: 'all', count: null, onSelected: (_) {}, onSub: (_) {}),
    );
    expect(find.text('…'), findsOneWidget);
  });

  testWidgets('cibles d’au moins 48 dp, rien ne déborde à ×1,3', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        selected: 'incomplete',
        textScale: 1.3,
        onSelected: (_) {},
        onSub: (_) {},
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.text('Tuteur')).height,
      lessThanOrEqualTo(tester.getSize(find.byType(InkWell).at(2)).height),
    );
    for (final ink in tester.widgetList<InkWell>(find.byType(InkWell))) {
      expect(
        tester.getSize(find.byWidget(ink)).height,
        greaterThanOrEqualTo(48),
      );
    }
  });

  testWidgets('les compteurs défilent quand le mouvement est permis', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        selected: 'all',
        reduceMotion: false,
        onSelected: (_) {},
        onSub: (_) {},
      ),
    );
    expect(find.text('478'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('478'), findsOneWidget);
  });
}
