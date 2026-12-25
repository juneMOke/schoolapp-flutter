import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/bloc/receipt_presence_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/show_receipt_sheet.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _Receipt extends MockCubit<PaymentReceiptState>
    implements PaymentReceiptCubit {}

class _Printed extends MockCubit<TicketPrintStatusState>
    implements TicketPrintStatusCubit {}

class _Correction extends MockCubit<PaymentCorrectionState>
    implements PaymentCorrectionCubit {}

class _Presence extends MockCubit<ReceiptPresence>
    implements ReceiptPresenceCubit {}

final _model = ReceiptSheetModel(
  paymentId: 'p1',
  receiptNumber: 'FA-2026-000123',
  amount: const Money(8500000, 'CDF'),
  paidAt: DateTime(2026, 9, 5, 10, 42),
  method: ReceiptMethod.cash,
  collectedBy: 'Ilunga Céline',
  payerName: 'Kabila Marie',
  studentName: 'KABILA MUTOMBO Joseph',
  studentId: 's1',
  academicYearId: 'y1',
  classroom: '6e A',
  allocations: const [
    ReceiptAllocation(
      label: 'Minerval',
      amount: Money(8500000, 'CDF'),
      settled: false,
      total: Money(25500000, 'CDF'),
    ),
  ],
);

