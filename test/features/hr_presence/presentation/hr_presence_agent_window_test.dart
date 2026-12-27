import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_day_cell.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_pay.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_year.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';

import '../../../test_helpers/reference_formats.dart';
import '../../staff/staff_builders.dart';
import '../hr_presence_builders.dart';
import 'hr_presence_file_harness.dart';

void main() {
  late HrPresenceFileHarness h;
  bool? result;
  final months = <String>[];
  final agents = <String>[];

  setUpAll(HrPresenceFileHarness.registerFallbacks);
  setUp(() {
    h = HrPresenceFileHarness()..register();
    result = null;
    months.clear();
    agents.clear();
  });
  tearDown(() async => getIt.reset());

  Future<void> open(
    WidgetTester tester, {
    String month = '2026-10',
    bool annual = false,
    List<String> order = const ['a-1', 'a-2'],
    Size? size = const Size(1280, 1500),
  }) async {
    if (size != null) setTestWindow(tester, size);
    await pumpFileApp(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showHrPresenceAgentWindow(
            context,
            HrPresenceAgentWindowRequest(
              staffMemberId: 'a-1',
              month: month,
              annual: annual,
              order: order,
              onScopeChanged: (month, {required annual}) => months.add(month),
              onAgentChanged: agents.add,
            ),
          ),
          child: const Text('ouvrir'),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('le mois : chiffres, jours, heure moyenne, incidents', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('MWAMBA ILUNGA'), findsOneWidget);
    expect(find.text('Secrétaire · Administratif'), findsOneWidget);
    expect(find.text('Absentéiste'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('1 j'), findsOneWidget);
    expect(find.text('sur 3 jours pointés'), findsOneWidget);
    expect(find.text('12 min cumulées'), findsOneWidget);
    expect(find.text('0 justifiée · 1 non'), findsOneWidget);
    // Vingt-deux jours du lundi au vendredi en octobre 2026.
    expect(find.byType(AgentWindowDayCell), findsNWidgets(22));
    expect(find.text('+12′'), findsOneWidget);
    expect(find.textContaining('07:39'), findsOneWidget);
    expect(find.text('2 à justifier'), findsOneWidget);
    expect(find.text('Justifier'), findsNWidgets(2));
    expect(
      find.text('Profil : absences ≥ 10 % ou 3 non justifiées'),
      findsOneWidget,
    );
    // Sans droit sur la paie, la carte n'existe pas.
    expect(find.byType(AgentWindowPay), findsNothing);
  });

  testWidgets('flèches et clavier parcourent la liste ; Échap ferme', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(agents, ['a-2']);
    expect(find.text('2 / 2'), findsOneWidget);
    verify(() => h.month('a-2', month: '2026-10')).called(1);
    // Au bout de la liste, rien ne bouge.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(agents, ['a-2']);
    await tester.tap(find.byTooltip('Agent précédent'));
    await tester.pumpAndSettle();
    expect(agents, ['a-2', 'a-1']);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Fiche de présence'), findsNothing);
    expect(result, isFalse);
  });

  testWidgets('sans liste, pas de voisins', (tester) async {
    await open(tester, order: const []);
    expect(find.byTooltip('Agent suivant'), findsNothing);
  });

  testWidgets('le mois changé dans la fenêtre est dit à la page', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Mois précédent'));
    await tester.pumpAndSettle();
    expect(months, ['2026-09']);
    expect(find.text('Septembre 2026'), findsOneWidget);
  });

  testWidgets('l\'année : un mois passé s\'ouvre, un mois à venir non', (
    tester,
  ) async {
    await open(tester, annual: true);
    expect(find.byType(AgentWindowYearBar), findsNWidgets(3));
    expect(find.text('Année 2026–2027'), findsOneWidget);
    await tester.tap(find.byType(AgentWindowYearBar).last);
    await tester.pumpAndSettle();
    expect(find.text('L’année mois par mois'), findsOneWidget);
    await tester.tap(find.byType(AgentWindowYearBar).first);
    await tester.pumpAndSettle();
    expect(find.text('Le mois jour par jour'), findsOneWidget);
    expect(months, ['2026-09']);
  });

  testWidgets('justifier : écrit, oublie la retenue, relit et rend vrai', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Justifier').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maladie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    verify(() => h.save(any())).called(1);
    verify(() => h.forget(staffMemberId: 'a-1', day: '2026-10-05')).called(1);
    verify(() => h.month('a-1', month: '2026-10')).called(2);
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('mois clos : plus de bouton, et on le dit', (tester) async {
    h.closed = true;
    await open(tester);
    expect(find.text('Justifier'), findsNothing);
    expect(
      find.text('Mois clos : les justifications ne changent plus.'),
      findsOneWidget,
    );
  });

  group('effet sur la paie', () {
    Future<void> withPay(WidgetTester tester, dynamic pay) async {
      when(
        () => h.month(any(), month: any(named: 'month')),
      ).thenAnswer((_) async => Right(agentMonthOf(payEffect: pay)));
      await open(tester);
    }

    testWidgets('mensuel : l\'opération et le brut après absences', (
      tester,
    ) async {
      await withPay(tester, payEffectOf());
      expect(find.text('règle de la Paie'), findsOneWidget);
      expect(find.text('320,00\u00A0\$'), findsOneWidget);
      expect(find.text('22 j'), findsOneWidget);
      expect(find.text('14,55\u00A0\$'), findsOneWidget);
      expect(find.textContaining('305,45\u00A0\$'), findsOneWidget);
    });

    testWidgets('francs : sans décimales', (tester) async {
      await withPay(
        tester,
        payEffectOf(currency: 'CDF', base: 50000000, deduction: 2272700),
      );
      expect(find.text('22\u00A0727\u00A0FC'), findsOneWidget);
    });

    testWidgets('vacataire à l\'heure : jamais de retenue', (tester) async {
      await withPay(
        tester,
        payEffectOf(base: 16000, hourlyRate: 800, workedMinutes: 1200),
      );
      expect(find.text('20 h'), findsOneWidget);
      expect(
        find.text('Aucune retenue, seules les heures prestées sont payées.'),
        findsOneWidget,
      );
      expect(find.text('retenue'), findsNothing);
    });

    testWidgets('retenue coupée à l\'école', (tester) async {
      await withPay(tester, payEffectOf(enabled: false, deduction: 0));
      expect(find.textContaining('est désactivée'), findsOneWidget);
      expect(find.text('retenue'), findsNothing);
    });
  });

  testWidgets('sans téléphone complet, pas de rappel', (tester) async {
    h.members = [member('a-1', phoneNumber: null)];
    await open(tester);
    expect(find.text('Envoyer un rappel'), findsNothing);
  });

  testWidgets('avec téléphone, « Envoyer un rappel »', (tester) async {
    await open(tester);
    expect(find.text('Envoyer un rappel'), findsOneWidget);
  });

  testWidgets('vacances : une phrase, ni chiffres ni calendrier', (
    tester,
  ) async {
    when(() => h.month(any(), month: any(named: 'month'))).thenAnswer(
      (_) async => Right(
        agentMonthOf(
          classDays: 0,
          days: const [],
          kpis: kpisOf(scored: 0, presences: 0, rate: null),
        ),
      ),
    );
    await open(tester);
    expect(
      find.text('Vacances : pas de pointage en octobre 2026.'),
      findsOneWidget,
    );
    expect(find.byType(AgentWindowDayCell), findsNothing);
    expect(find.text('Non pointés'), findsNothing);
  });

  testWidgets('hors ligne, les chiffres de la tablette le disent', (
    tester,
  ) async {
    when(() => h.month(any(), month: any(named: 'month'))).thenAnswer(
      (_) async => Right(agentMonthOf(source: HrPresenceSource.tablet)),
    );
    await open(tester);
    expect(find.textContaining('calculés sur cette tablette'), findsOneWidget);
  });

  for (final (name, failure, retry) in [
    ('réseau', offlineFailure, true),
    ('session', const InvalidCredentialsFailure('—'), true),
    ('droit', const UnauthorizedFailure('—'), false),
    ('serveur', const ServerFailure('—'), true),
    ('agent inconnu', const NotFoundFailure('—'), false),
  ]) {
    testWidgets('erreur $name : l\'agent reste nommé', (tester) async {
      when(
        () => h.month(any(), month: any(named: 'month')),
      ).thenAnswer((_) async => Left(failure));
      await open(tester);
      expect(find.textContaining('MWAMBA ILUNGA'), findsOneWidget);
      if (name != 'session') {
        expect(find.text('Réessayer'), retry ? findsOneWidget : findsNothing);
      }
    });
  }

  testAtReferenceFormats('Fenêtre, mois et année', (tester, format) async {
    when(() => h.month(any(), month: any(named: 'month'))).thenAnswer(
      (_) async => Right(
        agentMonthOf(payEffect: payEffectOf(), averageArrival: '07:39'),
      ),
    );
    await open(tester, size: null);
    expect(find.text('Fiche de présence'), findsOneWidget);
    await tester.ensureVisible(find.text('Année'));
    await tester.tap(find.text('Année'));
    await tester.pumpAndSettle();
    expect(find.text('L’année mois par mois'), findsOneWidget);
  });
}
