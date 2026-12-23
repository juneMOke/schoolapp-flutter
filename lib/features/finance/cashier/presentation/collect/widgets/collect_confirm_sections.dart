import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps de la vérification : « Frais réglés » (point du frais, soldée ou
/// acompte), puis « Espèces à recevoir » par devise et le rendu.
class CollectConfirmSections extends StatelessWidget {
  final CollectPlan plan;
  final MoneyBag receive;
  final int changeCdfCents;
  final Color Function(String feeKey) edgeOf;
  final bool correcting;

  const CollectConfirmSections({
    super.key,
    required this.plan,
    required this.receive,
    required this.changeCdfCents,
    required this.edgeOf,
    this.correcting = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (correcting) ...[
          CollectPopinCard(
            child: Text(
              l10n.paymentCorrectionConfirmNotice,
              style: CollectLook.text(AppColors.finDashCancel),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _Section(
          icon: Icons.layers_outlined,
          title: l10n.finCollectSettledFees,
          ruled: true,
          children: [
            for (final o in plan.outcomes)
              for (final s in o.touched) _share(l10n, o.line, s),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Section(
          icon: Icons.payments_outlined,
          title: correcting
              ? l10n.finCorrectAmount
              : l10n.finCollectCashToReceive,
          children: [
            for (final m in CollectLook.ordered(receive.entries))
              _Row(
                label: m.currency == CurrencyCode.usd
                    ? l10n.finCollectInDollars
                    : l10n.finCollectInFrancs,
                amount: MoneyFormat.compact(m),
                ink: CollectLook.ink(m.currency),
                strong: true,
              ),
            if (changeCdfCents > 0)
              _Row(
                label: l10n.finCollectToGiveBack,
                amount: MoneyFormat.compact(
                  Money(changeCdfCents, CurrencyCode.cdf),
                ),
                ink: AppColors.terreCuite,
                strong: true,
              ),
          ],
        ),
      ],
    );
  }

  /// Une ligne par tranche touchée : la répartition se vérifie avant
  /// d'écrire.
  Widget _share(AppLocalizations l10n, CollectLine line, CollectShare s) {
    final currency = line.feeCurrency;
    return _Row(
      dot: edgeOf(line.key),
      label: CollectLook.trancheTitle(line.fee, s.installment, l10n),
      caption: s.settles
          ? l10n.finCollectSettled
          : l10n.finCollectPartLeft(
              MoneyFormat.compact(Money(s.leftCents, currency)),
            ),
      captionInk: s.settles
          ? AppColors.feeStatusPaid
          : AppColors.feeStatusPartial,
      amount: MoneyFormat.compact(Money(s.cents, currency)),
      ink: CollectLook.ink(currency),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool ruled;
  final List<Widget> children;

  const _Section({
    required this.icon,
    required this.title,
    this.ruled = false,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => CollectPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: AppSpacing.lg, color: AppColors.bleuArdoise),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: CollectLook.text(
                  AppColors.financeInk,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final c in children) ...[
          if (ruled) const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: c,
          ),
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final Color? dot;
  final String label;
  final String? caption;
  final Color? captionInk;
  final String amount;
  final Color ink;
  final bool strong;

  const _Row({
    this.dot,
    required this.label,
    this.caption,
    this.captionInk,
    required this.amount,
    required this.ink,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (dot case final c?) ...[
        Container(
          width: AppSpacing.sm,
          height: AppSpacing.sm,
          decoration: BoxDecoration(
            color: c,
            borderRadius: const BorderRadius.all(
              Radius.circular(AppDimensions.finCollectControlPad),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: CollectLook.text(AppColors.financeInk)),
            if (caption case final c?)
              Text(
                c,
                style: AppTypography.labelSmall.copyWith(
                  color: captionInk,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(
        amount,
        style: strong
            ? AppTypography.titleSmall.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              )
            : CollectLook.text(ink, weight: FontWeight.w700),
      ),
    ],
  );
}
