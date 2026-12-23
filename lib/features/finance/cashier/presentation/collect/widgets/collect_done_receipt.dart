import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/account_text.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Reçu FA-2026-0949 · 14:11 », le numéro en gras ; « Reçu en attente de
/// numéro » tant que la synchronisation ne l'a pas donné.
class CollectDoneReceipt extends StatelessWidget {
  final PaymentReceiptReference receipt;
  final DateTime at;

  const CollectDoneReceipt({
    super.key,
    required this.receipt,
    required this.at,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final time = AccountText.time(SchoolTime.wallClock(at), l10n);
    final style = AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    final number = receipt.isPrintable ? receipt.number : null;
    if (number == null) {
      return Text(
        l10n.finCollectDonePending(l10n.finBillAccountReceiptPending, time),
        textAlign: TextAlign.center,
        style: style,
      );
    }
    final parts = l10n.finCollectDoneReceipt(number, time).split(number);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: parts.first),
          TextSpan(
            text: number,
            style: style.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: parts.last),
        ],
      ),
      textAlign: TextAlign.center,
      style: style,
    );
  }
}
