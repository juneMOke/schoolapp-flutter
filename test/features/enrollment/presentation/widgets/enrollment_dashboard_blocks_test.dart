import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_bar_rows.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_dashboard_kpi_band.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_headcount_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_insights_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_pace_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_where_sections.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/enrollment_who_sections.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

Widget _host(Widget child, {double width = 1000}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('fr'),
  builder: (context, w) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: w!,
  ),
  home: Scaffold(
    body: SingleChildScrollView(
      child: SizedBox(width: width, child: child),
    ),
  ),
);

GenderDistribution _gender({required int female, required int male}) =>
    GenderDistribution(
      total: female + male,
      segments: [
        GenderSegment(
          code: GenderSegmentCode.female,
          value: female,
          percent: female + male == 0 ? 0 : (female * 100) ~/ (female + male),
        ),
        GenderSegment(
          code: GenderSegmentCode.male,
          value: male,
          percent: female + male == 0 ? 0 : (male * 100) ~/ (female + male),
        ),
      ],
    );

EnrollmentKpis _kpis({
  int total = 10,
  int first = 6,
  int re = 4,
  int pre = 0,
}) => EnrollmentKpis(
  totalEnrollments: KpiValue(value: total),
  firstEnrollments: KpiValue(
    value: first,
    percentOfTotal: total == 0 ? 0 : (first * 100) ~/ total,
  ),
  reEnrollments: KpiValue(
    value: re,
    percentOfTotal: total == 0 ? 0 : (re * 100) ~/ total,
  ),
  preEnrollments: KpiValue(value: pre),
  inProgress: const KpiValue(value: 0),
);

