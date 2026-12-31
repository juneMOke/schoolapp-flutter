import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bulletin d'un agent, préparé pour WhatsApp : la personne relit et
/// envoie elle-même.
abstract final class PayrollWhatsappMessage {
  /// Le numéro d'un agent : celui du profil de paie, sinon celui de sa fiche ;
  /// `null` s'il n'est pas complet.
  static String? phoneOf(PayrollSnapshot? snapshot, String staffMemberId) {
    final phone =
        snapshot?.profiles[staffMemberId]?.payoutPhone ??
        snapshot?.member(staffMemberId)?.phoneNumber;
    return phone == null || !PhoneNumberFormat.isValid(phone) ? null : phone;
  }

  static Uri uri({required String phone, required String text}) => Uri.https(
    AppConstants.whatsappHost,
    '/${PhoneNumberFormat.canonicalE164(phone).replaceAll('+', '')}',
    {'text': text},
  );

  /// Le brut, les retenues non nulles et leur total, l'assiduité, le net, ce
  /// qui est perçu et ce qui reste.
  static String of(
    AppLocalizations l10n, {
    required PayrollLine line,
    required PayrollSettlement settlement,
    required String name,
    required String month,
    required String school,
  }) {
    String money(int cents) => PayrollLabels.money(cents, line.currency);
    final d = line.deductions;
    final withheld = [
      if (d.iprInCents + d.cnssInCents > 0)
        '${l10n.payrollPayslipIprCnss} ${money(d.iprInCents + d.cnssInCents)}',
      if (d.absenceInCents > 0)
        '${l10n.payrollPayslipAbsence} ${money(d.absenceInCents)}',
      if (line.advanceInCents > 0)
        '${l10n.payrollPayslipSalaryAdvance} ${money(line.advanceInCents)}',
      if (d.childcareInCents > 0)
        '${l10n.payrollPayslipChildcare} ${money(d.childcareInCents)}',
      for (final custom in d.custom)
        if (custom.takenInCents > 0)
          '${custom.label} ${money(custom.takenInCents)}',
    ];
    final days = PayrollLabels.attendanceDays(l10n, d);
    return l10n.payrollPayslipWhatsappMessageV2(
      name,
      month,
      school,
      money(line.grossInCents),
      withheld.isEmpty ? '—' : withheld.join(', '),
      money(d.totalInCents + line.advanceInCents),
      days == null ? '—' : '${days.label} ${days.value}',
      money(line.netInCents),
      money(settlement.paidInCents),
      money(settlement.remainingInCents),
    );
  }
}
