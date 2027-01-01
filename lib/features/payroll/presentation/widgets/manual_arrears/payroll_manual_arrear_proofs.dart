import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_file_preview.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_parts.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les preuves d'un arriéré : une ligne par fichier, lue sur la tablette ou
/// téléchargée au premier appui.
class PayrollManualArrearProofs extends StatefulWidget {
  final ManualArrear arrear;

  const PayrollManualArrearProofs({super.key, required this.arrear});

  @override
  State<PayrollManualArrearProofs> createState() =>
      _PayrollManualArrearProofsState();
}

class _PayrollManualArrearProofsState extends State<PayrollManualArrearProofs> {
  String? _opening;
  String? _error;

  Future<void> _open(PayrollPaymentProof proof, String title) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _opening = proof.id;
      _error = null;
    });
    final result = await context.read<PayrollBookCubit>().proof(
      widget.arrear,
      proof,
    );
    if (!mounted) return;
    setState(() => _opening = null);
    await result.fold(
      (failure) async => setState(
        () => _error = failure is NetworkFailure
            ? l10n.payrollManualProofOffline
            : l10n.payrollManualProofFailed,
      ),
      (bytes) async {
        final shown = await showEteeloFilePreview(
          context,
          title: title,
          eyebrow: widget.arrear.reference,
          bytes: bytes,
          mimeType: proof.contentType,
          fileName: proof.fileName ?? proof.id,
        );
        if (!shown && mounted) {
          setState(() => _error = l10n.payrollManualProofFailed);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.payrollManualProofs(widget.arrear.proofs.length),
            style: AppTypography.titleSmall,
          ),
          for (final (i, proof) in widget.arrear.proofs.indexed)
            _line(context, l10n, proof, i + 1),
          if (_error case final error?)
            Text(
              error,
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            ),
        ],
      ),
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentProof proof,
    int rank,
  ) {
    final name = proof.fileName ?? l10n.payrollManualProof(rank);
    final added = proof.addedAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        proof.contentType == 'application/pdf'
            ? Icons.picture_as_pdf_outlined
            : Icons.image_outlined,
        color: AppColors.bleuArdoise,
      ),
      title: Text(name, style: AppTypography.labelLarge),
      subtitle: proof.isRefused
          ? Text(
              PayrollDebtLabels.serverRefusal(l10n, proof.syncErrorCode),
              style: AppTypography.bodySmall.copyWith(color: AppColors.error),
            )
          : added == null
          ? null
          : Text(
              PayrollLabels.dated(context, added),
              style: AppTypography.bodySmall,
            ),
      trailing: _opening == proof.id
          ? const SizedBox.square(
              dimension: AppSpacing.lg,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.visibility_outlined),
      onTap: _opening == null ? () => _open(proof, name) : null,
    );
  }
}
