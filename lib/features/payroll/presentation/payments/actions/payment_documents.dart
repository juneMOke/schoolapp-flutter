import 'dart:typed_data';

import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/components/documents/eteelo_document_viewer.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les PDF et les preuves de l'écran Paiements : composés ou gardés par le
/// serveur, en ligne seulement.
class PaymentDocuments {
  final BuildContext context;
  final PayrollPaymentsCubit cubit;

  const PaymentDocuments(this.context, this.cubit);

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  Future<void> signatureSheet(PayrollPaymentEntry entry) => _open(
    cubit.commands.signatureSheet(entry.id),
    title: _l10n.payrollPaymentsActionSheet,
    fileName: '${entry.payment?.reference ?? entry.id}-emargement.pdf',
  );

  Future<void> statement(String month) => _open(
    cubit.month.statement(month),
    title: _l10n.payrollStatementPrint,
    fileName: '${_l10n.payrollStatementFileName(month)}.pdf',
  );

  /// Un bulletin scellé s'émet : le serveur exige `editique.write`.
  Future<void> payslips(String month) async {
    if (!PermissionGate.allows(context, const [Perm.editiqueWrite])) {
      AppSnackBar.showError(
        context,
        PayrollLabels.rule(_l10n, PayrollRule.forbidden),
      );
      return;
    }
    await _open(
      cubit.month.monthPayslips(month),
      title: _l10n.payrollPaymentsPayslips,
      fileName: '${_l10n.payrollPayslipsFileName(month)}.pdf',
    );
  }

  Future<void> proof(PayrollPayment payment, PayrollPaymentProof proof) =>
      _open(
        cubit.commands.proof(payment, proof),
        title: _l10n.payrollPaymentsProofs,
        fileName: proof.fileName ?? proof.id,
        failed: _l10n.payrollPaymentsProofFailed,
      );

  Future<void> _open(
    Future<Either<Failure, Uint8List>> bytes, {
    required String title,
    required String fileName,
    String? failed,
  }) async {
    final result = await bytes;
    if (!context.mounted) return;
    await result.fold(
      (failure) async =>
          AppSnackBar.showError(context, failed ?? _why(failure)),
      (bytes) => showEteeloDocumentViewer(
        context,
        title: title,
        document: PrintableDocument(bytes: bytes, fileName: fileName),
      ),
    );
  }

  String _why(Failure failure) {
    final code = failure is ApiErrorDetails ? failure.detailCode : null;
    return switch (failure) {
      NetworkFailure() => _l10n.payrollPaymentsPdfOffline,
      TooManyRequestsFailure() => _l10n.payrollPaymentsPdfBusy,
      _ when code == 'PAYMENT_NOT_PAYABLE' =>
        _l10n.payrollPaymentsPdfNotPayable,
      _ when code == 'SIGNATURE_SHEET_EMPTY' => _l10n.payrollPaymentsPdfNoCash,
      _ when code != null => PayrollPaymentLabels.code(_l10n, code),
      _ => _l10n.payrollPaymentsPdfFailed,
    };
  }
}
