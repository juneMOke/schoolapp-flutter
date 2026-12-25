import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/sale_cancel_failure.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/bloc/shop_sale_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_cancel_box.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_lines.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps de la fiche : ce qui a été refusé, l'annulation, les articles, le
/// paiement et le payeur.
class ShopSaleBody extends StatelessWidget {
  final ShopSaleState state;
  final ShopSaleSheet sheet;
  final bool canDeliver;
  final bool canCancel;
  final bool cancelOpen;
  final SaleCancelReason? reason;
  final TextEditingController note;
  final ValueChanged<SaleCancelReason> onReason;
  final ValueChanged<ShopSheetLine> onDeliver;

  const ShopSaleBody({
    super.key,
    required this.state,
    required this.sheet,
    required this.canDeliver,
    required this.canCancel,
    required this.cancelOpen,
    required this.reason,
    required this.note,
    required this.onReason,
    required this.onDeliver,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final refused = _refused(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (refused != null) ShopSaleNotice.danger(refused),
        if (sheet.cancellation case final c?) _cancelled(l10n, c),
        if (cancelOpen && !sheet.isCancelled)
          ShopSaleCancelBox(
            amounts: sheet.collected,
            changeGiven: sheet.changeGiven,
            reason: reason,
            note: note,
            enabled: !state.busy,
            onReason: onReason,
          ),
        ShopSaleLines(
          sheet: sheet,
          delivering: state.delivering,
          canDeliver: canDeliver && !sheet.isCancelled,
          enabled: !state.busy,
          onDeliver: onDeliver,
        ),
        _paymentAndPayer(l10n),
        if (_hint(l10n) case final hint?) ShopSaleHint(hint),
      ],
    );
  }

  String? _refused(AppLocalizations l10n) {
    if (state.absent) return l10n.shopSaleDeliverAbsent;
    return switch (state.gestureFailure) {
      null => null,
      SaleCancelFailure(:final refusal) => _refusal(refusal, l10n),
      // La remise s'écrit ici : seule l'annulation demande le réseau.
      StorageFailure() || ValidationFailure() => l10n.shopSaleDeliverFailed,
      _ => l10n.shopSaleCancelFailed,
    };
  }

  static String _refusal(SaleCancelRefusal refusal, AppLocalizations l10n) =>
      switch (refusal) {
        SaleCancelRefusal.alreadyCancelled => l10n.shopSaleCancelAlready,
        SaleCancelRefusal.notAllowed => l10n.shopSaleCancelHint,
        SaleCancelRefusal.notToday => l10n.shopSaleCancelNotToday,
        SaleCancelRefusal.cashDayClosed => l10n.shopSaleCancelCashClosed,
      };

  /// Pourquoi le bouton d'annulation n'est pas là.
  String? _hint(AppLocalizations l10n) {
    if (sheet.isCancelled) return null;
    if (!canCancel) return l10n.shopSaleCancelHint;
    if (sheet.fromDevice) return l10n.shopSaleCancelOffline;
    final refusal = sheet.cancelRefusal;
    return sheet.cancellable || refusal == null
        ? null
        : _refusal(refusal, l10n);
  }

  Widget _cancelled(AppLocalizations l10n, SaleCancellation c) {
    final date = formatSchoolDateTime(c.cancelledAt);
    final name = c.cancelledByName;
    return ShopSaleNotice.danger(
      name == null
          ? l10n.shopSaleCancelledOn(date)
          : l10n.shopSaleCancelledBy(date, name),
      detail: [
        if (c.reason case final r?) l10n.shopSaleReason(r.wire),
        ?c.note,
      ].join(' · '),
    );
  }

  Widget _paymentAndPayer(AppLocalizations l10n) {
    final payment = ShopSaleCard(
      icon: Icons.payments_outlined,
      title: l10n.shopSalePayment,
      children: [
        ShopSaleField(l10n.shopSaleMode, l10n.shopSaleModeCash),
        ShopSaleField(
          l10n.shopSaleTill,
          sheet.collected
              .map((m) => DashLabels.till(m.currency, l10n))
              .join(', '),
        ),
        for (final tender in sheet.tenders)
          if (tender.isConverted)
            ShopSaleField(
              l10n.shopSaleListPrice,
              l10n.shopSaleListPriceValue(
                MoneyFormat.compact(
                  Money(_listPrice(tender.pivotCurrency), tender.pivotCurrency),
                ),
                DashLabels.rate(tender.francsPerDollar),
              ),
            ),
        if (sheet.changeGiven case final change?)
          ShopSaleField(
            l10n.ticketChangeGivenLabel,
            MoneyFormat.compact(change),
          ),
      ],
    );
    final payer = ShopSaleCard(
      icon: Icons.person_outline_rounded,
      title: l10n.shopSalePayer,
      children: [
        ShopSaleField(
          l10n.shopSaleName,
          sheet.payerName ?? l10n.shopJournalWalkIn,
        ),
        ShopSaleField(
          l10n.shopSalePhone,
          sheet.payerPhoneNumber ?? l10n.finDashNoValue,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < AppDimensions.shopSalePairMin
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [payment, payer],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: payment),
                  Expanded(child: payer),
                ],
              ),
            ),
    );
  }

  /// Ce que les lignes valent dans la devise de la grille.
  int _listPrice(String currency) => sheet.lines
      .where((line) => line.currency == currency)
      .fold(0, (sum, line) => sum + line.lineTotalInCents);
}

/// Une phrase discrète au cadenas, sous les cartes.
class ShopSaleHint extends StatelessWidget {
  final String text;

  const ShopSaleHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.lock_outline_rounded,
        size: AppDimensions.finFeesMarkerIcon,
        color: AppColors.textMutedAa,
      ),
      const SizedBox(width: AppSpacing.tight),
      Expanded(
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
      ),
    ],
  );
}
