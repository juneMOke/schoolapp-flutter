import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/pages/cashier_collect_page.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_target.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import '../account/cashier_account_harness.dart';
import 'cashier_collect_harness.dart';

const _grace = PaymentCorrectionTarget(
  studentId: 's2',
  lastName: 'Ilunga',
  surname: 'Mbuyi',
  firstName: 'Grâce',
);

void main() {
  late CollectHarness h;

  setUp(() {
    h = CollectHarness();
    h.repository.answer = Right(josuePaid100());
  });
  tearDown(() => h.dispose());

  Future<CashierCollectCubit> open([
    CollectReplacing preset = correcting,
  ]) async {
    final cubit = getIt<CashierCollectCubit>();
    addTearDown(cubit.close);
    await cubit.load('s1', 'ay', preset);
    return cubit;
  }

  CollectLine tuition(CashierCollectCubit c) =>
      c.state.lines.firstWhere((l) => l.key == 'sco');

  group('ouverture sur le versement à corriger', () {
    test(
      'ses tranches se rouvrent, son frais est coché à son montant',
      () async {
        final c = await open();
        expect(tuition(c).remainingCents, 24000);
        expect(tuition(c).checked, isTrue);
        expect(tuition(c).typedCents, 10000);
        expect(c.state.lines.where((l) => l.checked), hasLength(1));
        expect(c.state.payer?.firstName, 'Sarah');
      },
    );

    test('rien de changé : retenu, et rien à perdre en sortant', () async {
      final c = await open();
      expect(c.state.block, CollectBlock.unchanged);
      expect(c.state.started, isFalse);
      c.type('sco', 8000);
      expect(c.state.block, isNull);
      expect(c.state.started, isTrue);
    });

    test('changer la devise ou le payeur suffit', () async {
      final c = await open();
      c.payIn('sco', 'CDF');
      expect(c.state.block, isNull);
      c.payIn('sco', 'USD');
      expect(c.state.block, CollectBlock.unchanged);
      c.setPayer(null);
      expect(c.state.block, isNull);
    });

    test('un versement converti se rouvre dans sa devise de caisse', () async {
      h.origin = Right(
        PaymentCorrectionOrigin(
          paymentId: 'p-orig',
          studentId: 's1',
          paidAt: origin100.paidAt,
          allocations: origin100.allocations,
          tenderCurrencyByChargeCurrency: const {'USD': 'CDF'},
          tenders: const [
            PaymentCorrectionOriginTender(
              amountInCents: 28500000,
              currency: 'CDF',
            ),
          ],
        ),
      );
      final c = await open();
      expect(tuition(c).payIn, 'CDF');
      expect(c.state.plan.toReceive.amountIn('CDF')?.amountInCents, 28500000);
      expect(c.state.block, CollectBlock.unchanged);
    });

    test(
      'introuvable ou hors espèces : la correction ne s ouvre pas',
      () async {
        h.origin = const Left(NotFoundFailure('x'));
        expect((await open()).state.status, CashierCollectStatus.failure);
        h.origin = Right(
          PaymentCorrectionOrigin(
            paymentId: 'p-orig',
            studentId: 's1',
            paidAt: origin100.paidAt,
            isCash: false,
          ),
        );
        expect((await open()).state.status, CashierCollectStatus.failure);
      },
    );
  });

  test('confirmer remplace en un geste, sans second encaissement', () async {
    final c = await open();
    c.type('sco', 8000);
    await c.submit();
    expect(c.state.submit, CollectSubmit.done);
    expect(h.recorder.replaced.single.correction.origin.paymentId, 'p-orig');
    expect(h.recorder.replaced.single.studentId, 's1');
  });

  test('un reste qui bouge pendant la saisie retient l écriture', () async {
    final c = await open();
    c.type('sco', 8000);
    // Un autre poste a soldé la scolarité entre-temps.
    h.repository.answer = Right(josue(settled: true));
    await c.submit();
    expect(c.state.submit, CollectSubmit.failed);
    expect(h.recorder.replaced, isEmpty);
  });

  group('mauvais élève', () {
    const wrong = CollectReplacing(
      paymentId: 'p-orig',
      reason: PaymentCorrectionReason.wrongStudent,
    );

    test('le bon se choisit d abord ; le versement passe chez lui', () async {
      final c = await open(wrong);
      expect(c.state.block, CollectBlock.chooseStudent);
      h.repository.answer = Right(josue());
      await c.moveTo(_grace);
      expect(c.state.block, isNull);
      expect(tuition(c).typedCents, 10000);
      expect(c.state.payer?.firstName, 'Sarah');
      await c.submit();
      expect(h.recorder.replaced.single.studentId, 's2');
    });

    test('rétablir revient au compte d origine, rouvert', () async {
      final c = await open(wrong);
      await c.moveTo(_grace);
      await c.moveTo(null);
      expect(tuition(c).remainingCents, 24000);
      expect(c.state.block, CollectBlock.chooseStudent);
    });

    test('son compte ne se lit pas : on reste où l on était', () async {
      final c = await open(wrong);
      h.repository.answer = const Left(StorageFailure('x'));
      await c.moveTo(_grace);
      expect(c.state.correction?.target, isNull);
      expect(c.state.submit, CollectSubmit.failed);
    });
  });

  test('l adresse porte le versement, l année et le motif', () {
    final uri = Uri.parse(
      AppRoutesNames.cashierCorrectPath(
        's1',
        paymentId: 'p-orig',
        academicYearId: 'ay',
        reasonCode: 'OTHER',
        detail: 'deux & trois',
      ),
    );
    final preset =
        CashierCollectPage.presetOf(uri.queryParameters) as CollectReplacing;
    expect(preset.paymentId, 'p-orig');
    expect(preset.reason, PaymentCorrectionReason.other);
    expect(preset.detail, 'deux & trois');
    expect(uri.queryParameters[AppRoutesNames.collectYearParam], 'ay');
  });

  testWidgets('la page : origine, confirmation, « Versement corrigé »', (
    t,
  ) async {
    await h.pump(t, window: const Size(1280, 1600), preset: correcting);
    expect(find.text("Versement d'origine · sera annulé"), findsOneWidget);
    expect(find.text('Argent donné'), findsNothing);
    expect(find.textContaining('Modifiez au moins un élément'), findsOneWidget);
    await t.tap(find.textContaining('Tout : 240').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Annuler et remplacer'));
    await t.pumpAndSettle();
    expect(
      find.text(
        "Le versement d'origine sera annulé, et celui-ci le remplacera.",
      ),
      findsOneWidget,
    );
    expect(h.recorder.replaced, isEmpty);
    await t.tap(find.text('Annuler et remplacer').last);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(h.recorder.replaced, hasLength(1));
    expect(find.text('Versement corrigé'), findsOneWidget);
    expect(find.text('Paiement encaissé'), findsNothing);
  });

  testWidgets('sortir sans rien changer ne demande rien', (t) async {
    await h.pump(t, window: const Size(1280, 1600), preset: correcting);
    await t.tap(find.byTooltip('Fermer la correction'));
    await t.pumpAndSettle();
    expect(find.text('compte'), findsOneWidget);
    expect(h.recorder.replaced, isEmpty);
  });

  for (final (size, scale) in [
    (const Size(360, 740), 1.0),
    (const Size(360, 740), 1.3),
    (const Size(600, 960), 1.0),
    (const Size(960, 600), 1.0),
    (const Size(800, 1280), 1.3),
    (const Size(1280, 800), 1.0),
    (const Size(1440, 900), 1.0),
    (const Size(1920, 1080), 1.0),
  ]) {
    testWidgets('formats : $size ×$scale, mauvais élève', (t) async {
      await h.pump(
        t,
        window: size,
        textScale: scale,
        preset: const CollectReplacing(
          paymentId: 'p-orig',
          reason: PaymentCorrectionReason.wrongStudent,
        ),
      );
      await t.ensureVisible(find.byType(TextField).first);
      await t.enterText(find.byType(TextField).first, 'ilu');
      await t.pumpAndSettle();
      expect(find.text('ILUNGA MBUYI Grâce'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
