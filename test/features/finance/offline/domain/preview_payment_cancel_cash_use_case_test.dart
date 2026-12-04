import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/money/cash_closure_reader.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_cancel_cash_effect.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/preview_payment_cancel_cash_use_case.dart';

class _Repo extends Mock implements PaymentCorrectionRepository {}

class _Closures implements CashClosureReader {
  final Set<String> closed; // 'yyyy-MM-dd|DEVISE'
  _Closures(this.closed);

  /// Une clôture vivante de [currency] à [day] ou après.
  @override
  Future<bool> hasLiveClosureFrom(DateTime day, String currency) async {
    final from =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
    return closed.any((key) {
      final [d, c] = key.split('|');
      return c == currency && d.compareTo(from) >= 0;
    });
  }
}

PaymentCorrectionOrigin _origin(
  List<PaymentCorrectionOriginTender> tenders, {
  bool isCash = true,
}) => PaymentCorrectionOrigin(
  paymentId: 'p',
  studentId: 's',
  paidAt: '2026-11-28T10:00:00Z',
  tenders: tenders,
  isCash: isCash,
);

/// FAC-05 — la règle de `FeeCashLedger.undo`, lue sur la tablette.
void main() {
  PreviewPaymentCancelCashUseCase useCase([Set<String> closed = const {}]) =>
      PreviewPaymentCancelCashUseCase(_Repo(), _Closures(closed));

  const usd = PaymentCorrectionOriginTender(
    amountInCents: 5000,
    currency: 'USD',
    cashDay: '2026-11-28',
    cashDayKnown: true,
  );

  test('argent rendu : une sortie aujourd hui, du perçu, par ligne', () async {
    const cdf = PaymentCorrectionOriginTender(
      amountInCents: 11500000,
      currency: 'CDF',
      cashDay: '2026-11-28',
      cashDayKnown: true,
    );
    final preview = await useCase().preview(_origin([cdf, usd]));
    expect(preview.refunded, const [
      CashEffectLine(CashEffectKind.outToday, Money(11500000, 'CDF')),
      CashEffectLine(CashEffectKind.outToday, Money(5000, 'USD')),
    ]);
  });

  test('pas rendu, journée ouverte : l entrée est défaite', () async {
    final preview = await useCase().preview(_origin([usd]));
    expect(preview.kept, [
      CashEffectLine(
        CashEffectKind.entryUndone,
        const Money(5000, 'USD'),
        day: DateTime(2026, 11, 28),
      ),
    ]);
  });

  test('pas rendu, journée close dans CETTE devise : rien ne bouge', () async {
    final closedUsd = await useCase({'2026-11-28|USD'}).preview(_origin([usd]));
    expect(closedUsd.kept!.single.kind, CashEffectKind.dayClosed);
    final closedCdf = await useCase({'2026-11-28|CDF'}).preview(_origin([usd]));
    expect(closedCdf.kept!.single.kind, CashEffectKind.entryUndone);
  });

  test('pas rendu, entrée dans aucune journée : rien ne bouge', () async {
    const beforeTill = PaymentCorrectionOriginTender(
      amountInCents: 5000,
      currency: 'USD',
      cashDayKnown: true,
    );
    final preview = await useCase().preview(_origin([beforeTill]));
    expect(preview.kept!.single.kind, CashEffectKind.noCashDay);
    // Rendu, il sort quand même aujourd'hui : le tiroir vient de le perdre.
    expect(preview.refunded.single.kind, CashEffectKind.outToday);
  });

  test('journée pas encore dite par le serveur : rien n est affirmé', () async {
    const local = PaymentCorrectionOriginTender(
      amountInCents: 5000,
      currency: 'USD',
    );
    final preview = await useCase().preview(_origin([local]));
    expect(preview.kept, isNull);
    expect(preview.refunded, isNotEmpty);
  });

  test('hors espèces : la caisse n est jamais touchée', () async {
    final preview = await useCase().preview(_origin([usd], isCash: false));
    expect(preview.notCash, isTrue);
    expect(preview.refunded, isEmpty);
  });

  test('sans Trésorerie : l issue « pas rendu » reste inconnue', () async {
    final preview = await PreviewPaymentCancelCashUseCase(
      _Repo(),
      null,
    ).preview(_origin([usd]));
    expect(preview.kept, isNull);
  });

  test(
    'une journée SUIVANTE close : rien ne bouge (règle du serveur)',
    () async {
      final preview = await useCase({'2026-11-29|USD'}).preview(_origin([usd]));
      expect(preview.kept!.single.kind, CashEffectKind.dayClosed);
    },
  );

  test('clôture d une journée ANTÉRIEURE : l entrée est défaite', () async {
    final preview = await useCase({'2026-11-27|USD'}).preview(_origin([usd]));
    expect(preview.kept!.single.kind, CashEffectKind.entryUndone);
  });

  test('entrée après clôture : sa réponse peut être en attente, rien n est '
      'affirmé', () async {
    const late = PaymentCorrectionOriginTender(
      amountInCents: 5000,
      currency: 'USD',
      cashDay: '2026-11-28',
      cashDayKnown: true,
      afterClosure: true,
    );
    final preview = await useCase().preview(_origin([late]));
    expect(preview.kept, isNull);
  });
}
