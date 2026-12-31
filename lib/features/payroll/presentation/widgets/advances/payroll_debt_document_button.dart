import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/components/documents/reader/document_reader.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_online_only.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Imprimer la reconnaissance de dette » d'une avance ou d'un prêt approuvé
/// ou payé : composée par le serveur, donc en ligne ; elle se signe avant de
/// remettre l'argent.
class PayrollDebtDocumentButton extends StatefulWidget {
  final PayrollCubit cubit;
  final String expenseId;

  /// L'agent, sous le titre du document.
  final String name;

  /// `DEP-2026-0007`, si le serveur l'a attribué.
  final String? number;

  const PayrollDebtDocumentButton({
    super.key,
    required this.cubit,
    required this.expenseId,
    required this.name,
    this.number,
  });

  @override
  State<PayrollDebtDocumentButton> createState() =>
      _PayrollDebtDocumentButtonState();
}

class _PayrollDebtDocumentButtonState extends State<PayrollDebtDocumentButton> {
  static const _unavailable = 'DEBT_ACKNOWLEDGMENT_UNAVAILABLE';

  bool _busy = false;

  Future<void> _open() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await widget.cubit.commands.debtAcknowledgment(
      widget.expenseId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = AppLocalizations.of(context)!;
    await result.fold(
      (failure) async =>
          AppSnackBar.showError(context, _message(l10n, failure)),
      (bytes) => showDocumentReader(
        context,
        title: l10n.payrollLoansDocument,
        subtitle: widget.name,
        document: PrintableDocument(
          bytes: bytes,
          fileName:
              'reconnaissance-dette-${widget.number ?? widget.expenseId}.pdf',
          reference: widget.number,
        ),
      ),
    );
  }

  static String _message(AppLocalizations l10n, Failure failure) {
    if (failure is ApiErrorDetails && failure.detailCode == _unavailable) {
      return l10n.payrollLoansDocumentUnavailable;
    }
    return switch (failure) {
      NetworkFailure() => l10n.payrollLoansDocumentOffline,
      UnauthorizedFailure() => l10n.payrollRuleForbidden,
      TooManyRequestsFailure() => l10n.payrollToastRenderBusy,
      _ => l10n.payrollToastDownloadFailed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollOnlineOnly(
      builder: (context, online) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          KubaButton(
            tone: KubaButtonTone.outline,
            label: l10n.payrollLoansDocument,
            icon: Icons.print_outlined,
            busy: _busy,
            onPressed: online && !_busy ? _open : null,
          ),
          if (!online)
            Text(
              l10n.payrollLoansDocumentOffline,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
        ],
      ),
    );
  }
}
