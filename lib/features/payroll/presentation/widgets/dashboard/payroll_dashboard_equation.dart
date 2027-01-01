import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_tile.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Coût prévu − Retenues = À payer ce mois », dans la devise affichée. Les
/// trois montants sont servis ; aucun n'est recalculé ici.
class PayrollDashboardEquation extends StatelessWidget {
  final PayrollDashboardCurrency section;

  const PayrollDashboardEquation({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final forecast = section.forecast;
    final priority = section.priorityArrearsInCents;
    String money(int cents) => PayrollLabels.money(cents, section.currency);
    final narrow = PayrollWindow.isNarrow(context);
    final percent = PayrollDashboardReading.percentOf(
      forecast.savedInCents,
      forecast.grossInCents,
    );
    final planned = RecapTile(
      label: l10n.payrollDashPlanned,
      hint: l10n.payrollTbEmployer(money(forecast.employerChargesInCents)),
      narrow: narrow,
      child: PayrollBannerFigure(
        cents: forecast.grossInCents,
        currency: section.currency,
        size: narrow
            ? AppDimensions.hrPresRecapFigurePhone
            : AppDimensions.hrPresRecapFigure,
      ),
    );
    final deducted = RecapTile(
      label: l10n.payrollDashColDeductions,
      hint: forecast.savedInCents == 0
          ? l10n.payrollTbNoGap
          : l10n.payrollTbLessPlanned(percent),
      narrow: narrow,
      child: PayrollBannerFigure(
        cents: forecast.savedInCents,
        currency: section.currency,
        minus: true,
        size: narrow
            ? AppDimensions.hrPresRecapFigurePhone
            : AppDimensions.hrPresRecapFigure,
      ),
    );
    final toPay = RecapTile(
      label: l10n.payrollTbToPay,
      hint: priority == 0
          ? l10n.payrollTbNetOfMonth
          : l10n.payrollTbWithArrears(
              money(priority),
              money(forecast.netInCents + priority),
            ),
      strong: true,
      narrow: narrow,
      child: PayrollBannerFigure(
        cents: forecast.netInCents,
        currency: section.currency,
        size: AppDimensions.hrPresRecapFigureBig,
      ),
    );
    return Semantics(
      container: true,
      label: l10n.payrollTbEquationA11y(
        money(forecast.grossInCents),
        money(forecast.savedInCents),
        money(forecast.netInCents),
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
                  const RecapSign('−'),
                  Expanded(child: deducted),
                  const RecapSign('='),
                  Expanded(child: toPay),
                ],
              ),
            ),
    );
  }
}

/// Un montant sur fond sombre, qui compte jusqu'à sa valeur ; il rétrécit
/// plutôt que de se couper.
class PayrollBannerFigure extends StatelessWidget {
  final int cents;
  final String currency;
  final bool minus;
  final double size;
  final Color? color;

  const PayrollBannerFigure({
    super.key,
    required this.cents,
    required this.currency,
    required this.size,
    this.minus = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: EtCountUp(
      value: cents,
      duration: AppMotion.dashFigure,
      format: (value) => minus
          ? PayrollDashboardLabels.minus(value.toInt(), currency)
          : PayrollLabels.money(value.toInt(), currency),
      style: AppTypography.titleLarge.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
        color:
            color ??
            (minus && cents > 0
                ? AppColors.resultsBannerDanger
                : AppColors.kubaBannerOn),
      ),
    ),
  );
}
