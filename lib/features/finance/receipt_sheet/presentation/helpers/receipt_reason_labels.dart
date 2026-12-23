import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés de la liste unique de motifs (R10, contrat §3.4).
String receiptReasonLabel(
  PaymentCorrectionReason reason,
  AppLocalizations l10n,
) => switch (reason) {
  PaymentCorrectionReason.wrongAmount => l10n.finDashReasonWrongAmount,
  PaymentCorrectionReason.wrongStudent => l10n.finDashReasonWrongStudent,
  PaymentCorrectionReason.wrongAllocation => l10n.finDashReasonWrongAllocation,
  PaymentCorrectionReason.wrongCurrency => l10n.finDashReasonWrongCurrency,
  PaymentCorrectionReason.duplicate => l10n.finDashReasonDuplicate,
  PaymentCorrectionReason.other => l10n.finDashReasonOther,
  // Motifs hérités, plus proposés mais lisibles sur un reçu ancien.
  PaymentCorrectionReason.refunded => l10n.paymentCorrectionReasonRefunded,
  PaymentCorrectionReason.wrongDevice =>
    l10n.paymentCorrectionReasonWrongDevice,
};

/// Le motif d'une annulation lue sur le fil : son libellé s'il est connu,
/// sinon le texte du serveur.
String? receiptReasonText(String? code, String? text, AppLocalizations l10n) {
  final reason = PaymentCorrectionReason.fromCode(code ?? '');
  final detail = text?.trim();
  if (reason == null) return detail == null || detail.isEmpty ? null : detail;
  final label = receiptReasonLabel(reason, l10n);
  return detail == null || detail.isEmpty || detail == label
      ? label
      : '$label — $detail';
}
