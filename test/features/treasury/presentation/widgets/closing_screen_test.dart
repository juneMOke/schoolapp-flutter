import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_closure.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_movement.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_day_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/services/cash_pending_probe.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_closing_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/closing_screen.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/closing/day_card.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';

class _MockRepository extends Mock implements TreasuryDayRepository {}

class _MockProbe extends Mock implements CashPendingProbe {}

final _promoterClosure = CashClosure(
  id: 'clo-usd',
  registerId: 'reg-usd',
  currency: TreasuryCurrency.usd,
  cashDay: demoDay,
  closedAt: DateTime.utc(2026, 10, 22, 16, 45),
  closedByName: 'Junior Moke',
  closedByRole: 'DIRECTOR',
  matches: true,
  expectedInCents: 481900,
  declaredInCents: 481900,
  gapInCents: 0,
);

final _teamClosure = CashClosure(
  id: 'clo-usd',
  registerId: 'reg-usd',
  currency: TreasuryCurrency.usd,
  cashDay: demoDay,
  closedAt: DateTime.utc(2026, 10, 22, 16, 45),
  closedByName: 'Lukusa Grâce',
  closedByRole: 'SUPER_ADMIN',
  matches: true,
  expectedInCents: 481900,
  declaredInCents: 481900,
  gapInCents: 0,
);

