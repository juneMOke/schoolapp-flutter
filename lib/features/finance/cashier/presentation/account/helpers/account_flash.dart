import 'package:flutter/painting.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';

/// Ce qui s'éclaire au retour d'un geste : les tranches que l'on vient de
/// régler (vert, M10), le reçu que l'on referme (bleu, ou rouge s'il vient
/// d'être annulé). Chaque éclat est un nouvel objet : il se rejoue.
class AccountFlash {
  final Color color;
  final Set<String> chargeIds;
  final String? paymentId;

  AccountFlash._(this.color, this.chargeIds, this.paymentId);

  /// Les tranches dont le payé a monté entre [before] et [after].
  factory AccountFlash.collected(
    CashierAccount? before,
    CashierAccount after,
    String paymentId,
  ) {
    final paid = {
      for (final f in before?.fees ?? const <AccountFee>[])
        for (final i in f.installments) i.chargeId: i.paidCents,
    };
    return AccountFlash._(AppColors.gestureOkSoft, {
      for (final f in after.fees)
        for (final i in f.installments)
          if (i.paidCents > (paid[i.chargeId] ?? i.paidCents)) i.chargeId,
    }, paymentId);
  }

  factory AccountFlash.receipt(String paymentId, {required bool cancelled}) =>
      AccountFlash._(
        cancelled ? AppColors.gestureDangerSoft : AppColors.gestureInfoSoft,
        const {},
        paymentId,
      );

  Color? ofCharge(String id) => chargeIds.contains(id) ? color : null;
  Color? ofPayment(String id) => id == paymentId ? color : null;
}
