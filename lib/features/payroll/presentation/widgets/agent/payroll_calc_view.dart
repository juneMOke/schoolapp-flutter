import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_calc_payout.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_content.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_rows.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le détail du calcul d'un mois : chaque montant avec sa formule, pour
/// répondre à « pourquoi ce net ? » sans ouvrir le tableur.
///
/// Les lignes sont **celles du bulletin** ([PayrollPayslipContent]) : le
/// calcul à l'écran et le bulletin ne peuvent pas diverger. Seule l'absence
/// gagne ici sa formule (jours × base ÷ diviseur).
class PayrollCalcView extends StatelessWidget {
  final PayrollPayslipContent content;
  final PayrollAgentMonth month;

  /// Le versement, quand l'écran le lit dans les paiements ; sinon celui de la
  /// ligne figée.
  final Widget? payout;

  const PayrollCalcView({
    super.key,
    required this.content,
    required this.month,
    this.payout,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = month.line;
    final deductions = content.deductions;
    final total = deductions.isEmpty ? null : deductions.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _Section(
          number: 1,
          title: l10n.payrollCalcGains,
          ink: AppColors.gestureOk,
          soft: AppColors.gestureOkSoft,
          rows: [
            for (final row in content.gains)
              _CalcRow(
                sign: '+',
                label: row.label,
                note: row.note,
                value: row.value,
              ),
          ],
          total: _CalcRow.total(
            label: l10n.payrollCalcGross,
            value: content.gross.value,
          ),
        ),
        _Section(
          number: 2,
          title: l10n.payrollCalcDeductions,
          ink: PayrollTone.alert.ink,
          soft: AppColors.gestureDangerSoft,
          rows: [
            for (final row in deductions.take(deductions.length - 1))
              _CalcRow(
                sign: '−',
                label: row.label,
                note: row.label == l10n.payrollPayslipAbsence
                    ? _absenceNote(context) ?? row.note
                    : row.note,
                value: row.value,
                ink: PayrollTone.alert.ink,
              ),
          ],
          total: total == null
              ? null
              : _CalcRow.total(
                  label: l10n.payrollCalcDeductionsTotal,
                  value: total.value,
                  ink: PayrollTone.alert.ink,
                ),
        ),
        _Section(
          number: 3,
          title: l10n.payrollCalcNet,
          ink: AppColors.bleuArdoise,
          soft: AppColors.gestureInfoSoft,
          total: _CalcRow.total(
            label: l10n.payrollCalcNetToPay,
            value: content.net.value,
            ink: AppColors.bleuProfond,
          ),
        ),
        if (line.netInCents > 0)
          _Section(
            number: 4,
            title: l10n.payrollCalcPayout,
            ink: AppColors.gestureWarn,
            soft: AppColors.gestureWarnSoft,
            rows: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: payout ?? PayrollCalcPayout(month: month),
              ),
            ],
          ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: AppRadius.brMd,
          ),
          child: Text(content.attendance, style: AppTypography.bodySmall),
        ),
      ],
    );
  }

  /// « 1 j non presté · base 350 $ ÷ 26 j » — sans produit affiché : le
  /// moteur arrondit le total et le plafonne au brut restant. Ou pourquoi
  /// rien n'est retenu.
  String? _absenceNote(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = month.line;
    final d = line.deductions;
    final divisor = d.workDaysDivisor;
    if (line.isHourly || divisor == null) return l10n.payrollCalcAbsenceHourly;
    final days = d.absentDays ?? 0;
    if (days <= 0) return null;
    if (d.absenceInCents <= 0) return l10n.payrollCalcAbsenceIndicative(days);
    return l10n.payrollCalcAbsenceFormula(
      days,
      PayrollLabels.money(line.baseInCents, line.currency),
      divisor,
    );
  }
}

/// Une partie du calcul, liserée de sa couleur : « 1 Gains », ses lignes, puis
/// son total sur fond teinté.
class _Section extends StatelessWidget {
  final int number;
  final String title;
  final Color ink;
  final Color soft;
  final List<Widget> rows;
  final Widget? total;

  const _Section({
    required this.number,
    required this.title,
    required this.ink,
    required this.soft,
    this.rows = const [],
    this.total,
  });

  static const _side = EdgeInsets.symmetric(horizontal: AppSpacing.md);

  @override
  Widget build(BuildContext context) {
    final total = this.total;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: ink, width: AppSpacing.xs),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  CircleAvatar(
                    radius: AppSpacing.md - AppSpacing.xs / 2,
                    backgroundColor: soft,
                    child: Text(
                      '$number',
                      style: AppTypography.labelMedium.copyWith(color: ink),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      title.toUpperCase(),
                      style: AppTypography.labelLarge.copyWith(color: ink),
                    ),
                  ),
                ],
              ),
            ),
            for (final row in rows) ...[
              const Divider(height: 1, color: AppColors.border),
              Padding(padding: _side, child: row),
            ],
            if (total != null)
              ColoredBox(
                color: soft,
                child: Padding(padding: _side, child: total),
              ),
          ],
        ),
      ),
    );
  }
}

/// Signe · libellé et formule · montant. Une ligne nulle (« — ») reste
/// listée, en sourdine : les cinq retenues du modèle papier sont toujours là.
class _CalcRow extends StatelessWidget {
  final String sign;
  final String label;
  final String? note;
  final String value;
  final Color? ink;
  final bool strong;

  const _CalcRow({
    required this.sign,
    required this.label,
    required this.value,
    this.note,
    this.ink,
  }) : strong = false;

  const _CalcRow.total({required this.label, required this.value, this.ink})
    : sign = '=',
      note = null,
      strong = true;

  @override
  Widget build(BuildContext context) {
    final empty = value == PayrollPayslipRows.none;
    final color = empty ? AppColors.textMutedAa : null;
    final figures = AppTypography.labelLarge.copyWith(
      color: empty ? AppColors.textMutedAa : ink,
      fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final note = this.note;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: AppSpacing.lg,
            child: Text(
              sign,
              textAlign: TextAlign.center,
              style: figures.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      (strong
                              ? AppTypography.titleSmall
                              : AppTypography.bodyMedium)
                          .copyWith(color: color),
                ),
                if (note != null)
                  Text(
                    note,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(value, textAlign: TextAlign.end, style: figures),
        ],
      ),
    );
  }
}
