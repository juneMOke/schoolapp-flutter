import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/payout/payout_editor.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'enregistrement a donné : les agents écrits, et le premier refus.
typedef PaymentPayoutResult = ({Set<String> saved, String? problem});

/// Enregistrer les versements d'un paiement (R12). On enregistre ceux qui sont
/// payés, à son rythme : « 5 sur 12 ». Rend `true` si des versements sont
/// écrits.
class PaymentDisbursePopin extends StatefulWidget {
  final PayrollPaymentEntry entry;
  final PayrollSnapshot snapshot;
  final String Function(String staffMemberId) nameOf;

  /// Le solde des espèces disponible ; `null` : inconnu.
  final int? cashInCents;
  final Future<PaymentPayoutResult> Function(PayrollPayoutPlan plan) onSave;
  final Widget? sheetButton;

  const PaymentDisbursePopin({
    super.key,
    required this.entry,
    required this.snapshot,
    required this.nameOf,
    required this.cashInCents,
    required this.onSave,
    this.sheetButton,
  });

  static Future<bool> show(
    BuildContext context,
    PaymentDisbursePopin popin,
  ) async => await showKubaPopin<bool>(context, popin) ?? false;

  @override
  State<PaymentDisbursePopin> createState() => _PaymentDisbursePopinState();
}

class _PaymentDisbursePopinState extends State<PaymentDisbursePopin> {
  late PayrollPayoutPlan _plan = PayrollPayoutPlan(
    rows: [
      for (final line in widget.entry.lines)
        if (line.remainingInCents > 0)
          PayrollPayoutRow.of(
            widget.snapshot,
            staffMemberId: line.staffMemberId,
            amountInCents: line.remainingInCents,
            plannedMode: line.line?.plannedMode,
          ),
    ],
  );
  bool _saving = false;
  bool _anySaved = false;
  int? _stamp;
  String? _problem;

  Future<void> _save() async {
    if (_saving || !_plan.canSave) return;
    setState(() {
      _saving = true;
      _problem = null;
    });
    final l10n = AppLocalizations.of(context)!;
    final sent = _plan.checked;
    final result = await widget.onSave(_plan);
    if (!mounted) return;
    final missed = [
      for (final row in sent)
        if (!result.saved.contains(row.staffMemberId)) row,
    ];
    setState(() {
      _saving = false;
      _anySaved = _anySaved || result.saved.isNotEmpty;
      if (missed.isEmpty) {
        _stamp = _plan.checkedInCents;
        return;
      }
      _problem = [
        ?result.problem,
        if (result.saved.isNotEmpty)
          l10n.payrollPaymentsPayPartial(
            '${result.saved.length}',
            sent.length,
            missed.map((row) => widget.nameOf(row.staffMemberId)).join(', '),
          ),
      ].join(' ');
      _plan = PayrollPayoutPlan(
        commonReferences: _plan.commonReferences,
        rows: [
          for (final row in _plan.rows)
            if (!result.saved.contains(row.staffMemberId)) row,
        ],
      );
    });
  }

  void _leave() {
    if (mounted && (ModalRoute.of(context)?.isActive ?? false)) {
      Navigator.of(context).pop(_anySaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entry = widget.entry;
    String money(int cents) =>
        PayrollPaymentLabels.money(cents, entry.currency);
    final count = _plan.checked.length;
    final cash = widget.cashInCents;
    final short = cash != null && (_plan.needs[PayoutMode.cash] ?? 0) > cash;
    final total = entry.lines.length;
    return KubaPopin(
      overtitle:
          '${l10n.payrollPaymentsPayEyebrow} · '
          '${PayrollPaymentLabels.reference(l10n, entry)}',
      title: l10n.payrollPaymentsPayTitle(
        money(_plan.rows.fold(0, (sum, row) => sum + row.amountInCents)),
        l10n.payrollPaymentsAgentsCount(_plan.rows.length),
      ),
      head: [
        Text(
          l10n.payrollPaymentsPayProgress(
            '${total - _plan.rows.length}',
            total,
          ),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
      width: AppDimensions.payDisburseWidth,
      locked: _saving || _stamp != null,
      unsaved: count > 0,
      onSubmit: _plan.canSave ? () => unawaited(_save()) : null,
      overlay: _stamp == null
          ? null
          : EtConfirmOverlay(
              label: l10n.payrollPaymentsPayStamp(money(_stamp!)),
              onDone: _leave,
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (short) EteeloNotice.warning(l10n.payrollPaymentsPayCashShort),
          if (_problem case final problem?)
            Semantics(liveRegion: true, child: EteeloNotice.error(problem)),
          PayoutEditor(
            plan: _plan,
            currency: entry.currency,
            nameOf: widget.nameOf,
            onChanged: (plan) => setState(() => _plan = plan),
          ),
        ],
      ),
      actions: [
        ?widget.sheetButton,
        KubaButton(
          label: _anySaved
              ? l10n.payrollPaymentsClose
              : l10n.payrollPaymentsCancel,
          tone: KubaButtonTone.outline,
          onPressed: _saving
              ? null
              : () => Navigator.of(context).pop(_anySaved),
        ),
        KubaButton(
          label: count == 0
              ? l10n.payrollPaymentsPayConfirmNone
              : l10n.payrollPaymentsPayConfirm(
                  l10n.payrollPaymentsAgentsCount(count),
                  money(_plan.checkedInCents),
                ),
          icon: Icons.payments_outlined,
          busy: _saving,
          onPressed: _plan.canSave ? () => unawaited(_save()) : null,
        ),
      ],
    );
  }
}
