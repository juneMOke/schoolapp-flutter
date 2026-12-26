import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_signature_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

typedef SalarySheetLoader =
    Future<Either<Failure, PrintableDocument>> Function(
      SalarySheetAmount amount,
    );

/// « Feuille d'émargement » : à imprimer avant de verser les espèces. Fermée
/// hors ligne et tant que la file porte un versement du mois.
class SalarySignatureSheetBox extends StatefulWidget {
  final SalarySignatureSheet sheet;
  final bool online;
  final String reference;
  final SalarySheetLoader load;

  const SalarySignatureSheetBox({
    super.key,
    required this.sheet,
    required this.online,
    required this.reference,
    required this.load,
  });

  @override
  State<SalarySignatureSheetBox> createState() =>
      _SalarySignatureSheetBoxState();
}

class _SalarySignatureSheetBoxState extends State<SalarySignatureSheetBox> {
  bool _busy = false;

  Future<void> _print() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final result = await widget.load(widget.sheet.amount);
    if (!mounted) return;
    setState(() => _busy = false);
    await result.fold(
      (failure) async =>
          AppSnackBar.showError(context, _refusal(l10n, failure)),
      (document) => showDocumentReader(
        context,
        title: l10n.depSalSheet,
        subtitle: widget.reference,
        document: document,
      ),
    );
  }

  static String _refusal(AppLocalizations l10n, Failure failure) =>
      switch (failure is ApiErrorDetails ? failure.detailCode : null) {
        'PAYROLL_NOT_VALIDATED' => l10n.depSalSheetNotValidated,
        'PAYROLL_NOT_TRACKED' => l10n.depSalSheetNotTracked,
        'SIGNATURE_SHEET_EMPTY' => l10n.depSalSheetEmpty,
        _ => l10n.depSalSheetFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sheet = widget.sheet;
    final (text, alert) = !widget.online
        ? (l10n.depSalSheetOffline, false)
        : !sheet.isReady
        ? (l10n.depSalSheetWaiting(sheet.waiting), true)
        : (l10n.depSalSheetHint(sheet.agents), false);
    return ExpenseSheetCard(
      icon: Icons.draw_outlined,
      accent: AppColors.bleuArdoise,
      title: l10n.depSalSheet,
      hint: alert ? null : text,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (alert)
            Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.feeStatusPartialInk,
              ),
            ),
          if (sheet.refused > 0)
            Text(
              l10n.depSalSheetRefused(sheet.refused),
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ExpensePillButton.row(
              label: l10n.depSalSheetPrint,
              icon: Icons.print_outlined,
              onPressed: widget.online && sheet.isReady && !_busy
                  ? _print
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
