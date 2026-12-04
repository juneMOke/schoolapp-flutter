import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_cancel_cash_effect.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux phrases de l'effet sur la caisse d'une annulation (audit FAC-05),
/// sous la case « De l'argent a réellement changé de main » : cochée, puis
/// décochée. Une phrase `null` n'est pas affichée.
({String? refunded, String? kept}) paymentCancelCashLabels(
  BuildContext context, {
  required PaymentCancelCashPreview? preview,
  required String fallbackAmountLabel,
}) {
  final l10n = AppLocalizations.of(context)!;
  // Versement illisible : l'ancien affichage, la sortie du jour seulement.
  if (preview == null) {
    return (
      refunded: l10n.paymentCorrectionCashEffectCancel(fallbackAmountLabel),
      kept: null,
    );
  }
  if (preview.notCash) {
    final label = l10n.paymentCorrectionCashEffectNotCash;
    return (refunded: label, kept: label);
  }
  final out = preview.refunded.map((l) => MoneyFormat.format(l.amount));
  final kept = preview.kept;
  return (
    refunded: out.isEmpty
        ? null
        : l10n.paymentCorrectionCashEffectCancel(out.join(' · ')),
    kept: kept == null || kept.isEmpty
        ? null
        : kept.map((line) => _keptLine(context, l10n, line)).join('\n'),
  );
}

String _keptLine(
  BuildContext context,
  AppLocalizations l10n,
  CashEffectLine line,
) {
  final amount = MoneyFormat.format(line.amount);
  final day = line.day == null
      ? ''
      : MaterialLocalizations.of(context).formatShortDate(line.day!);
  return switch (line.kind) {
    CashEffectKind.entryUndone => l10n.paymentCorrectionCashEffectEntryUndone(
      amount,
      day,
    ),
    CashEffectKind.dayClosed => l10n.paymentCorrectionCashEffectDayClosed(
      amount,
      day,
    ),
    CashEffectKind.noCashDay => l10n.paymentCorrectionCashEffectNoCashDay(
      amount,
    ),
    // Une sortie n'est jamais l'issue « pas rendu » ; dite telle quelle.
    CashEffectKind.outToday => l10n.paymentCorrectionCashEffectCancel(amount),
  };
}
