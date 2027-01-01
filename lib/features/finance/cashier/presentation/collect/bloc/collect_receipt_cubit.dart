import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';

/// Le reçu du versement qui vient d'être écrit. Le numéro du carnet est connu
/// aussitôt ; sans carnet, il descend avec la synchronisation : on le relit
/// quelques secondes, puis on laisse « en attente de numéro ».
class CollectReceiptCubit extends Cubit<PaymentReceiptReference> {
  final PaymentReceiptResolver _resolver;
  static const _attempts = 10;
  int _left = _attempts;
  Timer? _timer;

  CollectReceiptCubit(this._resolver) : super(const PaymentReceiptReference());

  /// Une lecture ; une panne de lecture n'ôte rien à l'encaissement.
  Future<PaymentReceiptReference> read(String paymentId) async {
    try {
      final receipt = await _resolver.resolve(paymentId);
      if (!isClosed) emit(receipt);
    } catch (_) {
      // Le reçu reste « en attente de numéro ».
    }
    return state;
  }

  /// Relit jusqu'à un numéro imprimable, [_attempts] fois au plus.
  void watch(String paymentId) {
    if (isClosed || state.isPrintable || _left == 0) return;
    _left--;
    _timer = Timer(AppMotion.confirm, () async {
      await read(paymentId);
      watch(paymentId);
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
