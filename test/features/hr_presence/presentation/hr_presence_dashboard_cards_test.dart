import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';

import '../hr_presence_builders.dart';
import 'hr_presence_dashboard_harness.dart';

/// Les cartes de la vue d'ensemble : ce matin, à traiter, paie, tendance,
/// catégories, calendrier.
void main() {
  setUpAll(() {
    registerFallbackValue(
      const SubMenuItemSelected(menuId: '', subMenuId: '', title: ''),
    );
  });

  HrAttendanceAgentCount count(String id, int count) =>
      HrAttendanceAgentCount(staffMemberId: id, count: count);

  Future<HrPresenceDashboardHarness> pump(
    WidgetTester tester, {
    HrAttendanceOverview? overview,
    HrAttendanceCalendar? calendar,
    Size size = const Size(1280, 3000),
    String? location,
    List<String> waiting = const [],
    bool allMarked = false,
    DateTime? now,
  }) async {
    final h = await pumpHrPresenceDashboard(
      tester,
      size: size,
      location: location,
      now: now,
      register: waiting.isNotEmpty
          ? registerOf(
              members: [for (final n in waiting) agentOf(n, n, 'Jean')],
            )
          : allMarked
          ? registerOf(
              marks: {
                'a-1': markOf('a-1', PresenceStatus.late, at: '07:52'),
                'a-2': markOf('a-2', PresenceStatus.present, at: '07:20'),
                'a-3': markOf('a-3', PresenceStatus.absent),
              },
            )
          : null,
      server: FakeHrAttendanceStats(
        dashboardOf(calendar: calendar),
        overview: overview,
      ),
    );
    await tester.pumpAndSettle();
    return h;
  }

  group('Ce matin', () {
    testWidgets('quatre noms, puis « et n autres »', (tester) async {
      await pump(tester, waiting: ['A', 'B', 'C', 'D', 'E', 'F']);

      expect(find.text('A Mutombo Jean'), findsNothing);
      expect(find.text('D Jean'), findsOneWidget);
      expect(find.text('E Jean'), findsNothing);
      expect(find.text('et 2 autres dans le registre'), findsOneWidget);
      // Une tablette n'appelle pas.
      expect(find.byIcon(Icons.phone_outlined), findsNothing);
    });

    testWidgets('appeler et écrire, sur un téléphone', (tester) async {
      await pump(tester, size: const Size(360, 4000));
      expect(find.byIcon(Icons.phone_outlined), findsNWidgets(3));
    });

    testWidgets('tout le monde pointé : la phrase, et les retardataires', (
      tester,
    ) async {
      await pump(tester, allMarked: true);

      expect(find.text('Tout le monde est pointé ce matin.'), findsOneWidget);
      expect(find.text('MWAMBA Clarisse · 07:52'), findsOneWidget);
      expect(find.text('dont 1 en retard'), findsOneWidget);
      expect(find.text('Rien en attente'), findsOneWidget);
      expect(find.text('Les présences sont à jour.'), findsOneWidget);
    });

    testWidgets('un samedi : personne n\'est attendu', (tester) async {
      await pump(tester, now: DateTime.utc(2026, 10, 24, 9));
      expect(
        find.text('Pas de classe aujourd’hui : personne n’est attendu.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('À traiter : chaque ligne va au bon endroit', (tester) async {
    final h = await pump(
      tester,
      location: '/rh-presences/tableau',
      overview: overviewOf(
        todo: HrAttendanceTodo(
          unjustifiedAbsences: [count('a-1', 3), count('a-2', 1)],
          frequentLate: [count('a-3', 4)],
          unscoredBefore: 7,
          firstUnscoredDate: '2026-10-02',
        ),
      ),
    );

    expect(find.text('5'), findsWidgets);
    await tester.tap(find.text('4 absences non justifiées ce mois'));
    await tester.pumpAndSettle();
    expect(h.opened.last.order, ['a-1', 'a-2']);
    await tester.tap(find.text('1 agent avec 3 retards ou plus'));
    await tester.pumpAndSettle();
    expect(h.opened.last.staffMemberId, 'a-3');
    await tester.tap(find.text('MWAMBA Clarisse · absences répétées'));
    await tester.pumpAndSettle();
    expect(h.opened.last.order, ['a-1']);

    await tester.tap(find.text('Premier trou : vendredi 2 octobre 2026'));
    await tester.pumpAndSettle();
    expect(h.address, endsWith('?jour=2026-10-02'));
  });

  group('Effet sur la paie', () {
    HrAttendancePayEffect effect({
      bool enabled = true,
      List<HrAttendanceDeduction> totals = const [],
      List<HrAttendanceDeduction> top = const [],
    }) => HrAttendancePayEffect(
      month: '2026-10',
      deductionEnabled: enabled,
      payrollStatus: HrRecapPayrollStatus.none,
      totals: totals,
      top: top,
    );

    testWidgets('une ligne par devise, et les agents les plus touchés', (
      tester,
    ) async {
      final h = await pump(
        tester,
        overview: overviewOf(
          payEffect: effect(
            totals: const [
              HrAttendanceDeduction(
                currency: 'USD',
                absenceDeductionInCents: 1250,
              ),
              HrAttendanceDeduction(
                currency: 'CDF',
                absenceDeductionInCents: 4000000,
              ),
            ],
            top: const [
              HrAttendanceDeduction(
                staffMemberId: 'a-1',
                currency: 'USD',
                absenceDeductionInCents: 1250,
              ),
            ],
          ),
        ),
      );

      expect(
        find.textContaining('Retenues prévues sur la paie d’octobre 2026'),
        findsNWidgets(2),
      );
      expect(find.textContaining('MWAMBA Clarisse : 12,50'), findsOneWidget);
      expect(find.text('retenues sur la paie'), findsOneWidget);
      await tester.tap(find.text('Récapitulatif pour la paie'));
      final event =
          verify(() => h.navigation.add(captureAny())).captured.last
              as SubMenuItemSelected;
      expect(event.subMenuId, MenuConstants.hrPresenceRecapId);
    });

    testWidgets('sans retenue à l\'école, ou sans droit sur la paie', (
      tester,
    ) async {
      await pump(
        tester,
        overview: overviewOf(payEffect: effect(enabled: false)),
      );
      expect(
        find.text('L’école n’applique pas la retenue pour absence.'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox());
      await pump(tester);
      expect(
        find.text('Les montants sont réservés à la direction.'),
        findsOneWidget,
      );
      expect(find.text('signalées à la paie'), findsOneWidget);
    });
  });

  testWidgets('la tendance dit ses semaines ; sous deux, une phrase', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Tendance sur 2 semaines'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, overview: overviewOf(trend: const []));
    expect(
      find.text('Pas encore assez de semaines pointées pour une tendance.'),
      findsOneWidget,
    );
  });

  testWidgets('le calendrier : une case ouvre son jour, la ligne l\'agent', (
    tester,
  ) async {
    final h = await pump(
      tester,
      location: '/rh-presences/tableau',
      calendar: HrAttendanceCalendar(
        days: const ['2026-10-21', '2026-10-22'],
        staff: [
          HrAttendanceCalendarRow(
            agent: staffRow(
              'a-2',
              lastName: 'KALALA',
              firstName: 'Didier',
            ).agent,
            cells: const [
              HrAttendanceCell.late,
              HrAttendanceCell.absentUnjustified,
            ],
          ),
        ],
      ),
    );

    expect(find.text('M21'), findsOneWidget);
    expect(find.text('J22'), findsOneWidget);
    await tester.tap(find.byTooltip('Voir le détail · KALALA Didier'));
    await tester.pumpAndSettle();
    expect(h.opened.single.order, ['a-2']);

    await tester.tap(
      find.bySemanticsLabel(
        'KALALA Didier · jeudi 22 octobre 2026 · absence non justifiée',
      ),
    );
    await tester.pumpAndSettle();
    expect(h.address, endsWith('?jour=2026-10-22'));
  });
}
