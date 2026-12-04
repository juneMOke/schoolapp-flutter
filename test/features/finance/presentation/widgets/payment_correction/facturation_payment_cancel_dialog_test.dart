import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_cancel_cash_effect.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/receipt_number_watch_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/correct_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_correction/facturation_payment_cancel_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockCorrect extends Mock implements CorrectPaymentUseCase {}

/// Le reçu du versement annulé : numéroté, annulation acquittée ou non.
class _Receipts implements PaymentReceiptResolver {
  PaymentReceiptReference reference = const PaymentReceiptReference(
    number: 'CF-RC-2627-000821',
    status: PaymentReceiptStatus.definitive,
  );

  @override
  Future<PaymentReceiptReference> resolve(String paymentId) async => reference;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Le geste « Annuler » : motif obligatoire, précision pour « Autre », et un
/// résultat toujours local.
void main() {
  late _MockCorrect correct;
  late _Receipts receipts;

  setUpAll(() {
    registerFallbackValue(
      const PaymentCorrectionDraft(
        paymentId: 'x',
        reason: PaymentCorrectionReason.other,
      ),
    );
  });

  setUp(() {
    receipts = _Receipts();
    getIt.registerFactory<ReceiptNumberWatchCubit>(
      () => ReceiptNumberWatchCubit(
        receipts,
        every: const Duration(milliseconds: 10),
        giveUpAfter: const Duration(milliseconds: 30),
      ),
    );
    correct = _MockCorrect();
    when(() => correct(any())).thenAnswer(
      (_) async => const Right(PaymentCorrectionOutcome(correctionId: 'pc-1')),
    );
  });

  tearDown(() => getIt.reset());

  Future<void> open(
    WidgetTester tester, {
    PaymentCancelCashPreview? cashPreview,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1024, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider(
            create: (_) => PaymentCorrectionCubit(correct),
            child: FacturationPaymentCancelDialog(
              paymentId: 'p-1',
              amountLabel: '150,00 \$',
              cashPreview: cashPreview,
              dateLabel: '25/09/2026',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  EteeloButton cta(WidgetTester tester) => tester
      .widgetList<EteeloButton>(find.byType(EteeloButton))
      .singleWhere((b) => b.label == 'Annuler le versement');

  Future<void> choose(WidgetTester tester, PaymentCorrectionReason r) async {
    final chip = find.byKey(ValueKey('payment-correction-reason-${r.code}'));
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
  }

  testWidgets('sans motif, rien ne part', (tester) async {
    await open(tester);

    expect(cta(tester).onPressed, isNull);
  });

  testWidgets('seuls les motifs d annulation sont proposés', (tester) async {
    await open(tester);

    expect(find.text('Double saisie'), findsOneWidget);
    expect(find.text('Mauvais montant'), findsNothing);
  });

  testWidgets('« Autre » exige une précision', (tester) async {
    await open(tester);
    await choose(tester, PaymentCorrectionReason.other);
    expect(cta(tester).onPressed, isNull);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('payment-correction-detail')),
        matching: find.byType(TextField),
      ),
      'Mauvaise élève',
    );
    await tester.pump();

    expect(cta(tester).onPressed, isNotNull);
  });

  // La borne du serveur (500) : au-delà, le geste serait refusé après coup.
  testWidgets('la précision est bornée à 500 caractères', (tester) async {
    await open(tester);
    await choose(tester, PaymentCorrectionReason.other);

    final field = find.descendant(
      of: find.byKey(const ValueKey('payment-correction-detail')),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'x' * 600);
    await tester.pump();

    expect(tester.widget<TextField>(field).controller!.text, hasLength(500));
  });

  testWidgets('le geste part avec son motif, puis dit son résultat', (
    tester,
  ) async {
    await open(tester);
    await choose(tester, PaymentCorrectionReason.duplicate);

    await tester.tap(find.widgetWithText(EteeloButton, 'Annuler le versement'));
    await tester.pump();
    await tester.pump();

    final draft =
        verify(() => correct(captureAny())).captured.single
            as PaymentCorrectionDraft;
    expect(draft.paymentId, 'p-1');
    expect(draft.reason, PaymentCorrectionReason.duplicate);
    expect(draft.replacement, isNull);
    expect(draft.cashMoved, isFalse);
    expect(find.text('Versement annulé'), findsOneWidget);
  });

  // Continuité des tickets RC, lot B : chaque numéro garde un papier.
  group('le ticket d annulation', () {
    Future<void> cancel(WidgetTester tester) async {
      await open(tester);
      await choose(tester, PaymentCorrectionReason.duplicate);
      await tester.tap(
        find.widgetWithText(EteeloButton, 'Annuler le versement'),
      );
      await tester.pump();
      await tester.pump();
    }

    bool printEnabled(WidgetTester tester) => tester
        .widget<ButtonStyleButton>(
          find.ancestor(
            of: find.text('Imprimer le ticket d\'annulation'),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        )
        .enabled;

    testWidgets('attend l accusé, puis renvoie vers la file', (tester) async {
      await cancel(tester);

      expect(printEnabled(tester), isFalse);
      expect(find.textContaining('dès que le serveur'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(printEnabled(tester), isFalse);
      expect(
        find.textContaining('depuis « Tickets à imprimer »'),
        findsOneWidget,
      );
    });

    // R2 : une origine jamais acceptée par le serveur n'a pas de numéro.
    testWidgets('annulation locale : aucun ticket promis', (tester) async {
      when(() => correct(any())).thenAnswer(
        (_) async => const Right(
          PaymentCorrectionOutcome(correctionId: 'pc-1', localOnly: true),
        ),
      );
      await cancel(tester);

      expect(find.text('Versement annulé'), findsOneWidget);
      expect(find.text('Imprimer le ticket d\'annulation'), findsNothing);
      expect(find.textContaining('Tickets à imprimer'), findsNothing);
    });

    testWidgets('annulation acquittée : le ticket peut sortir', (tester) async {
      receipts.reference = const PaymentReceiptReference(
        number: 'CF-RC-2627-000821',
        status: PaymentReceiptStatus.definitive,
        paymentCancelledAt: 3000,
      );
      await cancel(tester);
      await tester.pump();

      expect(printEnabled(tester), isTrue);
    });
  });

  // D8 : « Argent rendu » dit déjà que de l'argent a changé de main.
  testWidgets('« Argent rendu » coche la case d argent', (tester) async {
    await open(tester);
    await choose(tester, PaymentCorrectionReason.refunded);

    await tester.tap(find.widgetWithText(EteeloButton, 'Annuler le versement'));
    await tester.pump();

    final draft =
        verify(() => correct(captureAny())).captured.single
            as PaymentCorrectionDraft;
    expect(draft.cashMoved, isTrue);
  });

  // FAC-05 : la case dit ce qu'elle fait à la caisse.
  testWidgets('argent rendu : la sortie de caisse d aujourd hui est dite', (
    tester,
  ) async {
    await open(tester);
    expect(
      find.byKey(const ValueKey('payment-correction-cash-effect')),
      findsNothing,
    );

    await choose(tester, PaymentCorrectionReason.refunded);

    expect(
      find.text(
        'Sortie de caisse aujourd\'hui : 150,00 \$, dans la caisse de chaque devise.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('case décochée : la sortie de caisse disparaît', (tester) async {
    await open(tester);
    await choose(tester, PaymentCorrectionReason.refunded);
    final box = find.byKey(const ValueKey('payment-correction-cash-moved'));
    await tester.ensureVisible(box);
    await tester.tap(box);
    await tester.pump();
    expect(
      find.byKey(const ValueKey('payment-correction-cash-effect')),
      findsNothing,
    );
  });

  testWidgets('perçu dans une autre devise : c est lui qui ressort', (
    tester,
  ) async {
    // 150 $ imputés, réglés en francs : la caisse CDF rend 420 000 FC.
    await open(
      tester,
      cashPreview: const PaymentCancelCashPreview(
        refunded: [
          CashEffectLine(CashEffectKind.outToday, Money(42000000, 'CDF')),
        ],
      ),
    );
    await choose(tester, PaymentCorrectionReason.refunded);
    expect(
      find.textContaining('Sortie de caisse aujourd\'hui'),
      findsOneWidget,
    );
    expect(find.textContaining('420'), findsWidgets);
    expect(
      find.textContaining('Sortie de caisse aujourd\'hui : 150'),
      findsNothing,
    );
  });

  testWidgets('argent pas rendu : l entrée défaite ou la journée close', (
    tester,
  ) async {
    await open(
      tester,
      cashPreview: PaymentCancelCashPreview(
        refunded: const [
          CashEffectLine(CashEffectKind.outToday, Money(15000, 'USD')),
        ],
        kept: [
          CashEffectLine(
            CashEffectKind.dayClosed,
            const Money(15000, 'USD'),
            day: DateTime(2026, 11, 28),
          ),
        ],
      ),
    );
    // Case décochée d'office : l'issue « pas rendu » est dite.
    expect(find.textContaining('est déjà close'), findsOneWidget);
    expect(find.textContaining('Sortie de caisse'), findsNothing);
  });

  testWidgets('versement hors espèces : rien ne bouge, case cochée ou non', (
    tester,
  ) async {
    await open(
      tester,
      cashPreview: const PaymentCancelCashPreview(notCash: true),
    );
    expect(find.textContaining('hors espèces'), findsOneWidget);
    await choose(tester, PaymentCorrectionReason.refunded);
    expect(find.textContaining('hors espèces'), findsOneWidget);
  });
}
