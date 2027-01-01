import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_advance_request.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_math.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'écran Avances & prêts dit d'une demande ou d'une avance.
abstract final class PayrollAdvanceTexts {
  /// « Avance » ou « Prêt 3 mois ».
  static String kind(AppLocalizations l10n, int installments) =>
      installments > 1
      ? l10n.payrollLoansKindLoan(installments)
      : l10n.payrollLoansKindAdvance;

  /// « en une fois » ou « 3 × 60,00 $ ».
  static String schedule(
    AppLocalizations l10n,
    Money amount,
    int installments,
  ) => installments > 1
      ? l10n.payrollLoansSplit(
          installments,
          PayrollLabels.money(
            PayrollMath.floorDiv(amount.amountInCents, installments),
            amount.currency,
          ),
        )
      : l10n.payrollLoansOnce;

  /// Le motif d'une demande : son mot s'il y en a un, sinon la liste.
  static String? reasonOf(AppLocalizations l10n, PayrollAdvanceRequest r) {
    final detail = r.block.reasonDetail?.trim() ?? '';
    if (detail.isNotEmpty) return detail;
    for (final reason in SalaryAdvanceReason.values) {
      if (reason.wire == r.block.reason) {
        return PayrollLabels.reason(l10n, reason);
      }
    }
    return null;
  }
}