void main() {
  group('bandeau d\'effectif', () {
    testWidgets('affiche le total et dit ce qu\'il ne compte PAS', (
      tester,
    ) async {
      // Un effectif est le chiffre qu'une école cite à l'extérieur : s'il ne
      // dit pas ce qu'il exclut, il sera comparé à un registre qui compte
      // autre chose.
      await tester.pumpWidget(
        _host(
          EnrollmentHeadcountBanner(
            headcount: _gender(female: 182, male: 181),
            schoolYear: '2026-2027',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('363'), findsOneWidget);
      expect(
        find.textContaining('hors demandes en ligne non validées'),
        findsOneWidget,
      );
    });

    testWidgets('reste à zéro plutôt que de disparaître', (tester) async {
      // C'est le repère de lecture de l'écran : le retirer au moment où il n'y
      // a rien laisserait l'utilisateur sans point d'ancrage.
      await tester.pumpWidget(
        _host(
          EnrollmentHeadcountBanner(
            headcount: _gender(female: 0, male: 0),
            schoolYear: '2026-2027',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('groupe les milliers', (tester) async {
      await tester.pumpWidget(
        _host(
          EnrollmentHeadcountBanner(
            headcount: _gender(female: 700, male: 550),
            schoolYear: '2026-2027',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 250'), findsOneWidget);
    });
  });

  group('chiffres clés', () {
    testWidgets('quatre cartes, et PLUS de « Dossiers en cours »', (
      tester,
    ) async {
      // La carte a été retirée : depuis que l'effectif ne compte que les
      // dossiers terminés, sa prémisse est fausse.
      await tester.pumpWidget(
        _host(EnrollmentDashboardKpiBand(kpis: _kpis(), windowLabel: 'Année')),
      );
      await tester.pumpAndSettle();

      // Les libellés sont RENDUS en capitales depuis que la bande est en
      // pavés pleins (spec couleurs §03). La chaîne annoncée aux lecteurs
      // d'écran, elle, garde sa casse — c'est le test suivant qui le vérifie.
      expect(find.text('INSCRIPTIONS · ANNÉE'), findsOneWidget);
      expect(find.text('PREMIÈRES INSCRIPTIONS'), findsOneWidget);
      expect(find.text('RÉINSCRIPTIONS'), findsOneWidget);
      expect(find.text('PRÉ-INSCRIPTIONS EN ATTENTE'), findsOneWidget);
      expect(find.textContaining('En cours'), findsNothing);
    });

    testWidgets('les capitales sont un rendu, pas le libellé annoncé', (
      tester,
    ) async {
      // Flutter n'a pas de `text-transform` : afficher des capitales oblige à
      // majusculer la chaîne. Laissée telle quelle dans l'arbre sémantique,
      // elle se fait épeler lettre par lettre par certains lecteurs d'écran —
      // et sur un pavé de chiffre clé, le libellé EST l'information.
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(EnrollmentDashboardKpiBand(kpis: _kpis(), windowLabel: 'Année')),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Inscriptions · année'), findsOneWidget);
      expect(find.bySemanticsLabel('Premières inscriptions'), findsOneWidget);

      semantics.dispose();
    });

    testWidgets('un compteur à zéro le dit en toutes lettres', (tester) async {
      // « 0 % des inscriptions de la période » se lirait comme un résultat.
      await tester.pumpWidget(
        _host(
          EnrollmentDashboardKpiBand(
            kpis: _kpis(total: 5, first: 5, re: 0),
            windowLabel: 'Année',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aucune sur la période'), findsOneWidget);
      expect(find.text('Aucune demande en ligne à traiter'), findsOneWidget);
    });

    testWidgets('la note explique ce qu\'aucune carte ne dit seule', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(EnrollmentDashboardKpiBand(kpis: _kpis(), windowLabel: 'Année')),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('devient une première inscription'),
        findsOneWidget,
      );
    });
  });

  group('rythme', () {
    testWidgets('peint le libellé du SERVEUR, jamais la clé', (tester) async {
      // LE test de la régression : `out-of-axis-before` n'est pas une date, et
      // l'ancien code en dérivait un libellé d'axe (« fore »).
      await tester.pumpWidget(
        _host(
          const EnrollmentPaceSection(
            evolution: EnrollmentEvolution(
              granularity: EvolutionGranularity.month,
              currentBucketIndex: 1,
              buckets: [
                EvolutionBucket(
                  key: 'out-of-axis-before',
                  shortLabel: 'avant',
                  longLabel: 'Avant l\'axe',
                  value: 2,
                  isCurrent: false,
                ),
                EvolutionBucket(
                  key: '2026-09',
                  shortLabel: 'sept.',
                  longLabel: 'septembre 2026',
                  value: 14,
                  isCurrent: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('avant'), findsOneWidget);
      expect(find.text('sept.'), findsOneWidget);
      expect(find.textContaining('fore'), findsNothing);
      expect(find.textContaining('out-of-axis'), findsNothing);
    });

    // ─── Écart assumé à la spec (l.383) : le porteur produit ne veut plus
    // voir les jours sans données. Deux garde-fous encadrent le filtre.
    group('les buckets à zéro quittent l\'axe', () {
      EvolutionBucket bucket(String label, int value, {bool current = false}) =>
          EvolutionBucket(
            key: label,
            shortLabel: label,
            longLabel: label,
            value: value,
            isCurrent: current,
          );

      Widget paceOf(List<EvolutionBucket> buckets) => _host(
        EnrollmentPaceSection(
          evolution: EnrollmentEvolution(
            granularity: EvolutionGranularity.day,
            currentBucketIndex: 0,
            buckets: buckets,
          ),
        ),
      );

      testWidgets('un jour creux disparaît quand il reste de quoi lire', (
        tester,
      ) async {
        await tester.pumpWidget(
          paceOf([
            bucket('lun', 4),
            bucket('mar', 0),
            bucket('mer', 7),
            bucket('jeu', 0),
            bucket('ven', 3),
          ]),
        );
        await tester.pumpAndSettle();

        expect(find.text('lun'), findsOneWidget);
        expect(find.text('mer'), findsOneWidget);
        expect(find.text('ven'), findsOneWidget);
        expect(find.text('mar'), findsNothing);
        expect(find.text('jeu'), findsNothing);
      });

      testWidgets('le bucket EN COURS reste, même à zéro', (tester) async {
        // Sinon la fenêtre « Aujourd'hui » peut ne plus contenir aujourd'hui,
        // et le relief n'a plus de support.
        await tester.pumpWidget(
          paceOf([
            bucket('lun', 4),
            bucket('mar', 6),
            bucket('mer', 3),
            bucket('jeu', 0, current: true),
          ]),
        );
        await tester.pumpAndSettle();

        expect(find.text('jeu'), findsOneWidget);
      });

      testWidgets('sous trois barres, la fenêtre dense est rendue entière', (
        tester,
      ) async {
        // Spec l.350 : « jamais moins de trois barres ». Une barre seule ne se
        // lit pas comme un rythme.
        await tester.pumpWidget(
          paceOf([
            bucket('lun', 0),
            bucket('mar', 0),
            bucket('mer', 0),
            bucket('jeu', 0),
            bucket('ven', 9, current: true),
          ]),
        );
        await tester.pumpAndSettle();

        for (final label in ['lun', 'mar', 'mer', 'jeu', 'ven']) {
          expect(find.text(label), findsOneWidget);
        }
      });

      testWidgets('tout à zéro : une phrase, pas un axe vide', (tester) async {
        await tester.pumpWidget(
          paceOf([
            bucket('lun', 0),
            bucket('mar', 0, current: true),
            bucket('mer', 0),
          ]),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(CycleBarChart), findsNothing);
        expect(find.text('lun'), findsNothing);
      });
    });
  });

  group('qui', () {
    testWidgets('la note porte DEUX chiffres de parité', (tester) async {
      // La parité de la fenêtre seule se surinterprète : sur quatre
      // inscriptions, « 75 % de filles » ne dit rien de l'école.
      await tester.pumpWidget(
        _host(
          EnrollmentGenderSection(
            windowDistribution: _gender(female: 3, male: 1),
            headcount: _gender(female: 182, male: 181),
            isSingleDay: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('75 % de filles sur la fenêtre'),
        findsOneWidget,
      );
      expect(
        find.textContaining('50 % sur l\'effectif complet'),
        findsOneWidget,
      );
      // La fenêtre n'est écrite QU'UNE fois, dans l'indice — plus de
      // sous-titre « du jour » qui la répéterait juste en dessous.
      expect(find.text('du jour'), findsNothing);
      expect(find.text('Sur les 4 inscrits du jour'), findsOneWidget);
    });

    testWidgets('les pré-inscriptions sont exclues du bloc « par type »', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          EnrollmentTypeSection(
            kpis: _kpis(total: 10, first: 6, re: 4, pre: 7),
            isSingleDay: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Première inscription'), findsOneWidget);
      expect(find.text('Réinscription'), findsOneWidget);
      expect(find.textContaining('Pré-inscription'), findsNothing);
    });

    testWidgets('l\'indice dit sur COMBIEN d\'inscrits la barre répartit', (
      tester,
    ) async {
      // « 50 % de filles » sur quatre inscriptions ne se lit pas comme sur
      // quatre cents : l'indice donne le dénominateur.
      await tester.pumpWidget(
        _host(
          EnrollmentGenderSection(
            windowDistribution: _gender(female: 7, male: 7),
            headcount: _gender(female: 182, male: 181),
            isSingleDay: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sur les 14 inscrits du jour'), findsOneWidget);
    });

    testWidgets('l\'indice suit la fenêtre, jour ou période', (tester) async {
      await tester.pumpWidget(
        _host(
          EnrollmentGenderSection(
            windowDistribution: _gender(female: 3, male: 1),
            headcount: _gender(female: 182, male: 181),
            isSingleDay: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sur les 4 inscrits de la période'), findsOneWidget);
    });

    testWidgets('« par type » dit ce que la barre oppose', (tester) async {
      await tester.pumpWidget(
        _host(
          EnrollmentTypeSection(
            kpis: _kpis(total: 10, first: 6, re: 4, pre: 7),
            isSingleDay: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Extérieur contre cohorte déjà scolarisée'),
        findsOneWidget,
      );
      // La note de la spec, mot pour mot.
      expect(
        find.textContaining('Seules les premières inscriptions font croître'),
        findsOneWidget,
      );
    });
  });

  group('où — répartition par cycle et niveau', () {
    LevelStat level(String id, String label, String cycle, int value) =>
        LevelStat(id: id, code: id, label: label, cycle: cycle, value: value);

    CycleDistribution distribution({
      List<int> primary = const [3, 0, 1],
      List<int> secondary = const [1, 6],
    }) => CycleDistribution(
      cycles: [
        CycleStat(
          code: 'MAT',
          label: 'Maternelle',
          total: 0,
          levels: [level('m1', '1ère maternelle', 'Maternelle', 0)],
        ),
        CycleStat(
          code: 'PRIM',
          label: 'Primaire',
          total: primary.fold(0, (a, b) => a + b),
          levels: [
            for (var i = 0; i < primary.length; i++)
              level('p$i', '${i + 1}ème primaire', 'Primaire', primary[i]),
          ],
        ),
        CycleStat(
          code: 'SEC',
          label: 'Secondaire',
          total: secondary.fold(0, (a, b) => a + b),
          levels: [
            for (var i = 0; i < secondary.length; i++)
              level(
                's$i',
                '${i + 1}ère secondaire',
                'Secondaire',
                secondary[i],
              ),
          ],
        ),
      ],
    );

    Future<void> pump(
      WidgetTester tester,
      CycleDistribution d, {
      bool singleDay = false,
      void Function(LevelStat)? onLevelTap,
      List<Widget> exportActions = const [],
      bool expandAll = true,
    }) async {
      await tester.pumpWidget(
        _host(
          EnrollmentDistributionSection(
            distribution: d,
            isSingleDay: singleDay,
            onLevelTap: onLevelTap,
            exportActions: exportActions,
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (!expandAll) return;
      // Les cycles arrivent pliés : on déplie ceux qui ont des niveaux.
      for (final cycle in ['Primaire', 'Secondaire']) {
        final header = find.textContaining(cycle);
        if (header.evaluate().isEmpty) continue;
        await tester.tap(header.first);
        await tester.pumpAndSettle();
      }
    }

    testWidgets('un seul bloc : cycles et niveaux à zéro masqués, compte '
        'annoncé', (tester) async {
      await pump(tester, distribution());

      expect(find.text('Répartition par cycle et niveau'), findsOneWidget);
      expect(
        find.text('Inscrits sur la période · 2 cycles, 4 niveaux'),
        findsOneWidget,
      );
      expect(find.textContaining('Maternelle'), findsNothing);
      expect(find.text('2ème primaire'), findsNothing);
      expect(find.text('1ème primaire'), findsOneWidget);
    });

    testWidgets('le sous-titre suit la fenêtre du jour', (tester) async {
      await pump(tester, distribution(), singleDay: true);
      expect(
        find.text('Inscrits du jour · 2 cycles, 4 niveaux'),
        findsOneWidget,
      );
    });

    testWidgets('niveaux dans l\'ordre scolaire, pas par effectif', (
      tester,
    ) async {
      await pump(tester, distribution());
      final top = tester.getTopLeft(find.text('1ère secondaire')).dy;
      // 2ème secondaire (6 élèves) reste APRÈS 1ère secondaire (1 élève).
      expect(
        tester.getTopLeft(find.text('2ère secondaire')).dy,
        greaterThan(top),
      );
    });

    testWidgets('chaque cycle dit son effectif et sa part du total ; chaque '
        'niveau sa part du cycle', (tester) async {
      await pump(tester, distribution());
      // 4 + 7 = 11 inscrits : Primaire 36 %, Secondaire 64 %.
      expect(find.textContaining('4 élèves · 36 % du total'), findsOneWidget);
      expect(find.textContaining('7 élèves · 64 % du total'), findsOneWidget);
      expect(find.text('75 % du cycle'), findsOneWidget); // 3 sur 4
      expect(find.text('86 % du cycle'), findsOneWidget); // 6 sur 7
    });

    testWidgets('les cycles arrivent pliés ; un appui déplie, un second '
        'replie', (tester) async {
      await pump(tester, distribution(), expandAll: false);
      expect(find.textContaining('Primaire'), findsOneWidget);
      expect(find.text('1ème primaire'), findsNothing);
      expect(find.text('1ère secondaire'), findsNothing);

      await tester.tap(find.textContaining('Primaire'));
      await tester.pumpAndSettle();
      expect(find.text('1ème primaire'), findsOneWidget);
      expect(find.text('1ère secondaire'), findsNothing);

      await tester.tap(find.textContaining('Primaire'));
      await tester.pumpAndSettle();
      expect(find.text('1ème primaire'), findsNothing);
    });

    testWidgets('un cycle garde sa teinte sur ses niveaux, distincte des '
        'autres cycles', (tester) async {
      await pump(tester, distribution());
      final rows = [
        for (final bars in tester.widgetList<EteeloBarRows>(
          find.byType(EteeloBarRows),
        ))
          ...bars.rows,
      ];
      final byLabel = {for (final r in rows) r.label: r.color};
      expect(byLabel['1ème primaire'], byLabel['3ème primaire']);
      expect(byLabel['1ème primaire'], isNot(byLabel['1ère secondaire']));
    });

    testWidgets('un clic sur un niveau remonte le niveau', (tester) async {
      LevelStat? tapped;
      await pump(tester, distribution(), onLevelTap: (l) => tapped = l);
      await tester.tap(find.text('3ème primaire'));
      expect(tapped?.id, 'p2');
    });

    testWidgets('aucune inscription : une note, et AUCUN bouton d\'export', (
      tester,
    ) async {
      await pump(
        tester,
        distribution(primary: const [0], secondary: const [0]),
        exportActions: const [Text('PDF')],
      );
      expect(find.text('PDF'), findsNothing);
      expect(
        find.textContaining('Aucun niveau n\'a reçu d\'inscription'),
        findsOneWidget,
      );
    });

    test('l\'export PDF reçoit les niveaux de l\'écran, dans son ordre', () {
      expect(
        [
          for (final l in EnrollmentDistributionSection.levelsOf(
            distribution(),
          ))
            l.id,
        ],
        ['p0', 'p2', 's0', 's1'],
      );
    });
  });

  group('lectures & alertes', () {
    EnrollmentStats stats({
      required List<EvolutionBucket> buckets,
      int pre = 0,
      GenderDistribution? headcount,
    }) => EnrollmentStats(
      context: StatsContext(
        schoolYear: '2026-2027',
        period: 'year',
        periodStart: DateTime(2026, 9),
        periodEnd: DateTime(2026, 9, 6),
        generatedAt: DateTime(2026, 9, 6),
      ),
      headcount: headcount ?? _gender(female: 182, male: 181),
      kpis: _kpis(pre: pre),
      evolution: EnrollmentEvolution(
        granularity: EvolutionGranularity.month,
        currentBucketIndex: 0,
        buckets: buckets,
      ),
      distributionByCycle: const CycleDistribution(cycles: []),
      distributionByGender: _gender(female: 5, male: 5),
    );

    testWidgets('aucune carte n\'est rendue pour remplir la ligne', (
      tester,
    ) async {
      // Série vide et aucune demande : seule la parité subsiste.
      await tester.pumpWidget(
        _host(EnrollmentInsightsSection(stats: stats(buckets: const []))),
      );
      await tester.pumpAndSettle();

      expect(find.text('Parité'), findsOneWidget);
      expect(find.textContaining('le plus fort'), findsNothing);
      expect(find.text('Demandes en ligne à traiter'), findsNothing);
    });

    testWidgets('les élèves désactivés : une carte seulement s\'il y en a', (
      tester,
    ) async {
      var opened = false;
      await tester.pumpWidget(
        _host(
          EnrollmentInsightsSection(
            stats: stats(buckets: const []),
            suspendedCount: 2,
            onOpenSuspended: () => opened = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Élèves désactivés'), findsOneWidget);
      expect(
        find.textContaining('2 élèves sont temporairement'),
        findsOneWidget,
      );
      await tester.tap(find.text('Gérer les élèves désactivés'));
      expect(opened, isTrue);

      await tester.pumpWidget(
        _host(EnrollmentInsightsSection(stats: stats(buckets: const []))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Élèves désactivés'), findsNothing);
    });

    testWidgets('le pic n\'apparaît que s\'il compte quelque chose', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          EnrollmentInsightsSection(
            stats: stats(
              buckets: const [
                EvolutionBucket(
                  key: '2026-09',
                  shortLabel: 'sept.',
                  longLabel: 'septembre 2026',
                  value: 0,
                  isCurrent: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('le plus fort'), findsNothing);
    });

    testWidgets('le titre du pic suit le grain de la série', (tester) async {
      await tester.pumpWidget(
        _host(
          EnrollmentInsightsSection(
            stats: stats(
              buckets: const [
                EvolutionBucket(
                  key: '2026-09',
                  shortLabel: 'sept.',
                  longLabel: 'septembre 2026',
                  value: 14,
                  isCurrent: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mois le plus fort'), findsOneWidget);
      expect(find.textContaining('septembre 2026'), findsOneWidget);
      expect(find.textContaining('14 élèves'), findsOneWidget);
    });

    testWidgets('les demandes en ligne n\'apparaissent que s\'il y en a', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          EnrollmentInsightsSection(
            stats: stats(buckets: const [], pre: 3),
            onOpenPreRegistrations: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Demandes en ligne à traiter'), findsOneWidget);
      expect(find.text('Ouvrir les pré-inscriptions'), findsOneWidget);
    });

    testWidgets('la parité commente sans juger, des deux côtés du seuil', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          EnrollmentInsightsSection(
            stats: stats(
              buckets: const [],
              headcount: _gender(female: 90, male: 10),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('penche d\'un côté'), findsOneWidget);
    });
  });
}
