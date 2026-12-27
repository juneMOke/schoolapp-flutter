import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Salaires prévus − Retenues = À payer », une équation **par devise** :
/// jamais deux devises additionnées ni converties. Les trois montants sont
/// ceux du calcul de la paie, aucun n'est refait ici.
class RecapEquation extends StatelessWidget {
  final HrAttendanceRecap recap;
  final bool narrow;

  const RecapEquation({super.key, required this.recap, required this.narrow});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      for (final (index, amount)
          in (recap.totals.amounts ?? const <HrAttendanceRecapAmount>[])
              .indexed)
        _Line(
          key: ValueKey(amount.currency),
          recap: recap,
          amount: amount,
          narrow: narrow,
          // Un seul taux pour le mois : pas une fois par devise.
          showRate: index == 0,
        ),
    ],
  );
}

class _Line extends StatelessWidget {
  final HrAttendanceRecap recap;
  final HrAttendanceRecapAmount amount;
  final bool narrow;
  final bool showRate;

  const _Line({
    super.key,
    required this.recap,
    required this.amount,
    required this.narrow,
    required this.showRate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rate = recap.totals.presenceRatePct;
    final planned = RecapTile(
      label: l10n.hrPresRecapPlanned,
      hint: l10n.hrPresRecapPlannedHint,
      narrow: narrow,
      child: _figure(amount.grossInCents, narrow: narrow),
    );
    final deducted = RecapTile(
      label: narrow
          ? l10n.hrPresRecapDeductionsShort
          : l10n.hrPresRecapDeductions,
      hint: _deductionHint(l10n),
      narrow: narrow,
      child: _figure(
        amount.absenceDeductionInCents,
        minus: true,
        narrow: narrow,
      ),
    );
    final toPay = RecapTile(
      label: l10n.hrPresRecapToPay,
      hint: !showRate
          ? null
          : rate == null
          ? l10n.hrPresRecapRateNone
          : l10n.hrPresRecapRate(rate),
      strong: true,
      narrow: narrow,
      child: _figure(amount.grossAfterAbsenceInCents, big: true),
    );
    final money = RecapText.money;
    return Semantics(
      container: true,
      label: l10n.hrPresRecapEquationA11y(
        money(amount.grossInCents, amount.currency),
        money(amount.absenceDeductionInCents, amount.currency),
        money(amount.grossAfterAbsenceInCents, amount.currency),
      ),
      excludeSemantics: true,
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                toPay,
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.sm,
                    children: [
                      Expanded(child: planned),
                      Expanded(child: deducted),
                    ],
                  ),
                ),
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: planned),
                  const _Sign('−'),
                  Expanded(child: deducted),
                  const _Sign('='),
                  Expanded(child: toPay),
                ],
              ),
            ),
    );
  }

  /// Combien d'agents payés dans cette devise sont retenus, et pour combien de
  /// jours.
  String _deductionHint(AppLocalizations l10n) {
    if (!recap.absenceDeductionEnabled) return l10n.hrPresRecapDeductionsOff;
    final rows = recap.staff.where(
      (row) =>
          row.pay?.currency == amount.currency && row.unjustifiedAbsences > 0,
    );
    if (rows.isEmpty) return l10n.hrPresRecapDeductionsNone;
    final kept = rows.where((r) => (r.pay!.absenceDeductionInCents ?? 0) > 0);
    // Des absences, mais de vacataires à l'heure : rien ne se retient.
    if (kept.isEmpty) return l10n.hrPresRecapDeductionsHourly;
    return l10n.hrPresRecapDeductionsHint(
      kept.length,
      kept.fold(0, (sum, row) => sum + row.unjustifiedAbsences),
    );
  }

  Widget _figure(
    int cents, {
    bool minus = false,
    bool big = false,
    bool narrow = false,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: EtCountUp(
      value: cents,
      duration: AppDimensions.hrPresRecapCount,
      format: (value) => minus
          ? RecapText.minus(value.toInt(), amount.currency)
          : RecapText.money(value.toInt(), amount.currency),
      style: AppTypography.titleLarge.copyWith(
        fontSize: big
            ? AppDimensions.hrPresRecapFigureBig
            : narrow
            ? AppDimensions.hrPresRecapFigurePhone
            : AppDimensions.hrPresRecapFigure,
        fontWeight: FontWeight.w700,
        color: minus && cents > 0
            ? AppColors.resultsBannerDanger
            : AppColors.kubaBannerOn,
      ),
    ),
  );
}

/// Une tuile du bandeau : intitulé en capitales, chiffre, précision.
class RecapTile extends StatelessWidget {
  final String label;
  final String? hint;
  final Widget child;

  /// Le résultat : fond plus clair, bord or.
  final bool strong;
  final bool narrow;

  const RecapTile({
    super.key,
    required this.label,
    required this.child,
    this.hint,
    this.strong = false,
    this.narrow = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: narrow ? AppSpacing.md : AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    decoration: BoxDecoration(
      color: strong ? AppColors.kubaBannerTileHover : AppColors.kubaBannerTile,
      borderRadius: AppRadius.brLg,
      border: Border.all(
        color: strong ? AppColors.orDoux : AppColors.calendarBannerTileBorder,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.kubaBannerOnMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: AppDimensions.enrollmentBannerOvertitleSpacing / 2,
          ),
        ),
        child,
        if (hint case final text?)
          Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
      ],
    ),
  );
}

class _Sign extends StatelessWidget {
  final String sign;

  const _Sign(this.sign);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppDimensions.hrPresRecapSign,
    child: Center(
      child: Text(
        sign,
        style: AppTypography.titleLarge.copyWith(
          color: AppColors.orDoux,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
