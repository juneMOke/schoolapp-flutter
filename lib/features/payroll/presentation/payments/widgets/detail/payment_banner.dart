import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_banner.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/banner/payments_tiles.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un paiement (R8) : retour, états, et ses quatre chiffres.
class PaymentBanner extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final double width;
  final bool sending;
  final VoidCallback onBack;

  const PaymentBanner({
    super.key,
    required this.entry,
    required this.width,
    required this.onBack,
    this.sending = false,
  });

  /// « PAI-202609-01 · préparé le … par … ».
  String _intro(BuildContext context, AppLocalizations l10n) {
    final payment = entry.payment;
    final String text;
    String? author;
    if (payment == null) {
      text = l10n.payrollPaymentsPaidOn(
        PayrollPaymentLabels.day(context, entry.day),
      );
      author = entry.history!.disbursements.firstOrNull?.authorName;
    } else {
      final gesture = PaymentSteps.gestureOf(
        payment,
        payment.isDeclaration
            ? PayrollPaymentGestureKind.declare
            : PayrollPaymentGestureKind.submit,
      );
      final at = PayrollPaymentLabels.moment(
        context,
        gesture?.at ?? payment.clientUpdatedAt,
      );
      text = payment.isDeclaration
          ? l10n.payrollPaymentsDeclaredOn(at)
          : l10n.payrollPaymentsPreparedOn(at);
      author = gesture?.authorName;
    }
    return [
      PayrollPaymentLabels.reference(l10n, entry),
      author == null || author.isEmpty
          ? text
          : l10n.payrollPaymentsByName(text, author),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return HrPresenceBanner(
      eyebrow: l10n.payrollPaymentsEyebrow,
      title: PayrollPaymentLabels.title(context, entry),
      intro: _intro(context, l10n),
      width: width,
      ledger: true,
      children: [
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            KubaBannerAction(
              label: l10n.payrollPaymentsBack,
              icon: Icons.arrow_back_rounded,
              fill: AppColors.surfaceRaised,
              ink: AppColors.financeInk,
              onPressed: onBack,
            ),
            PaymentPills(entry: entry, long: true, sending: sending),
            KubaBannerPill(
              text: entry.kind == PayrollPaymentKind.arrears
                  ? l10n.payrollPaymentsKindArrears
                  : l10n.payrollPaymentsKindSalaries,
              icon: Icons.payments_outlined,
            ),
          ],
        ),
        PaymentTileRows(width: width, tiles: _tiles(context, l10n)),
      ],
    );
  }

  List<PaymentTile> _tiles(BuildContext context, AppLocalizations l10n) {
    final payment = entry.payment;
    final paid =
        entry.status == PayrollPaymentStatus.paid ||
        entry.status == PayrollPaymentStatus.closed;
    final month = entry.month;
    final started = !paid && entry.paidInCents > 0;
    PaymentTile money(
      IconData icon,
      String label,
      Color accent,
      int cents,
      String detail, {
      int flex = 4,
    }) => (
      tile: PaymentsTiles.moneyTile(
        l10n,
        icon: icon,
        label: label,
        accent: accent,
        amounts: {entry.currency: cents},
        detail: detail,
        keepZero: true,
      ),
      flex: flex,
    );
    final agents = entry.lines.length;
    final main = money(
      Icons.payments_outlined,
      paid ? l10n.payrollPaymentsTilePaidOne : l10n.payrollPaymentsTileToPayOne,
      AppColors.orDoux,
      entry.shownInCents,
      started
          ? l10n.payrollPaymentsPayProgress('${entry.paidStaffCount}', agents)
          : payment == null || payment.sharePercent == 100
          ? l10n.payrollPaymentsTilePart
          : l10n.payrollPaymentsTilePartRounded(
              payment.sharePercent,
              PayrollPaymentLabels.money(
                payment.roundingStepInCents,
                entry.currency,
              ),
            ),
      flex: 5,
    );
    final count = (
      tile: BannerTile(
        icon: Icons.groups_outlined,
        label: l10n.payrollPaymentsTileAgents,
        accent: AppColors.finDashTileUsd,
        values: [BannerTileValue(agents, (v) => '${v.round()}')],
        detail: month == null
            ? l10n.payrollPaymentsKindArrears
            : PayrollPaymentLabels.month(context, month),
        headArrow: true,
        semanticsLabel: l10n.payrollPaymentsAgentsCount(agents),
      ),
      flex: 4,
    );
    final due = money(
      Icons.receipt_long_outlined,
      l10n.payrollPaymentsTileDue,
      AppColors.finDashTileUsd,
      entry.dueInCents,
      l10n.payrollPaymentsTileDueHint,
    );
    final left = money(
      Icons.schedule_rounded,
      l10n.payrollPaymentsTileLeft,
      AppColors.finDashTrendDownInk,
      entry.leftoverInCents,
      entry.leftoverInCents == 0
          ? l10n.payrollPaymentsNoneLeft
          : l10n.payrollPaymentsTileLeftHint,
    );
    // Au téléphone, le montant passe en tête, sur toute la largeur.
    return width < AppBreakpoints.dataTableCardsMax
        ? [main, count, due, left]
        : [count, due, main, left];
  }
}
