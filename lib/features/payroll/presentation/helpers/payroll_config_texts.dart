import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_chart_tones.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_field.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'habillage d'une rubrique : son nom au menu, son icône, sa couleur.
typedef PayrollSectionLook = ({
  String menu,
  String title,
  String subtitle,
  IconData icon,
  Color tone,
  bool isNew,
});

/// Les mots de la Configuration : rubriques, noms des réglages et valeurs,
/// partagés par le récapitulatif et l'historique.
abstract final class PayrollConfigTexts {
  static PayrollSectionLook section(
    AppLocalizations l10n,
    PayrollSettingsSection section,
  ) => switch (section) {
    PayrollSettingsSection.attendance => (
      menu: l10n.payrollCfgMenuAttendance,
      title: l10n.payrollCfgAttendanceTitle,
      subtitle: l10n.payrollCfgAttendanceSub,
      icon: Icons.event_available_outlined,
      tone: AppColors.bleuArdoise,
      isNew: false,
    ),
    PayrollSettingsSection.ipr => (
      menu: l10n.payrollCfgTileIpr,
      title: l10n.payrollCfgIprTitle,
      subtitle: l10n.payrollCfgIprSub,
      icon: Icons.account_balance_outlined,
      tone: PayrollChartTones.legalPart,
      isNew: false,
    ),
    PayrollSettingsSection.cnss => (
      menu: l10n.payrollCfgMenuCnss,
      title: l10n.payrollCfgCnssTitle,
      subtitle: l10n.payrollCfgCnssSub,
      icon: Icons.verified_user_outlined,
      tone: AppColors.info,
      isNew: false,
    ),
    PayrollSettingsSection.internal => (
      menu: l10n.payrollCfgMenuInternal,
      title: l10n.payrollCfgInternalTitle,
      subtitle: l10n.payrollCfgInternalSub,
      icon: Icons.people_outline_rounded,
      tone: AppColors.terreCuite,
      isNew: false,
    ),
    PayrollSettingsSection.payments => (
      menu: l10n.payrollCfgTilePayments,
      title: l10n.payrollCfgTilePayments,
      subtitle: l10n.payrollCfgPaymentsSub,
      icon: Icons.payments_outlined,
      tone: AppColors.gestureOk,
      isNew: true,
    ),
    PayrollSettingsSection.arrears => (
      menu: l10n.payrollCfgTileArrears,
      title: l10n.payrollCfgTileArrears,
      subtitle: l10n.payrollCfgArrearsSub,
      icon: Icons.history_rounded,
      tone: AppColors.academicsExamen,
      isNew: true,
    ),
    PayrollSettingsSection.advances => (
      menu: l10n.payrollCfgMenuAdvances,
      title: l10n.payrollCfgMenuAdvances,
      subtitle: l10n.payrollCfgAdvancesSub,
      icon: Icons.volunteer_activism_outlined,
      tone: AppColors.gestureWarn,
      isNew: false,
    ),
    PayrollSettingsSection.payslip => (
      menu: l10n.payrollCfgMenuPayslip,
      title: l10n.payrollCfgPayslipTitle,
      subtitle: l10n.payrollCfgPayslipSub,
      icon: Icons.description_outlined,
      tone: AppColors.bleuArdoise,
      isNew: false,
    ),
    PayrollSettingsSection.history => (
      menu: l10n.payrollCfgMenuHistory,
      title: l10n.payrollCfgMenuHistory,
      subtitle: l10n.payrollCfgHistorySub,
      icon: Icons.schedule_rounded,
      tone: AppColors.textSecondary,
      isNew: true,
    ),
  };

  /// Le nom d'un réglage, depuis son nom sur le fil.
  static String field(AppLocalizations l10n, String field) {
    final parts = field.split('.');
    if (parts.length == 3 && parts.first == 'currencyRules') {
      final label = switch (parts.last) {
        'iprFlatInCents' => l10n.payrollCfgIprFlatName,
        'cnssPermille' => l10n.payrollCfgCnssEmployee,
        'childAllowanceInCents' => l10n.payrollCfgAllowance,
        'defaultOvertimeRateInCents' => l10n.payrollCfgRate,
        'overtimeRateStepInCents' => l10n.payrollCfgStep,
        _ => l10n.payrollCfgOtherField,
      };
      return l10n.payrollCfgInCurrency(label, MoneyFormat.symbolOf(parts[1]));
    }
    return switch (field) {
      'monthlyHoursDivisor' => l10n.payrollCfgMonthHours,
      'overtimeMultiplierPermille' => l10n.payrollCfgOvertime,
      'absenceDeductionEnabled' => l10n.payrollCfgAbsence,
      'allowanceEligibleKinds' => l10n.payrollCfgKinds,
      'legalDeductionsEnabled' => l10n.payrollCfgLegal,
      'salaryAdvancesEnabled' => l10n.payrollCfgAdvancesToggle,
      'staffLoansEnabled' => l10n.payrollCfgLoansToggle,
      'cnssEmployerPermille' => l10n.payrollCfgCnssEmployer,
      'inppPermille' => l10n.payrollCfgInpp,
      'onemPermille' => l10n.payrollCfgOnem,
      'advanceMaxPercent' => l10n.payrollCfgAdvanceMax,
      'loanMaxMonths' => l10n.payrollCfgLoanMonths,
      'childcareEnabled' => l10n.payrollCfgChildcare,
      'signatureBeneficiaryLabel' => l10n.payrollCfgSignature(1),
      'signatureDirectorLabel' => l10n.payrollCfgSignature(2),
      'signatureCashierLabel' => l10n.payrollCfgSignature(3),
      'payments.defaultSharePercent' => l10n.payrollCfgShare,
      'payments.defaultRoundingSteps' => l10n.payrollCfgRounding,
      'payments.circuitRequired' => l10n.payrollCfgCircuit,
      'payments.declarationEnabled' => l10n.payrollCfgDeclaration,
      'payments.declarationLimits' => l10n.payrollCfgLimit,
      'payments.declarationProofRequired' => l10n.payrollCfgProof,
      'payments.approvalMethods' => l10n.payrollCfgMethods,
      'payments.flagReasons' => l10n.payrollCfgReasons,
      'payments.arrearsOrder' => l10n.payrollCfgOrder,
      'payments.manualArrearNatures' => l10n.payrollCfgNatures,
      'payments.manualArrearMaxMonths' => l10n.payrollCfgMaxMonths,
      'payments.manualArrearDeclarationLimits' => l10n.payrollCfgArrearLimit,
      'payments.openingBalanceProofRequired' => l10n.payrollCfgOpeningProof,
      'payments.payslipPlace' => l10n.payrollCfgPlace,
      // Un réglage qu'un serveur plus récent connaît et pas cette version.
      _ => l10n.payrollCfgOtherField,
    };
  }

