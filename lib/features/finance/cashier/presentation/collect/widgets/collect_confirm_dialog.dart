import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Vérifiez avant d'encaisser » (R9, maquette 20) : frais réglés, espèces à
/// recevoir par devise, à rendre au parent ; « Modifier » ou « Encaisser
/// {montant} ». « Encaisser » écrit ([onCollect]) dans la fenêtre :
/// « Enregistrement… », puis le tampon « Paiement encaissé » tenu (M10).
/// Rend `true` une fois encaissé.
Future<bool> showCollectConfirmDialog(
  BuildContext context, {
  required String studentName,
  required CollectPlan plan,
  CollectCash? cash,
  required Color Function(String feeKey) edgeOf,
  required Future<bool> Function() onCollect,
}) async =>
    await EteeloCardDialog.show<bool>(
      context,
      _ConfirmDialog(
        studentName: studentName,
        plan: plan,
        cash: cash,
        edgeOf: edgeOf,
        onCollect: onCollect,
      ),
    ) ??
    false;

class _ConfirmDialog extends StatefulWidget {
  final String studentName;
  final CollectPlan plan;
  final CollectCash? cash;
  final Color Function(String feeKey) edgeOf;
  final Future<bool> Function() onCollect;

  const _ConfirmDialog({
    required this.studentName,
    required this.plan,
    this.cash,
    required this.edgeOf,
    required this.onCollect,
  });

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _writing = false;
  bool _done = false;

  String get studentName => widget.studentName;
  CollectPlan get plan => widget.plan;
  MoneyBag get receive => widget.cash?.collected ?? plan.toReceive;
  int get change => widget.cash == null
      ? plan.changeCdfCents
      : widget.cash!.changeGiven?.amountInCents ?? 0;
  Color Function(String feeKey) get edgeOf => widget.edgeOf;

  Future<void> _collect() async {
    if (_writing || _done) return;
    setState(() => _writing = true);
    final ok = await widget.onCollect();
    if (!mounted) return;
    if (!ok) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = [
      for (final m in receive.entries) MoneyFormat.compact(m),
    ].join(' · ');
    final busy = _writing || _done;
    return EteeloCardDialog(
      eyebrow: l10n.finCollectConfirmOvertitle,
      uppercaseEyebrow: false,
      title: l10n.finCollectConfirmTitle,
      onSubmit: busy ? null : _collect,
      onClose: busy ? () {} : null,
      body: Stack(
        children: [
          _summary(l10n, total),
          if (_done)
            Positioned.fill(
              child: EtConfirmOverlay(
                label: l10n.finCollectDone,
                onDone: () => Navigator.of(context).pop(true),
              ),
            ),
        ],
      ),
      actions: [
        EteeloButton.secondary(
          label: l10n.finCollectEdit,
          fullWidth: false,
          onPressed: busy ? null : () => Navigator.of(context).pop(false),
        ),
        EteeloButton.primary(
          label: l10n.finCollectSubmitAmount(total),
          icon: Icons.check_circle_outline,
          fullWidth: false,
          isLoading: _writing,
          onPressed: busy ? null : _collect,
        ),
      ],
    );
  }

  Widget _summary(AppLocalizations l10n, String total) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        studentName,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      Text(
        total,
        style: AppTypography.headlineMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _Section(
        icon: Icons.layers_outlined,
        title: l10n.finCollectSettledFees,
        children: [
          for (final o in plan.outcomes)
            _Row(
              dot: edgeOf(o.line.fee.key),
              label: o.line.fee.installments.length > 1
                  ? '${o.line.fee.name} · ${o.line.installment.label}'
                  : o.line.fee.name,
              caption: o.settles
                  ? l10n.finCollectSettled
                  : l10n.finCollectPartLeft(
                      MoneyFormat.compact(
                        Money(
                          o.line.remainingCents - o.allocationCents,
                          o.line.feeCurrency,
                        ),
                      ),
                    ),
              captionInk: o.settles
                  ? AppColors.feeStatusPaid
                  : AppColors.feeStatusPartial,
              amount: MoneyFormat.compact(
                Money(o.allocationCents, o.line.feeCurrency),
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      _Section(
        icon: Icons.payments_outlined,
        title: l10n.finCollectCashToReceive,
        children: [
          for (final m in receive.entries)
            _Row(
              label: m.currency == CurrencyCode.usd
                  ? l10n.finCollectInDollars
                  : l10n.finCollectInFrancs,
              amount: MoneyFormat.compact(m),
            ),
          if (change > 0)
            _Row(
              label: l10n.finCollectToGiveBack,
              amount: MoneyFormat.compact(Money(change, CurrencyCode.cdf)),
              amountInk: AppColors.terreCuite,
            ),
        ],
      ),
    ],
  );
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _Section({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: AppDimensions.detailMiniIconSize,
              color: AppColors.bleuArdoise,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        for (final c in children) ...[const Divider(height: AppSpacing.md), c],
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
  final Color amountInk;

  const _Row({
    this.dot,
    required this.label,
    this.caption,
    this.captionInk,
    required this.amount,
    this.amountInk = AppColors.textPrimary,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (dot case final c?) ...[
        DecoratedBox(
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          child: const SizedBox.square(
            dimension: AppDimensions.finBillAccountDayDot,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            if (caption case final c?)
              Text(
                c,
                style: AppTypography.labelSmall.copyWith(color: captionInk),
              ),
          ],
        ),
      ),
      Text(
        amount,
        style: AppTypography.labelLarge.copyWith(
          color: amountInk,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}
