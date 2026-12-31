import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une tuile, et la part de largeur qu'elle prend.
typedef PaymentTile = ({Widget tile, int flex});

/// Des tuiles en rangées : la première, mise en avant, prend toute la largeur
/// au téléphone ; de front sur une tablette couchée et un poste.
class PaymentTileRows extends StatelessWidget {
  final List<PaymentTile> tiles;
  final double width;

  const PaymentTileRows({super.key, required this.tiles, required this.width});

  @override
  Widget build(BuildContext context) {
    final narrow = width < AppBreakpoints.dataTableCardsMax;
    final wide = width >= AppBreakpoints.sideBySideMin;
    final rows = wide
        ? [tiles]
        : narrow
        ? [
            [tiles.first],
            for (var i = 1; i < tiles.length; i += 2)
              tiles.sublist(i, (i + 2).clamp(0, tiles.length)),
          ]
        : tiles.length <= 4
        ? [tiles]
        : [tiles.sublist(0, 3), tiles.sublist(3)];
    final gap = narrow ? AppSpacing.sm : AppSpacing.md;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        for (final row in rows)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                for (final (:tile, :flex) in row)
                  Expanded(flex: narrow ? 1 : flex, child: tile),
              ],
            ),
          ),
      ],
    );
  }
}

/// Les tuiles de la liste (R2). Les montants restent par devise, une ligne
/// chacune.
class PaymentsTiles extends StatelessWidget {
  final PayrollPaymentsState state;
  final PayrollPaymentsCubit cubit;
  final double width;

  const PaymentsTiles({
    super.key,
    required this.state,
    required this.cubit,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overview = state.overview;
    final question = state.question;
    final month = question.month;
    final paid = overview.paid(month);
    final toReview = overview.toReview;
    final flagged = overview.flaggedCount;
    bool posed(PayrollPaymentsStatus status, [PayrollReviewStatus? review]) =>
        question.status == status && question.review == review;
    return PaymentTileRows(
      width: width,
      tiles: [
        (
          tile: moneyTile(
            l10n,
            icon: Icons.payments_outlined,
            label: month == null
                ? l10n.payrollPaymentsTilePaidAll
                : l10n.payrollPaymentsTilePaidMonth(
                    PayrollPaymentLabels.month(context, month),
                  ),
            accent: AppColors.orDoux,
            amounts: paid.amounts,
            detail: l10n.payrollPaymentsCount(paid.count),
          ),
          flex: 5,
        ),
        (
          tile: _count(
            l10n,
            icon: Icons.send_outlined,
            label: l10n.payrollPaymentsTileToApprove,
            accent: AppColors.finDashTileUsd,
            tally: overview.toApprove,
            none: l10n.payrollPaymentsNoneToApprove,
            selected: posed(PayrollPaymentsStatus.toApprove),
            onTap: () =>
                cubit.toggleTile(status: PayrollPaymentsStatus.toApprove),
          ),
          flex: 4,
        ),
        (
          tile: _count(
            l10n,
            icon: Icons.verified_user_outlined,
            label: l10n.payrollPaymentsTileToReview,
            accent: AppColors.finDashTrendDownInk,
            tally: toReview,
            none: flagged == 0
                ? l10n.payrollPaymentsNoneToReview
                : l10n.payrollPaymentsFlaggedCount(flagged),
            detail: [
              l10n.payrollPaymentsToReviewDetail(
                PayrollPaymentLabels.amounts(toReview.amounts),
              ),
              if (flagged > 0) l10n.payrollPaymentsFlaggedCount(flagged),
            ].join(' · '),
            selected: posed(
              PayrollPaymentsStatus.all,
              PayrollReviewStatus.toReview,
            ),
            onTap: () => cubit.toggleTile(review: PayrollReviewStatus.toReview),
          ),
          flex: 4,
        ),
        (
          tile: _count(
            l10n,
            icon: Icons.lock_outline,
            label: l10n.payrollPaymentsTileToPay,
            accent: AppColors.finDashTileCdf,
            tally: overview.toPay,
            none: l10n.payrollPaymentsNoneToPay,
            selected: posed(PayrollPaymentsStatus.toPay),
            onTap: () => cubit.toggleTile(status: PayrollPaymentsStatus.toPay),
          ),
          flex: 4,
        ),
        // Sans réseau ou sans accès à la Trésorerie, la tuile n'existe pas :
        // un solde inconnu ne s'invente pas.
        if (state.cash.isNotEmpty)
          (
            tile: moneyTile(
              l10n,
              icon: Icons.account_balance_wallet_outlined,
              label: l10n.payrollPaymentsTileCash,
              accent: AppColors.finDashTileCdf,
              amounts: {
                for (final MapEntry(:key, :value) in state.cash.entries)
                  key: value - PayrollCashForecast.committed(state.ledger, key),
              },
              detail: l10n.payrollPaymentsTileCashHint,
              keepZero: true,
            ),
            flex: 4,
          ),
      ],
    );
  }

  Widget _count(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required Color accent,
    required PayrollPaymentsTally tally,
    required String none,
    required bool selected,
    required VoidCallback onTap,
    String? detail,
  }) {
    final text = tally.count == 0
        ? none
        : detail ?? PayrollPaymentLabels.amounts(tally.amounts);
    return BannerTile(
      icon: icon,
      label: label,
      accent: accent,
      values: [BannerTileValue(tally.count, (v) => '${v.round()}')],
      detail: text,
      semanticsLabel: l10n.finDashTileA11y(label, '${tally.count}', text),
      headArrow: true,
      pressable: true,
      selected: selected,
      fitLabel: true,
      onTap: onTap,
    );
  }

  /// Une tuile de montants, une devise par ligne.
  static Widget moneyTile(
    AppLocalizations l10n, {
    required IconData icon,
    required String label,
    required Color accent,
    required Map<String, int> amounts,
    required String detail,
    bool keepZero = false,
    String fallbackCurrency = 'USD',
  }) {
    final shown = {
      for (final MapEntry(:key, :value) in amounts.entries)
        if (value != 0 || keepZero) key: value,
    };
    if (shown.isEmpty) shown[fallbackCurrency] = 0;
    return BannerTile(
      icon: icon,
      label: label,
      accent: accent,
      values: [
        for (final MapEntry(:key, :value) in shown.entries)
          BannerTileValue(
            value,
            (v) => PayrollPaymentLabels.money(
              // Le compteur passe par des montants ronds.
              v == value ? value : (v / 100).round() * 100,
              key,
            ),
          ),
      ],
      detail: detail,
      headArrow: true,
      fitLabel: true,
      semanticsLabel: l10n.finDashTileA11y(
        label,
        PayrollPaymentLabels.amounts(shown, empty: '0'),
        detail,
      ),
    );
  }
}
