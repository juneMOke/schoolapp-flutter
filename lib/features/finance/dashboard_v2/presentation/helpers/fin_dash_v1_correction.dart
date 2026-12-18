import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/domain/entities/payment.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_payments_usecase.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_student_charges_usecase.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_detail_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_correction/facturation_payment_correction_flow.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Corriger » branché sur le flux v1 (annuler puis ressaisir dans la page
/// d'encaissement), en attendant l'Encaissement v2 qui fournira son propre
/// `onCorrect`. Le versement et les frais sont relus sur la tablette ; le
/// motif choisi dans la fiche arrive déjà coché dans la page d'encaissement.
ReceiptCorrect finDashV1Correction(
  BuildContext context,
  ReceiptSheetModel model,
) => (paymentId, studentId, academicYearId, reason, reasonDetail) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  final payments = await getIt<GetPaymentsUseCase>()(
    GetPaymentsParams(studentId: studentId, academicYearId: academicYearId),
  );
  final charges = await getIt<GetStudentChargesByAcademicYearUseCase>()(
    GetStudentChargesByAcademicYearParams(
      studentId: studentId,
      academicYearId: academicYearId,
    ),
  );
  if (!context.mounted) return;
  final Payment? payment = payments.fold(
    (_) => null,
    (list) => list.where((p) => p.id == paymentId).firstOrNull,
  );
  final List<StudentCharge>? list = charges.fold<List<StudentCharge>?>(
    (Failure _) => null,
    id,
  );
  if (payment == null || list == null) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.finDashSyncToCorrect)));
    return;
  }
  await runFacturationPaymentCorrection(
    context,
    detail: FacturationDetailIntent(
      studentId: studentId,
      academicYearId: academicYearId,
      firstName: model.firstName ?? '',
      lastName: model.lastName ?? '',
      surname: model.surname ?? '',
      levelName: model.classroom ?? '',
      levelGroupName: model.levelGroup ?? '',
    ),
    payment: payment,
    charges: list,
    initialReason: reason,
    initialReasonDetail: reasonDetail,
  );
};
