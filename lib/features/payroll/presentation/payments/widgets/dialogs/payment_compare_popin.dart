import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un refus `PAYMENT_STALE` ou `PAYROLL_STALE` : ce que la tablette avait, ce
/// que le serveur trouve. Une seule issue — synchroniser et revoir, jamais
/// envoyer quand même. Rend `true` pour synchroniser.
class PaymentComparePopin extends StatelessWidget {
  final PayrollPayment payment;
  final PayrollPaymentGesture gesture;
  final String Function(String staffMemberId) nameOf;

  const PaymentComparePopin({
    super.key,
    required this.payment,
    required this.gesture,
    required this.nameOf,
  });

  /// Le dernier geste refusé pour des montants qui ont changé.
  static PayrollPaymentGesture? staleOf(PayrollPayment payment) {
    final refused = payment.gestures.where((g) => g.isRefused).lastOrNull;
    return switch (refused?.syncErrorCode) {
      'PAYMENT_STALE' ||
      'PAYROLL_STALE' ||
      'PAYMENT_EXCEEDS_AVAILABLE' => refused,
      _ => null,
    };
  }

  static Future<bool> show(
    BuildContext context,
    PaymentComparePopin popin,
  ) async => await showKubaPopin<bool>(context, popin) ?? false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lines = gesture.refusal?.lines ?? const <PayrollServerAmount>[];
    void sync() => Navigator.of(context).pop(true);
    return KubaPopin(
      overtitle: payment.reference ?? l10n.payrollPaymentsNumberPending,
      title: l10n.payrollPaymentsCompareTitle,
      width: AppDimensions.payDisburseWidth,
      onSubmit: sync,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            lines.isEmpty
                ? l10n.payrollPaymentsCompareNoLines
                : l10n.payrollPaymentsCompareBody,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (lines.isNotEmpty)
            KubaPopinCard(
              child: Column(
                spacing: AppSpacing.sm,
                children: [
                  _row(
                    l10n.payrollPaymentsColAgent,
                    l10n.payrollPaymentsCompareTablet,
                    l10n.payrollPaymentsCompareServer,
                    head: true,
                  ),
                  for (final line in lines) ...[
                    const Divider(height: 1, color: AppColors.border),
                    _row(nameOf(line.staffMemberId), _seen(line), _found(line)),
                  ],
                ],
              ),
            ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollPaymentsClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: l10n.payrollPaymentsCompareAction,
          icon: Icons.sync_rounded,
          onPressed: sync,
        ),
      ],
    );
  }

  /// Le même élément, sur la tablette.
  String _seen(PayrollServerAmount server) {
    final items = payment.line(server.staffMemberId)?.items ?? const [];
    final own = items.where(
      (item) => server.key == null || item.key == server.key,
    );
    return own.isEmpty
        ? PayrollPaymentLabels.none
        : PayrollPaymentLabels.money(
            own.fold(
              0,
              (sum, item) =>
                  sum +
                  (server.dueInCents == null
                      ? item.amountInCents
                      : item.dueInCents),
            ),
            payment.currency,
          );
  }

  String _found(PayrollServerAmount server) {
    final cents =
        server.dueInCents ?? server.availableInCents ?? server.amountInCents;
    return cents == null
        ? PayrollPaymentLabels.none
        : PayrollPaymentLabels.money(cents, payment.currency);
  }

  static Widget _row(
    String name,
    String seen,
    String found, {
    bool head = false,
  }) {
    final style = (head ? AppTypography.labelMedium : AppTypography.bodyMedium)
        .copyWith(
          color: head ? AppColors.textMutedAa : AppColors.financeInk,
          fontWeight: head ? FontWeight.w600 : null,
        );
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(flex: 3, child: Text(name, style: style)),
        Expanded(
          flex: 2,
          child: Text(seen, textAlign: TextAlign.end, style: style),
        ),
        Expanded(
          flex: 2,
          child: Text(
            found,
            textAlign: TextAlign.end,
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
