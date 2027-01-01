import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cellules d'argent d'un agent : prévues, retenues et à payer viennent du
/// calcul de la paie, tels quels.
abstract final class RecapMoneyCells {
  static bool deducted(HrAttendanceRecapRow row) =>
      (row.pay?.absenceDeductionInCents ?? 0) > 0;

  static Widget planned(AppLocalizations l10n, HrAttendanceRecapRow row) {
    final pay = row.pay;
    if (pay == null) return _none(l10n);
    final rate = pay.hourlyRateInCents;
    return _pair(
      RecapText.money(pay.grossInCents, pay.currency),
      rate == null
          ? null
          : l10n.hrPresenceRecapHourlyRate(
              PresenceLabels.hours(l10n, row.workedMinutes),
              RecapText.money(rate, pay.currency),
            ),
      AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
    );
  }

  static Widget deduction(
    AppLocalizations l10n,
    HrAttendanceRecapRow row, {
    required bool enabled,
  }) {
    final pay = row.pay;
    if (pay == null) return _none(l10n);
    if (pay.isHourly) return _note(l10n.hrPresRecapPaidHourly);
    if (!enabled) return _note(l10n.hrPresRecapNoDeduction);
    if (!deducted(row)) return _none(l10n);
    final daily = pay.dailyRateInCents;
    return _pair(
      RecapText.minus(pay.absenceDeductionInCents!, pay.currency),
      daily == null
          ? null
          : l10n.hrPresenceRecapDeductionDays(
              row.unjustifiedAbsences,
              RecapText.money(daily, pay.currency),
            ),
      AppTypography.labelLarge.copyWith(
        color: AppColors.presenceMarkAbsentInk,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  static Widget toPay(AppLocalizations l10n, HrAttendanceRecapRow row) {
    final pay = row.pay;
    if (pay == null) return _none(l10n);
    return Text(
      RecapText.money(pay.grossAfterAbsenceInCents, pay.currency),
      textAlign: TextAlign.end,
      style: AppTypography.titleSmall.copyWith(
        color: deducted(row)
            ? AppColors.financeInk
            : AppColors.presenceMarkPresentInk,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  /// Sans l'argent du mois : les heures d'un vacataire, et leur montant si le
  /// serveur le donne (un serveur d'avant la paie au mois M).
  static Widget hours(AppLocalizations l10n, HrAttendanceRecapRow row) {
    if (!row.agent.isHourly) return _none(l10n);
    final amount = row.amount;
    return _pair(
      PresenceLabels.hours(l10n, row.workedMinutes),
      amount == null
          ? null
          : RecapText.money(amount.amountInCents, amount.currency),
      AppTypography.labelLarge.copyWith(color: AppColors.financeInk),
    );
  }

  static Widget _pair(String value, String? detail, TextStyle style) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(value, textAlign: TextAlign.end, style: style),
      if (detail != null) _note(detail),
    ],
  );

  static Widget _none(AppLocalizations l10n) => _note(l10n.hrPresenceNoValue);

  static Widget _note(String text) => Text(
    text,
    textAlign: TextAlign.end,
    style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
  );
}
