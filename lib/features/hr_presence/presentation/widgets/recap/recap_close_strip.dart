import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'équation dans la confirmation : une ligne par devise.
class RecapCloseStrip extends StatelessWidget {
  final HrAttendanceRecap recap;

  const RecapCloseStrip({super.key, required this.recap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.rowHoverWash,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          for (final amount
              in recap.totals.amounts ?? const <HrAttendanceRecapAmount>[])
            Row(
              children: [
                Expanded(
                  child: _part(
                    l10n.hrPresRecapDialogPlanned,
                    RecapText.money(amount.grossInCents, amount.currency),
                  ),
                ),
                _sign('−'),
                Expanded(
                  child: _part(
                    l10n.hrPresRecapDeductionsShort,
                    RecapText.money(
                      amount.absenceDeductionInCents,
                      amount.currency,
                    ),
                  ),
                ),
                _sign('='),
                Expanded(
                  child: _part(
                    l10n.hrPresRecapToPay,
                    RecapText.money(
                      amount.grossAfterAbsenceInCents,
                      amount.currency,
                    ),
                    strong: true,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  static Widget _part(
    String label,
    String value, {
    bool strong = false,
  }) => Column(
    children: [
      Text(
        label.toUpperCase(),
        textAlign: TextAlign.center,
        style: AppTypography.labelSmall.copyWith(color: AppColors.textMutedAa),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: (strong ? AppTypography.titleLarge : AppTypography.titleSmall)
              .copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    ],
  );

  static Widget _sign(String sign) => Text(
    sign,
    style: AppTypography.titleMedium.copyWith(
      color: AppColors.terreCuite,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Un fait du mois : une icône, ce qu'il en est, ce que la Paie en fait.
class RecapFact extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const RecapFact({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: const BoxDecoration(
      color: AppColors.papier,
      borderRadius: AppRadius.brMd,
    ),
    child: Row(
      spacing: AppSpacing.md,
      children: [
        Container(
          width: AppDimensions.hrPresRecapCardIcon,
          height: AppDimensions.hrPresRecapCardIcon,
          decoration: const BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brSm,
          ),
          child: Icon(icon, size: AppSpacing.lg, color: AppColors.bleuArdoise),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
