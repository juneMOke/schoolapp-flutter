import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/load_payment_correction_origin_use_case.dart';

/// Le versement est-il sur cette tablette ? Annuler et corriger s'écrivent
/// en local (outbox `PAYMENT_CORRECTION`) : sans la ligne, aucun geste.
enum ReceiptPresence { checking, present, absent }

class ReceiptPresenceCubit extends Cubit<ReceiptPresence> {
  final LoadPaymentCorrectionOriginUseCase _origin;

  ReceiptPresenceCubit(this._origin) : super(ReceiptPresence.checking);

  Future<void> check(String paymentId) async {
    emit(ReceiptPresence.checking);
    final result = await _origin(paymentId);
    if (isClosed) return;
    emit(
      result.fold(
        // Introuvable, ou illisible : le geste reste fermé plutôt que de
        // partir sur une ligne que la tablette ne sait pas défaire.
        (Failure _) => ReceiptPresence.absent,
        (_) => ReceiptPresence.present,
      ),
    );
  }
}
