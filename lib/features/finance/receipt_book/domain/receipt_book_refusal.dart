import 'package:school_app_flutter/core/error/failures.dart';

/// Les refus nommés du carnet et de l'enregistrement des tablettes (contrat
/// S1) : chacun appelle un geste différent, ils ne se réduisent pas à un
/// « conflit » muet.
enum ReceiptBookRefusal {
  deviceIdConflict('DEVICE_ID_CONFLICT'),
  publicKeyTaken('PUBLIC_KEY_TAKEN'),
  invalidPublicKey('INVALID_PUBLIC_KEY'),
  deviceNotEnrolled('DEVICE_NOT_ENROLLED'),
  receiptBookDisabled('RECEIPT_BOOK_DISABLED'),
  receiptBookExhausted('RECEIPT_BOOK_EXHAUSTED'),
  rangeIdConflict('RANGE_ID_CONFLICT'),
  unknownAcademicYear('UNKNOWN_ACADEMIC_YEAR');

  const ReceiptBookRefusal(this.code);

  final String code;

  static ReceiptBookRefusal? fromDetailCode(String? code) {
    for (final refusal in values) {
      if (refusal.code == code) return refusal;
    }
    return null;
  }
}

class ReceiptBookRefusalFailure extends Failure {
  final ReceiptBookRefusal refusal;

  ReceiptBookRefusalFailure(this.refusal) : super(refusal.code);

  @override
  List<Object?> get props => [refusal];
}
