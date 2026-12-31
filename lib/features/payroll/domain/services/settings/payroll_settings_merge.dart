import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';

/// Porter un réglage d'un barème à un autre : ce qu'un autre poste a enregistré
/// sous une saisie en cours, et les valeurs par défaut.
abstract final class PayrollSettingsMerge {
  /// Les intitulés du modèle papier, tels que le serveur les sert à une école
  /// qui n'en a posé aucun (`BulletinDePaieCorps`) : une donnée du bulletin,
  /// pas un libellé de l'écran.
  static const _paperSignatures = (
    beneficiary: 'Le bénéficiaire',
    director: 'Vu et approuvé par le DG',
    cashier: 'Le caissier (la caissière)',
  );

  /// Reporte sur [to] le réglage [field] de [from] : seuls ceux qui ne se
  /// tapent pas passent par ici.
  static PayrollSettings carry(
    String field,
    PayrollSettings from,
    PayrollSettings to,
  ) {
    final p = from.payments;
    PayrollSettings payments(PayrollPaymentSettings next) =>
        to.copyWith(payments: next);
    return switch (field) {
      'absenceDeductionEnabled' => to.copyWith(
        absenceDeductionEnabled: from.absenceDeductionEnabled,
      ),
      'legalDeductionsEnabled' => to.copyWith(
        legalDeductionsEnabled: from.legalDeductionsEnabled,
      ),
      'childcareEnabled' => to.copyWith(
        childcareEnabled: from.childcareEnabled,
      ),
      'salaryAdvancesEnabled' => to.copyWith(
        salaryAdvancesEnabled: from.salaryAdvancesEnabled,
      ),
      'staffLoansEnabled' => to.copyWith(
        staffLoansEnabled: from.staffLoansEnabled,
      ),
      'allowanceEligibleKinds' => to.copyWith(
        allowanceEligibleKinds: from.allowanceEligibleKinds,
      ),
      'payments.defaultRoundingSteps' => payments(
        to.payments.copyWith(defaultRoundingSteps: p.defaultRoundingSteps),
      ),
      'payments.circuitRequired' => payments(
        to.payments.copyWith(circuitRequired: p.circuitRequired),
      ),
      'payments.declarationEnabled' => payments(
        to.payments.copyWith(declarationEnabled: p.declarationEnabled),
      ),
      'payments.declarationProofRequired' => payments(
        to.payments.copyWith(
          declarationProofRequired: p.declarationProofRequired,
        ),
      ),
      'payments.approvalMethods' => payments(
        to.payments.copyWith(approvalMethods: p.approvalMethods),
      ),
      'payments.flagReasons' => payments(
        to.payments.copyWith(flagReasons: p.flagReasons),
      ),
      'payments.arrearsOrder' => payments(
        to.payments.copyWith(arrearsOrder: p.arrearsOrder),
      ),
      'payments.manualArrearNatures' => payments(
        to.payments.copyWith(manualArrearNatures: p.manualArrearNatures),
      ),
      'payments.openingBalanceProofRequired' => payments(
        to.payments.copyWith(
          openingBalanceProofRequired: p.openingBalanceProofRequired,
        ),
      ),
      _ => to,
    };
  }

  /// Les défauts, pour les seules devises que l'école a réglées.
  static PayrollSettings defaultsFor(PayrollSettings settings) {
    const defaults = PayrollSettings.defaults;
    return settings.copyWith(
      monthlyHoursDivisor: defaults.monthlyHoursDivisor,
      overtimeMultiplierPermille: defaults.overtimeMultiplierPermille,
      allowanceEligibleKinds: defaults.allowanceEligibleKinds,
      absenceDeductionEnabled: defaults.absenceDeductionEnabled,
      byCurrency: {
        for (final MapEntry(key: currency, value: rule)
            in settings.byCurrency.entries)
          currency: defaults.byCurrency[currency] ?? rule,
      },
      cnssEmployerPermille: defaults.cnssEmployerPermille,
      inppPermille: defaults.inppPermille,
      onemPermille: defaults.onemPermille,
      advanceMaxPercent: defaults.advanceMaxPercent,
      loanMaxMonths: defaults.loanMaxMonths,
      childcareEnabled: defaults.childcareEnabled,
      legalDeductionsEnabled: defaults.legalDeductionsEnabled,
      salaryAdvancesEnabled: defaults.salaryAdvancesEnabled,
      staffLoansEnabled: defaults.staffLoansEnabled,
      signatures: _paperSignatures,
      payments: settings.payments.copyWith(
        defaultSharePercent: defaults.payments.defaultSharePercent,
        defaultRoundingSteps: {
          ...settings.payments.defaultRoundingSteps,
          ...defaults.payments.defaultRoundingSteps,
        },
        declarationEnabled: false,
        declarationLimits: const {},
        declarationProofRequired: false,
        circuitRequired: false,
        arrearsOrder: defaults.payments.arrearsOrder,
        manualArrearNatures: defaults.payments.manualArrearNatures,
        manualArrearMaxMonths: defaults.payments.manualArrearMaxMonths,
        manualArrearDeclarationLimits: const {},
        openingBalanceProofRequired: false,
        payslipPlace: () => null,
      ),
    );
  }
}
