import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/widgets/level_correction_collection_hold.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/load_payment_correction_origin_use_case.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Le versement qui en a remplacé un autre, et l'élève qui l'a reçu.
typedef CollectCorrected = ({String paymentId, String studentId});

/// « Annuler et ressaisir » (R11, A7) : l'encaissement de l'élève, ouvert sur
/// ce versement. Rend le remplaçant une fois confirmé ; `null` si l'agent est
/// ressorti — rien n'a alors été annulé.
Future<CollectCorrected?> openCollectCorrection(
  BuildContext context, {
  required String paymentId,
  required String studentId,
  required String academicYearId,
  required PaymentCorrectionReason reason,
  String? detail,
}) async {
  // Le remplaçant est un versement, retenu comme les autres pendant une
  // correction de niveau.
  if (!await ensureCollectionNotHeldByLevelCorrection(
    context,
    studentId: studentId,
    academicYearId: academicYearId,
  )) {
    return null;
  }
  if (!context.mounted) return null;
  final written = await context.push<String>(
    AppRoutesNames.cashierCorrectPath(
      studentId,
      paymentId: paymentId,
      academicYearId: academicYearId,
      reasonCode: reason.code,
      detail: detail,
    ),
  );
  if (written == null) return null;
  final replacement = await getIt<LoadPaymentCorrectionOriginUseCase>()(
    written,
  );
  return (
    paymentId: written,
    studentId: replacement.fold((_) => studentId, (p) => p.studentId),
  );
}