  /// Une valeur telle que le serveur la sert, écrite pour être lue.
  static String value(AppLocalizations l10n, String field, Object? value) {
    if (value == null) {
      return field.endsWith('Limits')
          ? l10n.payrollCfgValueNoLimit
          : l10n.payrollCfgValueNone;
    }
    return switch (value) {
      bool() => value ? l10n.payrollCfgValueOn : l10n.payrollCfgValueOff,
      num() => _number(l10n, field, value.toInt()),
      String() => _word(l10n, field, value),
      List() => _list(l10n, field, value),
      _ => l10n.payrollCfgValueNone,
    };
  }

  static String _number(AppLocalizations l10n, String field, int value) {
    final parts = field.split('.');
    if (field.endsWith('InCents') && parts.length == 3) {
      return PayrollLabels.money(value, parts[1]);
    }
    if (field == 'overtimeMultiplierPermille') {
      return '× ${PayrollConfigNumber.decimal(value, 1000)}';
    }
    if (field.endsWith('Permille')) {
      return '${PayrollConfigNumber.decimal(value, 10)} %';
    }
    if (field.endsWith('Percent')) return '$value %';
    if (field.endsWith('Months')) return '$value ${l10n.payrollCfgUnitMonths}';
    if (field == 'monthlyHoursDivisor') {
      return '$value ${l10n.payrollCfgUnitHours}';
    }
    return '$value';
  }

  static String _word(AppLocalizations l10n, String field, String value) {
    if (field == 'payments.arrearsOrder') {
      for (final order in PayrollArrearsOrder.values) {
        if (order.wire == value) return PayrollConfigTexts.order(l10n, order);
      }
    }
    if (field == 'payments.manualArrearNatures') {
      for (final nature in ManualArrearNature.selectable) {
        if (nature.wire == value) {
          return PayrollDashboardLabels.nature(l10n, nature);
        }
      }
    }
    if (field == 'allowanceEligibleKinds') {
      for (final kind in StaffContractKind.values) {
        if (kind.wire == value) return StaffLabels.contract(l10n, kind);
      }
    }
    return value.trim().isEmpty ? l10n.payrollCfgValueNone : value;
  }

  static String _list(AppLocalizations l10n, String field, List<dynamic> list) {
    final words = [
      for (final item in list)
        switch (item) {
          {'archived': true} => null,
          {'label': final String label} => label,
          {
            'currency': final String currency,
            'limitInCents': final num cents,
          } =>
            PayrollLabels.money(cents.toInt(), currency),
          {'currency': final String currency, 'stepInCents': final num cents} =>
            step(l10n, currency, cents.toInt()),
          final String word => _word(l10n, field, word),
          _ => null,
        },
    ].nonNulls.toList();
    if (words.isNotEmpty) return words.join(' · ');
    return field.endsWith('Limits')
        ? l10n.payrollCfgValueNoLimit
        : l10n.payrollCfgValueNone;
  }

  /// « 29 août 2026 » : l'année compte, un barème dure.
  static String day(BuildContext context, DateTime at) =>
      MaterialLocalizations.of(context).formatShortDate(at.toLocal());

  /// « 29 août 2026 à 16:40 ».
  static String moment(BuildContext context, String iso) {
    final at = DateTime.tryParse(iso);
    if (at == null) return iso;
    return AppLocalizations.of(context)!.payrollTbMoment(
      day(context, at),
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(at.toLocal()),
        alwaysUse24HourFormat: true,
      ),
    );
  }

  static String order(AppLocalizations l10n, PayrollArrearsOrder order) =>
      order == PayrollArrearsOrder.priorityFirst
      ? l10n.payrollCfgOrderPriority
      : l10n.payrollCfgOrderOldest;

  /// Un pas d'arrondi : « Au centime », « 5 $ », « 500 FC ».
  static String step(AppLocalizations l10n, String currency, int cents) =>
      cents <= 1
      ? l10n.payrollCfgToCent
      : MoneyFormat.compact(Money(cents, currency));

  /// Les champs d'un écart, à la suite.
  static String fields(
    AppLocalizations l10n,
    Iterable<PayrollSettingChange> changes,
  ) => {for (final change in changes) field(l10n, change.field)}.join(', ');
}
