import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';

/// Les paiements — lecture locale, écriture par la file d'envoi. Le dépôt
/// normalise et protège l'argent (reste relu dans la transaction) ; les règles
/// d'état, de droit et de fond se jugent avant lui, dans les cas d'usage.
abstract class PayrollPaymentRepository {
  Future<Either<Failure, PayrollPaymentBook>> load();

  /// Enregistre le brouillon et rend son identifiant.
  Future<Either<Failure, String>> saveDraft(PayrollPaymentDraft draft);

  /// Pose un geste et rend son identifiant : c'est lui que l'on suit pour
  /// attendre l'accusé (`PayrollReceipts`).
  Future<Either<Failure, String>> recordGesture(
    String paymentId,
    PayrollGestureInput gesture,
  );

  /// Déclare ; rend l'identifiant du geste. [needsReceipt] : le mois n'est pas
  /// encore verrouillé, l'état ne bouge qu'à l'accusé.
  Future<Either<Failure, String>> declare(
    PayrollPaymentDraft draft,
    PayrollDeclarationInput declaration, {
    required PayrollGestureInput gesture,
    required bool needsReceipt,
    required Map<String, String> validationGestureIds,
  });

  Future<Either<Failure, Unit>> addProof(
    String paymentId,
    CapturedDocument document,
  );

  /// Les octets d'une preuve : ceux de la tablette, sinon téléchargés.
  Future<Either<Failure, Uint8List>> proofBytes(
    String paymentId,
    PayrollPaymentProof proof,
  );

  /// Verse à un agent. Refuse au-delà du reste.
  Future<Either<Failure, Unit>> disburse(PayrollPaymentPayoutDraft draft);

  /// Régularise des versements refusés : les mêmes, sous leurs identifiants,
  /// rattachés à [paymentId]. Ils sont d'un même agent.
  Future<Either<Failure, Unit>> reattach(
    Set<String> disbursementIds, {
    required String paymentId,
    required Map<String, String> validationGestureIds,
  });

  /// Annule le versement d'un arriéré créé à la main. Celui d'un salaire passe
  /// par `PayrollRepository.cancelDisbursement`.
  Future<Either<Failure, Unit>> cancelManualDisbursement(
    ManualArrearDisbursement disbursement,
    String reason,
  );
}

/// Les arriérés créés à la main (contrat Paie v2, §5).
abstract class ManualArrearRepository {
  /// Soumet, ou soumet de nouveau après un refus ; rend l'identifiant.
  Future<Either<Failure, String>> submit(ManualArrearDraft draft);

  /// Déclare ; rend l'identifiant du geste.
  Future<Either<Failure, String>> declare(
    ManualArrearDraft draft,
    PayrollDeclarationInput declaration,
  );

  Future<Either<Failure, String>> recordGesture(
    String arrearId,
    PayrollGestureInput gesture,
  );

  Future<Either<Failure, Unit>> addProof(
    String arrearId,
    CapturedDocument document,
  );

  /// Les octets d'une preuve : ceux de la tablette, sinon téléchargés.
  Future<Either<Failure, Uint8List>> proofBytes(
    String arrearId,
    PayrollPaymentProof proof,
  );
}

/// L'enregistrement **en ligne** des réglages, sur la version vue (contrat
/// Paie v2, §6). Une autre version en place : rien n'est rejoué.
abstract class PayrollOnlineSettingsRepository {
  Future<Either<Failure, PayrollSettings>> save(PayrollSettings settings);
}

/// Ce que le serveur a répondu à un geste.
enum PayrollReceipt {
  accepted,
  refused,

  /// Pas encore de réponse : le geste reste en file. Ce n'est pas un refus.
  sending,
}

/// Attendre l'accusé d'un geste, comme dans les Dépenses : [gestureId] est
/// celui qu'a rendu l'écriture.
abstract interface class PayrollReceipts {
  Future<PayrollReceipt> ofGesture(String gestureId);
}