Future<void> _pump(
  WidgetTester tester,
  TreasuryDay day, {
  bool online = true,
  int pendingUsd = 0,
  bool canClose = true,
  void Function(CashDaySummary summary)? onClose,
  bool canReopen = false,
  bool canAnswer = false,
  List<CashMovement> movements = const [],
}) async {
  final repo = _MockRepository();
  final probe = _MockProbe();
  when(() => repo.day(any())).thenAnswer((_) async => Right(day));
  when(
    () => repo.movements(
      any(),
      registerId: any(named: 'registerId'),
      direction: any(named: 'direction'),
    ),
  ).thenAnswer((_) async => Right(movements));
  when(
    () => repo.period(any(), any()),
  ).thenAnswer((_) async => Right(treasuryWeek()));
  // La carte crée la liste dépliée par GetIt.
  final getIt = GetIt.instance;
  if (getIt.isRegistered<TreasuryDayRepository>()) {
    getIt.unregister<TreasuryDayRepository>();
  }
  getIt.registerSingleton<TreasuryDayRepository>(repo);
  when(() => probe.pendingFor(any())).thenAnswer(
    (invocation) async =>
        invocation.positionalArguments.first == TreasuryCurrency.usd
        ? pendingUsd
        : 0,
  );
  await tester.pumpWidget(
    treasuryHost(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => CashClosingCubit(repo, probe, initialDate: day.date),
          ),
          BlocProvider(create: (_) => loadedOverviewCubit()),
        ],
        child: ClosingScreen(
          online: online,
          callbacks: ClosingCallbacks(
            close: canClose ? onClose ?? (_) {} : null,
            reopen: canReopen ? (_) {} : null,
            answer: canAnswer ? (_, _) async {} : null,
            openReport: (_) {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    registerFallbackValue(TreasuryCurrency.usd);
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(MovementDirection.inflow);
  });
  tearDown(() {
    if (GetIt.instance.isRegistered<TreasuryDayRepository>()) {
      GetIt.instance.unregister<TreasuryDayRepository>();
    }
  });

  testAtReferenceFormats('une caisse ouverte, une clôturée avec écart', (
    tester,
    _,
  ) async {
    await _pump(
      tester,
      treasuryDay([usdDay(), cdfDay(closure: closedWithGap)]),
    );
    expect(find.text('Clôture de caisse'), findsOneWidget);
    expect(find.text('Jeudi 22 octobre 2026'), findsOneWidget);
  });

  testWidgets('sans caisse, aucune date à parcourir', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay(const []));
    expect(find.text('Aucune caisse'), findsOneWidget);
    expect(find.text('Jeudi 22 octobre 2026'), findsNothing);
  });

  testWidgets('tablette debout : la frise sur une ligne, la date et son choix '
      'sur la même', (tester) async {
    setTestWindow(tester, const Size(700, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    double middle(Finder text) => tester.getCenter(text).dy;
    expect(
      middle(find.textContaining('Rapport du jour').first),
      closeTo(middle(find.text('Ce soir')), 6),
    );
    expect(
      middle(find.text('22/10/2026').last),
      closeTo(middle(find.text('Jeudi 22 octobre 2026')), 16),
    );
  });

  testWidgets('journée clôturée : la pastille du rapport est pleine', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(
      tester,
      treasuryDay([
        usdDay(closure: _promoterClosure),
        cdfDay(closure: closedWithGap),
      ]),
    );
    final label = tester.widget<Text>(find.text('Rapport du jour'));
    final ink = (label.textSpan! as TextSpan).style?.color;
    expect(ink, AppColors.textPrimary);
  });

  testWidgets('F5 relit la journée affichée', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    final repo = GetIt.instance<TreasuryDayRepository>();
    clearInteractions(repo);
    await tester.sendKeyEvent(LogicalKeyboardKey.f5);
    await tester.pumpAndSettle();
    verify(() => repo.day(demoDay)).called(1);
  });

  testWidgets('glisser vers la droite au doigt ouvre la veille', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.fling(find.byType(DayCard).first, const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Mercredi 21 octobre 2026'), findsOneWidget);
  });

  testWidgets('contre-épreuve : glisser à la souris ne change pas de jour', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.fling(
      find.byType(DayCard).first,
      const Offset(300, 0),
      1000,
      deviceKind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(find.text('Jeudi 22 octobre 2026'), findsOneWidget);
  });

  testWidgets('← ouvre la veille, → revient', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Mercredi 21 octobre 2026'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Jeudi 22 octobre 2026'), findsOneWidget);
  });

  testWidgets('poste : la date se tape au clavier', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.tap(
      find.widgetWithIcon(OutlinedButton, Icons.calendar_today_outlined),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InputDatePickerFormField), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('au doigt : la date se choisit au calendrier', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.tap(
      find.widgetWithIcon(OutlinedButton, Icons.calendar_today_outlined),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDatePicker), findsOneWidget);
  });

  testWidgets('un bouton au focus du clavier : ← change de journée, le '
      'focus ne bouge pas en plus', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus;
    expect(focused, isNot(isA<FocusScopeNode>()));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(find.text('Mercredi 21 octobre 2026'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus, same(focused));
  });

  testWidgets('le bandeau compte en vrai pluriel', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(
      tester,
      treasuryDay([usdDay(), cdfDay(closure: closedWithGap)]),
    );
    expect(find.textContaining('1 caisse sur 2 clôturée'), findsOneWidget);
  });

  testWidgets(
    'l écart reste lisible : montant, attendu, déclaré, justification',
    (tester) async {
      setTestWindow(tester, const Size(1280, 1400));
      await _pump(tester, treasuryDay([cdfDay(closure: closedWithGap)]));
      expect(
        find.textContaining('Écart de clôture −5 000 FC · manquant'),
        findsOneWidget,
      );
      expect(find.text('« Erreur de rendu de monnaie »'), findsOneWidget);
    },
  );

  testWidgets('hors ligne : le bouton est désactivé, et dit pourquoi', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay()]), online: false);
    expect(
      find.text('Clôture impossible hors ligne. Reconnectez la tablette.'),
      findsOneWidget,
    );
    expect(_closeButtonEnabled(tester), isFalse);
  });

  testWidgets('des envois en attente : le bouton attend (D2)', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay()]), pendingUsd: 2);
    expect(
      find.textContaining('2 mouvements pas encore envoyés au serveur'),
      findsOneWidget,
    );
    expect(_closeButtonEnabled(tester), isFalse);
  });

  testWidgets('une ligne arrivée après clôture attend sa réponse (R19)', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(pendingAfterClosureCount: 1)]));
    expect(
      find.textContaining(
        '1 paiement arrivé après la clôture d\'hier à confirmer.',
      ),
      findsOneWidget,
    );
    expect(_closeButtonEnabled(tester), isFalse);
  });

  testWidgets('tout est prêt : le bouton s active', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay()]));
    expect(_closeButtonEnabled(tester), isTrue);
  });

  testWidgets('sans le droit de clôturer : consultation seule', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay()]), canClose: false);
    expect(find.textContaining('Consultation seule'), findsOneWidget);
    expect(find.text('Clôturer la caisse'), findsNothing);
  });

  testWidgets('clôturée par l équipe ETEELO : jamais « (promoteur) »', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(closure: _teamClosure)]));
    expect(
      find.textContaining('par Lukusa Grâce (équipe ETEELO)'),
      findsOneWidget,
    );
    expect(find.textContaining('(promoteur)'), findsNothing);
  });

  testWidgets('clôturée par le promoteur : dit « (promoteur) » et offre la '
      'réouverture au promoteur', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(
      tester,
      treasuryDay([usdDay(closure: _promoterClosure)]),
      canReopen: true,
    );
    expect(find.textContaining('par Junior Moke (promoteur)'), findsOneWidget);
    expect(find.text('Rouvrir la journée'), findsOneWidget);
  });

  testWidgets('un jour passé non clôturé : « Non clôturée », pas de bouton', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    final past = DateTime(2026, 10, 21);
    await _pump(tester, treasuryDay([usdDay()], date: past));
    expect(find.text('Non clôturée'), findsOneWidget);
    expect(find.text('Clôturer la caisse'), findsNothing);
  });

  testWidgets('la réouverture n est pas offerte hors ligne', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    final closed = treasuryDay([usdDay(closure: _promoterClosure)]);
    await _pump(tester, closed, canReopen: true, online: false);
    expect(find.text('Rouvrir la journée'), findsNothing);
  });

  testWidgets('la réouverture n est pas offerte un jour passé', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    final past = DateTime(2026, 10, 21);
    await _pump(
      tester,
      treasuryDay([usdDay(closure: _promoterClosure)], date: past),
      canReopen: true,
    );
    expect(find.text('Rouvrir la journée'), findsNothing);
  });

  testWidgets(
    'une ligne arrivée après clôture se règle sur sa journée, même passée',
    (tester) async {
      setTestWindow(tester, const Size(1280, 1400));
      final past = DateTime(2026, 10, 21);
      await _pump(
        tester,
        treasuryDay([usdDay(pendingAfterClosureCount: 1)], date: past),
        canAnswer: true,
        movements: [afterClosurePayment],
      );
      await tester.tap(find.text('Voir le détail').first);
      await tester.pumpAndSettle();
      expect(find.text('Déjà en caisse hier'), findsOneWidget);
    },
  );

  testWidgets(
    'une ligne arrivée après clôture puis annulée garde sa question (PR back #230)',
    (tester) async {
      setTestWindow(tester, const Size(1280, 1400));
      final cancellation = CashMovement(
        id: 'mv-cancel',
        registerId: 'reg-usd',
        currency: TreasuryCurrency.usd,
        cashDay: demoDay,
        businessDay: demoDay,
        occurredAt: DateTime.utc(2026, 10, 22, 9),
        direction: MovementDirection.outflow,
        amountInCents: 2000,
        source: MovementSource.fees,
        nature: MovementNature.cancellation,
        label: 'Annulation — CF-RC-2627-000123',
        undoesMovementId: afterClosurePayment.id,
      );
      await _pump(
        tester,
        treasuryDay([usdDay()]),
        canAnswer: true,
        movements: [afterClosurePayment, cancellation],
      );
      await tester.tap(find.text('Voir le détail').first);
      await tester.pumpAndSettle();
      // Le libellé du serveur se range en colonnes : l'élève, puis les frais.
      expect(find.text('Kabongo Mwamba · 6e A'), findsOne);
      expect(find.text('Frais de scolarité'), findsOne);
      expect(find.text('Déjà en caisse hier'), findsOneWidget);
      // La liste des entrées ne montre pas la sortie qui l'a défaite.
      expect(find.text('Annulation — CF-RC-2627-000123'), findsNothing);
    },
  );

  testWidgets('sur une carte large, les trois cases tiennent sur une rangée', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay()]));
    final opening = tester.getTopLeft(
      find
          .ancestor(of: find.text('OUVERTURE'), matching: find.byType(Material))
          .first,
    );
    final outflows = tester.getTopLeft(
      find
          .ancestor(of: find.text('SORTIES'), matching: find.byType(Material))
          .first,
    );
    expect(outflows.dy, opening.dy);
  });

  testAtReferenceFormats('la semaine : totaux et jour par jour', (
    tester,
    _,
  ) async {
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    final week = find.textContaining(RegExp('^(Hebdomadaire|Semaine)\$'));
    await tester.ensureVisible(week);
    await tester.tap(week);
    await tester.pumpAndSettle();
    expect(find.text('Jour par jour'), findsOneWidget);
  });

  testWidgets('la semaine montre l écart en montant exact', (tester) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.tap(find.text('Hebdomadaire'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'écart ${TreasuryFormat.signedMoney(-500000, TreasuryCurrency.cdf)}',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('Non clôturée'), findsOneWidget);
  });

  testWidgets('la semaine montre la justification d un écart sur sa ligne', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.tap(find.text('Hebdomadaire'));
    await tester.pumpAndSettle();
    expect(find.text('« Erreur de rendu de monnaie »'), findsOneWidget);
  });

  testWidgets('toucher une journée de la semaine la rouvre en Journalier', (
    tester,
  ) async {
    setTestWindow(tester, const Size(800, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.tap(find.text('Hebdomadaire'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercredi 21 oct.'));
    await tester.pumpAndSettle();
    expect(find.text('Jour par jour'), findsNothing);
    expect(find.text('Mercredi 21 octobre 2026'), findsOneWidget);
  });

  testWidgets('retour Android depuis une journée de la semaine : la semaine '
      'revient, sans quitter l écran', (tester) async {
    setTestWindow(tester, const Size(800, 1400));
    await _pump(tester, treasuryDay([usdDay(), cdfDay()]));
    await tester.tap(find.text('Hebdomadaire'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercredi 21 oct.'));
    await tester.pumpAndSettle();
    expect(find.text('Jour par jour'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Jour par jour'), findsOneWidget);
    expect(find.text('Clôture de caisse'), findsOneWidget);
  });

  testWidgets('le journalier reste verrouillé tant qu une caisse est ouverte', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1600));
    await _pump(
      tester,
      treasuryDay([usdDay(), cdfDay(closure: closedWithGap)]),
    );
    expect(
      find.text('Disponible après la clôture de la dernière caisse.'),
      findsOneWidget,
    );
    expect(find.text('PDF'), findsNothing);
  });

  testWidgets('journée clôturée : le rapport du jour s ouvre', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    await _pump(tester, treasuryDay([cdfDay(closure: closedWithGap)]));
    expect(find.textContaining('RJ-20261022'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
  });

  testWidgets('un jour passé non clôturé : dit pourquoi, et son rapport '
      's ouvre en provisoire', (tester) async {
    setTestWindow(tester, const Size(1280, 2000));
    final past = DateTime(2026, 10, 21);
    await _pump(tester, treasuryDay([usdDay()], date: past));
    expect(
      find.text('Disponible après la clôture de la dernière caisse.'),
      findsNothing,
    );
    expect(find.text('Journée non clôturée'), findsOneWidget);
    expect(
      find.textContaining('Pas de clôture rétroactive', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Provisoire · non clôturé'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
  });

  testWidgets('la frise « Ce soir » : une pastille par caisse, puis le '
      'rapport, qui attend', (tester) async {
    setTestWindow(tester, const Size(1280, 2000));
    final closed = <String>[];
    await _pump(
      tester,
      treasuryDay([usdDay(), cdfDay(closure: closedWithGap)]),
      onClose: (summary) => closed.add(summary.register.id),
    );
    expect(find.text('Ce soir'), findsOneWidget);
    expect(find.textContaining('Caisse CDF · 17:45'), findsOneWidget);
    expect(
      find.text('Rapport du jour · après la dernière clôture'),
      findsOneWidget,
    );
    await tester.tap(find.text('Caisse USD · clôturer'));
    expect(closed, ['reg-usd']);
  });

  testWidgets('la frise ne clôture pas sans réseau', (tester) async {
    setTestWindow(tester, const Size(1280, 2000));
    await _pump(tester, treasuryDay([usdDay()]), online: false);
    expect(find.text('Caisse USD · ouverte'), findsOneWidget);
    expect(find.text('Caisse USD · clôturer'), findsNothing);
  });

  testWidgets('la frise se retire en semaine', (tester) async {
    setTestWindow(tester, const Size(1280, 2000));
    await _pump(tester, treasuryDay([usdDay()]));
    await tester.tap(find.text('Hebdomadaire'));
    await tester.pumpAndSettle();
    expect(find.text('Ce soir'), findsNothing);
  });

  testWidgets('« Voir et confirmer » ouvre la liste où la ligne attend', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 2000));
    await _pump(
      tester,
      treasuryDay([usdDay(pendingAfterClosureCount: 1)]),
      canAnswer: true,
      movements: [afterClosurePayment],
    );
    await tester.tap(find.text('Voir et confirmer'));
    await tester.pumpAndSettle();
    expect(find.text('Déjà en caisse hier'), findsOneWidget);
  });

  testWidgets('un reçu annulé reste dans les entrées, avec son motif', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 2000));
    await _pump(
      tester,
      treasuryDay([usdDay()]),
      movements: [
        CashMovement(
          id: 'mv-c',
          registerId: 'reg-usd',
          currency: TreasuryCurrency.usd,
          cashDay: demoDay,
          businessDay: demoDay,
          occurredAt: DateTime.utc(2026, 10, 22, 9),
          direction: MovementDirection.inflow,
          amountInCents: 2000,
          source: MovementSource.fees,
          nature: MovementNature.entry,
          label: 'Frais de scolarité — Kabongo Mwamba · 6e A',
          cancellation: const ReceiptCancellation(
            reason: 'Paiement remboursé au parent',
            cashReturned: false,
          ),
        ),
      ],
    );
    await tester.tap(find.text('Voir le détail').first);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Reçu annulé — Paiement remboursé au parent · argent non rendu',
      ),
      findsOneWidget,
    );
    final name = tester.widget<Text>(find.text('Kabongo Mwamba · 6e A'));
    expect(name.style?.color, TreasuryTones.outflow.ink);
  });
}

bool _closeButtonEnabled(WidgetTester tester) {
  final button = tester.widget<ButtonStyleButton>(
    find
        .ancestor(
          of: find.text('Clôturer la caisse'),
          matching: find.bySubtype<ButtonStyleButton>(),
        )
        .first,
  );
  return button.onPressed != null;
}
