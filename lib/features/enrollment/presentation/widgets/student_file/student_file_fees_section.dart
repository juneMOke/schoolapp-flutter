import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/currency_field.dart';
import 'package:school_app_flutter/core/widgets/money_bag_text.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/student_charges_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/student_charge_designation.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/student_charge_money.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_info_band.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// 6 · Frais scolaires (V14) : les lignes du dossier et le total annuel,
/// puis le reste dû de l'année précédente, puis le renvoi au compte de
/// l'élève. Pas de « Modifier » : les frais suivent le barème du niveau.
/// Lit le [StudentChargesBloc] fourni au-dessus.
class StudentFileFeesSection extends StatelessWidget {
  final MoneyBag arrears;
  final String? previousYear;

  const StudentFileFeesSection({
    super.key,
    required this.arrears,
    this.previousYear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return StudentFileSection(
      number: 6,
      title: l10n.studentFileSectionFees,
      last: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_chargesOf(context) == null)
            Text(l10n.studentFileFeesUnavailable, style: note)
          else
            BlocBuilder<StudentChargesBloc, StudentChargesState>(
              builder: (context, state) {
                final rows = state.studentCharges;
                if (rows.isEmpty) {
                  return Text(
                    state.status == StudentChargesStatus.loading
                        ? l10n.studentChargesLoading
                        : l10n.studentFileFeesUnavailable,
                    style: note,
                  );
                }
                return _table(context, l10n);
              },
            ),
          if (arrears.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              previousYear == null
                  ? l10n.studentFileFeesArrearsNoYear(studentFileMoney(arrears))
                  : l10n.studentFileFeesArrears(
                      previousYear!,
                      studentFileMoney(arrears),
                    ),
              style: note.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(l10n.studentFileFeesNote, style: note),
        ],
      ),
    );
  }

  /// Le bloc des frais, quand la page l'a fourni.
  static StudentChargesBloc? _chargesOf(BuildContext context) {
    try {
      return BlocProvider.of<StudentChargesBloc>(context);
    } on FlutterError {
      return null;
    }
  }

  Widget _table(BuildContext context, AppLocalizations l10n) {
    final rows = context.read<StudentChargesBloc>().state.studentCharges;
    final cell = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
    );
    final strong = cell.copyWith(fontWeight: FontWeight.w700);
    Widget line(Widget left, Widget right, {bool head = false}) => Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: head ? AppColors.borderStrong : AppColors.border,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: AppSpacing.md),
          right,
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(
          Text(
            l10n.studentFileFeesColLabel.toUpperCase(),
            style: studentFileLabelStyle(),
          ),
          Text(
            l10n.studentFileFeesColAmount.toUpperCase(),
            style: studentFileLabelStyle(),
          ),
          head: true,
        ),
        for (final charge in rows)
          line(
            Text(chargeDesignation(charge, l10n), style: cell),
            Text(
              formatMonetaryAmountWithCurrency(
                amount: charge.expectedAmountInCents / 100,
                currency: charge.currency,
              ),
              style: cell,
            ),
          ),
        line(
          Text(l10n.studentFileFeesTotal, style: strong),
          MoneyBagText(bag: rows.expectedBag, style: strong),
        ),
      ],
    );
  }
}
