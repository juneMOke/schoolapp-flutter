import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un nom servi en une chaîne : « NOM POST-NOM » puis « Prénom ».
typedef PayrollNameParts = ({String family, String given});

/// Les mots et les teintes du tableau de bord de la paie.
abstract final class PayrollDashboardLabels {
  static String minus(int cents, String currency) => cents == 0
      ? PayrollLabels.money(0, currency)
      : '− ${PayrollLabels.money(cents, currency)}';

  /// « Septembre 2026 ».
  static String monthTitle(BuildContext context, String month) {
    final text = PayrollLabels.month(context, month);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  /// « Sept. » : le mois d'une colonne.
  static String monthShort(AppLocalizations l10n, String month) {
    final text = PayrollLabels.monthShort(l10n, month);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  /// Des montants par devise, jamais additionnés entre eux.
  static String sums(Iterable<(int, String)> amounts) =>
      PayrollLabels.perCurrency(amounts).join(' · ');

  static PayrollNameParts name(String fullName) {
    final words = fullName.trim().split(RegExp(r'\s+'));
    var count = 0;
    while (count < words.length && words[count] == words[count].toUpperCase()) {
      count++;
    }
    if (count == 0) count = 1;
    return (
      family: words.take(count).join(' '),
      given: words.skip(count).join(' '),
    );
  }

  static String step(AppLocalizations l10n, PayrollCircuitStep step) =>
      switch (step) {
        PayrollCircuitStep.attendance => l10n.payrollTbStepAttendance,
        PayrollCircuitStep.prepared => l10n.payrollTbStepPrepared,
        PayrollCircuitStep.validated => l10n.payrollTbStepValidated,
        PayrollCircuitStep.paid => l10n.payrollTbStepPaid,
      };

  static IconData stepIcon(PayrollCircuitStep step) => switch (step) {
    PayrollCircuitStep.attendance => Icons.event_available_outlined,
    PayrollCircuitStep.prepared => Icons.edit_outlined,
    PayrollCircuitStep.validated => Icons.lock_outline_rounded,
    PayrollCircuitStep.paid => Icons.payments_outlined,
  };

  static String part(AppLocalizations l10n, PayrollCostPart part) =>
      switch (part) {
        PayrollCostPart.net => l10n.payrollTbPartNet,
        PayrollCostPart.absence => l10n.payrollTbPartAbsence,
        PayrollCostPart.advances => l10n.payrollTbPartAdvances,
        PayrollCostPart.legal => l10n.payrollTbPartLegal,
        PayrollCostPart.childcare => l10n.payrollTbPartChildcare,
        PayrollCostPart.custom => l10n.payrollTbPartCustom,
      };

  static String nature(AppLocalizations l10n, ManualArrearNature nature) =>
      switch (nature) {
        ManualArrearNature.openingBalance => l10n.payrollTbNatureOpening,
        ManualArrearNature.regularization => l10n.payrollTbNatureRegularization,
        _ => l10n.payrollTbNatureOther,
      };

  static ({String label, IconData icon, Color ink, Color soft}) status(
    AppLocalizations l10n,
    PayrollDashboardRow row,
  ) {
    // Un agent à 0 n'attend rien, dès le brouillon (contrat §12).
    if (row.netInCents == 0 &&
        row.remainingInCents == 0 &&
        row.receivedInCents == 0) {
      return (
        label: l10n.payrollTbStatusNothing,
        icon: Icons.remove_rounded,
        ink: AppColors.gestureNeutral,
        soft: AppColors.gestureNeutralSoft,
      );
    }
    return switch (row.status) {
      PayrollDashboardStatus.toDisburse => (
        label: l10n.payrollDashStatusToDisburse,
        icon: Icons.schedule_rounded,
        ink: AppColors.presenceMarkLateInk,
        soft: AppColors.gestureWarnSoft,
      ),
      PayrollDashboardStatus.settled => (
        label: l10n.payrollTbStatusPaid,
        icon: Icons.check_circle_outline_rounded,
        ink: AppColors.gestureOk,
        soft: AppColors.gestureOkSoft,
      ),
      PayrollDashboardStatus.partial => (
        label: l10n.payrollDashStatusPartial,
        icon: Icons.schedule_rounded,
        ink: AppColors.presenceMarkLateInk,
        soft: AppColors.gestureWarnSoft,
      ),
      PayrollDashboardStatus.due => (
        label: l10n.payrollTbStatusUnpaid,
        icon: Icons.error_outline_rounded,
        ink: AppColors.presenceMarkAbsentInk,
        soft: AppColors.gestureDangerSoft,
      ),
    };
  }
}