void main() {
  late _Correction correction;
  late _Presence presence;

  setUpAll(() {
    registerFallbackValue(
      const PaymentCorrectionDraft(
        paymentId: 'x',
        reason: PaymentCorrectionReason.other,
      ),
    );
  });

  setUp(() {
    correction = _Correction();
    presence = _Presence();
    when(() => correction.state).thenReturn(const PaymentCorrectionState());
    when(() => correction.submit(any())).thenAnswer((_) async {});
    when(() => presence.state).thenReturn(ReceiptPresence.present);
  });

  Future<void> pump(
    WidgetTester tester, {
    ReceiptSheetModel? model,
    Size size = const Size(1280, 800),
    ReceiptCorrect? onCorrect,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final receipt = _Receipt();
    final printed = _Printed();
    when(() => receipt.state).thenReturn(const PaymentReceiptState());
    when(() => printed.state).thenReturn(const TicketPrintStatusState());
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<PaymentReceiptCubit>.value(value: receipt),
              BlocProvider<TicketPrintStatusCubit>.value(value: printed),
              BlocProvider<PaymentCorrectionCubit>.value(value: correction),
              BlocProvider<ReceiptPresenceCubit>.value(value: presence),
            ],
            child: ReceiptSheet(model: model ?? _model, onCorrect: onCorrect),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('montre le versement, sa répartition et l impression', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Détail du paiement · caisse francs'), findsOneWidget);
    expect(find.textContaining('FA-2026-000123'), findsOneWidget);
    expect(find.text('Minerval'), findsOneWidget);
    expect(find.textContaining('acompte'), findsOneWidget);
    expect(find.text('Jamais imprimé depuis cette tablette.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('annuler : la liste unique de motifs, puis le geste outbox', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Annuler le versement'));
    await tester.tap(find.text('Annuler le versement'));
    await tester.pumpAndSettle();
    for (final label in [
      'Erreur de montant',
      'Mauvais élève sélectionné',
      'Mauvaise rubrique',
      'Erreur de devise',
      'Saisi deux fois',
      'Autre',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.ensureVisible(find.text('Erreur de devise'));
    await tester.tap(find.text('Erreur de devise'));
    await tester.pumpAndSettle();
    final confirm = find.widgetWithText(FilledButton, 'Annuler le versement');
    // Sans réponse sur l'argent, le geste ne part pas.
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await answer(tester, "Non, rien n'est rendu");
    expect(find.textContaining('Aucun argent ne sort'), findsOneWidget);
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump();
    final draft =
        verify(() => correction.submit(captureAny())).captured.single
            as PaymentCorrectionDraft;
    expect(draft.reason, PaymentCorrectionReason.wrongCurrency);
    expect(draft.cashMoved, isFalse);
  });

  testWidgets('annuler en rendant l argent : la sortie de caisse part', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Annuler le versement'));
    await tester.tap(find.text('Annuler le versement'));
    await tester.pumpAndSettle();
    await answer(tester, 'Erreur de montant');
    await answer(tester, "Oui, l'argent est rendu");
    expect(
      find.textContaining("Le montant sort de la caisse aujourd'hui."),
      findsOneWidget,
    );
    final confirm = find.widgetWithText(FilledButton, 'Annuler le versement');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump();
    final draft =
        verify(() => correction.submit(captureAny())).captured.single
            as PaymentCorrectionDraft;
    expect(draft.cashMoved, isTrue);
  });

  for (final method in [ReceiptMethod.mobileMoney, ReceiptMethod.other]) {
    testWidgets('annuler hors espèces ($method) : pas de question, rien ne '
        'bouge en caisse', (tester) async {
      await pump(
        tester,
        model: ReceiptSheetModel(
          paymentId: 'p3',
          amount: const Money(8500000, 'CDF'),
          paidAt: DateTime(2026, 9, 5, 9, 12),
          studentName: 'KALONJI Ntumba Nathalie',
          method: method,
        ),
      );
      await tester.ensureVisible(find.text('Annuler le versement'));
      await tester.tap(find.text('Annuler le versement'));
      await tester.pumpAndSettle();
      expect(find.textContaining('est-il rendu'), findsNothing);
      await answer(tester, 'Saisi deux fois');
      final confirm = find.widgetWithText(FilledButton, 'Annuler le versement');
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pump();
      final draft =
          verify(() => correction.submit(captureAny())).captured.single
              as PaymentCorrectionDraft;
      expect(draft.cashMoved, isFalse);
    });
  }

  testWidgets('corriger : le motif choisi part avec la correction', (
    tester,
  ) async {
    final calls = <List<Object?>>[];
    await pump(
      tester,
      onCorrect: (paymentId, studentId, yearId, reason, detail) async =>
          calls.add([paymentId, studentId, yearId, reason, detail]),
    );
    await tester.ensureVisible(find.text('Corriger'));
    await tester.tap(find.text('Corriger'));
    await tester.pumpAndSettle();
    expect(find.textContaining('est-il rendu'), findsNothing);
    await tester.ensureVisible(find.text('Saisi deux fois'));
    await tester.tap(find.text('Saisi deux fois'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Annuler et ressaisir'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Annuler et ressaisir'));
    await tester.pumpAndSettle();
    expect(calls, [
      ['p1', 's1', 'y1', PaymentCorrectionReason.duplicate, null],
    ]);
    verifyNever(() => correction.submit(any()));
  });

  for (final (method, offered) in [
    (ReceiptMethod.cash, true),
    (ReceiptMethod.mobileMoney, false),
  ]) {
    testWidgets('corriger un versement converti ($method) : $offered', (
      tester,
    ) async {
      await pump(
        tester,
        onCorrect: (_, _, _, _, _) async {},
        model: ReceiptSheetModel(
          paymentId: 'p2',
          amount: const Money(22800000, 'CDF'),
          paidAt: DateTime(2026, 9, 5, 9, 12),
          studentName: 'KALONJI Ntumba Nathalie',
          studentId: 's1',
          academicYearId: 'y1',
          convertedFrom: 'USD',
          rate: 2850,
          method: method,
        ),
      );
      expect(find.text('Corriger'), offered ? findsOneWidget : findsNothing);
      expect(
        find.textContaining('pas en espèces'),
        offered ? findsNothing : findsOneWidget,
      );
    });
  }

  testWidgets('un bloc par devise de frais réglée, et le rendu de monnaie', (
    tester,
  ) async {
    await pump(
      tester,
      model: ReceiptSheetModel(
        paymentId: 'p2',
        amount: const Money(22000, 'USD'),
        paidAt: DateTime(2026, 9, 5, 9, 12),
        studentName: 'KALONJI Ntumba Nathalie',
        convertedFrom: 'CDF',
        rate: 0.000350877193,
        changeGiven: const [Money(50000, 'CDF')],
        allocations: const [
          ReceiptAllocation(
            label: 'Inscription',
            amount: Money(28500000, 'CDF'),
            settled: true,
          ),
        ],
      ),
    );
    expect(find.text('Rendu de monnaie'), findsOneWidget);
    // Une seule carte (maquette) : la devise se lit sur chaque montant.
    expect(find.text('Répartition par frais'), findsOneWidget);
    expect(find.textContaining('frais en francs · 1'), findsOneWidget);
    // Le taux inverse du tender (A2) se lit « 1 $ = 2 850 FC ».
    expect(find.textContaining(FinDashLabels.rate(2850)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('« Autre » exige une précision', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Annuler le versement'));
    await tester.tap(find.text('Annuler le versement'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Autre'));
    await tester.tap(find.text('Autre'));
    await tester.pumpAndSettle();
    await answer(tester, "Non, rien n'est rendu");
    final confirm = find.widgetWithText(FilledButton, 'Annuler le versement');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Reçu imprimé deux fois');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
  });

  testWidgets('absent de la tablette : gestes fermés, indice de synchro', (
    tester,
  ) async {
    when(() => presence.state).thenReturn(ReceiptPresence.absent);
    await pump(tester);
    expect(find.text('Annuler le versement'), findsNothing);
    expect(
      find.text('Synchronisez la tablette pour corriger ce reçu.'),
      findsOneWidget,
    );
  });

  testWidgets('un reçu annulé : bandeau daté, motif, ticket d annulation', (
    tester,
  ) async {
    await pump(
      tester,
      model: _model.cancelled(
        ReceiptCancellation(
          at: DateTime(2026, 9, 5, 12, 16),
          by: 'Ilunga Céline',
          reasonCode: 'WRONG_ALLOCATION',
        ),
      ),
    );
    expect(
      find.textContaining('Versement annulé le 05/09/2026'),
      findsOneWidget,
    );
    expect(find.textContaining('Mauvaise rubrique'), findsOneWidget);
    expect(find.text('Ticket (annulé)'), findsOneWidget);
    expect(find.text('Annuler le versement'), findsNothing);
  });

  testWidgets('téléphone 360 : feuille sans débordement, texte ×1,3', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, size: const Size(360, 740));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cibles de 48 dp', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, size: const Size(360, 740));
    await tester.ensureVisible(find.text('Annuler le versement'));
    await tester.tap(find.text('Annuler le versement'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('ouverte pour de vrai : au-dessus de l app, et elle rend '
      '« annulé » à son appelant', (tester) async {
    final receipt = _Receipt();
    final printed = _Printed();
    when(() => receipt.state).thenReturn(const PaymentReceiptState());
    when(() => receipt.load(any())).thenAnswer((_) async {});
    when(() => receipt.close()).thenAnswer((_) async {});
    when(() => printed.state).thenReturn(const TicketPrintStatusState());
    when(() => printed.load(any())).thenAnswer((_) async {});
    when(() => printed.close()).thenAnswer((_) async {});
    when(() => correction.close()).thenAnswer((_) async {});
    when(() => presence.check(any())).thenAnswer((_) async {});
    when(() => presence.close()).thenAnswer((_) async {});
    final states = StreamController<PaymentCorrectionState>();
    addTearDown(states.close);
    whenListen(
      correction,
      states.stream,
      initialState: const PaymentCorrectionState(),
    );
    final getIt = GetIt.instance;
    getIt
      ..registerFactory<PaymentReceiptCubit>(() => receipt)
      ..registerFactory<TicketPrintStatusCubit>(() => printed)
      ..registerFactory<PaymentCorrectionCubit>(() => correction)
      ..registerFactory<ReceiptPresenceCubit>(() => presence);
    addTearDown(getIt.reset);
    ReceiptSheetResult? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Un navigateur de coque, comme celui de la barre latérale.
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showReceiptSheet(context, model: _model),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Minerval'), findsOneWidget);
    states.add(
      const PaymentCorrectionState(
        phase: PaymentCorrectionPhase.succeeded,
        outcome: PaymentCorrectionOutcome(correctionId: 'c1'),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Minerval'), findsNothing);
    expect(result?.cancelled, isTrue);
  });

  group('mouvement (pas de 16 ms)', () {
    Future<void> steps(WidgetTester tester, Duration total) async {
      const step = Duration(milliseconds: 16);
      for (var t = Duration.zero; t < total; t += step) {
        await tester.pump(step);
      }
    }

    testWidgets('M7 : les motifs descendent de 6 px en 280 ms', (tester) async {
      await pump(tester);
      await tester.ensureVisible(find.text('Annuler le versement'));
      await tester.tap(find.text('Annuler le versement'));
      await tester.pump();
      final chip = find.text('Autre');
      final start = tester.getTopLeft(chip).dy;
      await steps(tester, AppMotion.layout);
      final end = tester.getTopLeft(chip).dy;
      expect(end - start, closeTo(6, 0.5));
      await tester.pumpAndSettle();
    });

    testWidgets('M8 : tampon tenu, puis la fiche reste sur le reçu annulé', (
      tester,
    ) async {
      final states = StreamController<PaymentCorrectionState>();
      addTearDown(states.close);
      whenListen(
        correction,
        states.stream,
        initialState: const PaymentCorrectionState(),
      );
      await pump(tester);
      states.add(
        const PaymentCorrectionState(
          phase: PaymentCorrectionPhase.succeeded,
          outcome: PaymentCorrectionOutcome(correctionId: 'c1'),
        ),
      );
      await tester.pump();
      await steps(tester, const Duration(milliseconds: 600));
      expect(find.text('Versement annulé'), findsOneWidget);
      await steps(tester, AppMotion.confirm + AppMotion.confirmFade);
      await tester.pumpAndSettle();
      expect(find.text('Versement annulé'), findsNothing);
      expect(find.textContaining('Versement annulé le'), findsOneWidget);
      expect(find.text('Ticket (annulé)'), findsOneWidget);
    });
  });
}
