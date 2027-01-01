import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_online.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrear_details.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrear_gesture_form.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrears_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un arriéré créé à la main : ce qu'il est, ses preuves, son histoire, et les
/// gestes que le compte peut y faire. Rend la couleur de l'éclat de sa ligne
/// après un geste accepté.
class PayrollManualArrearDialog extends StatefulWidget {
  final String arrearId;

  /// Les salaires et les droits au moment de l'ouverture ; les arriérés, eux,
  /// se relisent dans le [PayrollBookCubit].
  final PayrollPaymentContext payments;

  const PayrollManualArrearDialog({
    super.key,
    required this.arrearId,
    required this.payments,
  });

  @override
  State<PayrollManualArrearDialog> createState() =>
      _PayrollManualArrearDialogState();
}

class _PayrollManualArrearDialogState extends State<PayrollManualArrearDialog> {
  final _reason = TextEditingController();
  PayrollPaymentGestureKind? _asked;
  String? _flagCode;
  String? _error;
  bool _busy = false;
  PayrollPaymentGestureKind? _done;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  static EtTone _toneOf(PayrollPaymentGestureKind kind) => switch (kind) {
    PayrollPaymentGestureKind.approve ||
    PayrollPaymentGestureKind.reviewConform => EtTone.ok,
    PayrollPaymentGestureKind.reviewFlag => EtTone.warn,
    PayrollPaymentGestureKind.withdraw => EtTone.neutral,
    _ => EtTone.danger,
  };

  void _ask(PayrollPaymentGestureKind? kind, ManualArrear arrear) =>
      setState(() {
        _asked = kind;
        _error = null;
        // Un signalement se modifie : il repart de ce qu'il disait.
        final flag = kind == PayrollPaymentGestureKind.reviewFlag
            ? arrear.flag
            : null;
        _flagCode = flag?.code;
        _reason.text = flag?.note ?? '';
      });

  Future<void> _send(
    PayrollPaymentContext payments,
    ManualArrear arrear,
    PayrollPaymentGestureKind kind,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await context.read<PayrollBookCubit>().decide(
      payments,
      arrear,
      kind,
      reason: _reason.text,
      flagReasonCode: _flagCode,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (outcome.receipt) {
        case PayrollReceipt.accepted:
          _done = kind;
        case PayrollReceipt.sending:
          // Ce n'est pas un refus : le geste attend dans la file.
          _asked = null;
        case PayrollReceipt.refused:
          _asked = null;
          _error = l10n.payrollManualRefusedByServer;
        case null:
          _error = PayrollDebtLabels.rule(l10n, outcome.rule);
      }
    });
  }

  @override
  Widget build(BuildContext context) => HrPresenceOnline(
    builder: (context, online) =>
        BlocBuilder<PayrollBookCubit, PayrollBookState>(
          builder: (context, state) {
            final book = state.book ?? widget.payments.ledger.book;
            final arrear =
                book.manualArrear(widget.arrearId) ??
                widget.payments.ledger.book.manualArrear(widget.arrearId);
            if (arrear == null) return const SizedBox.shrink();
            return _popin(
              context,
              PayrollPaymentContext(
                ledger: PayrollPaymentLedger(
                  widget.payments.ledger.snapshot,
                  book,
                ),
                rights: widget.payments.rights,
                online: online,
              ),
              arrear,
            );
          },
        ),
  );

  Widget _popin(
    BuildContext context,
    PayrollPaymentContext payments,
    ManualArrear arrear,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final asked = _asked;
    final done = _done;
    final snapshot = payments.ledger.snapshot;
    return KubaPopin(
      width: AppDimensions.payrollDialogWidth,
      locked: _busy || done != null,
      unsaved: asked != null && _reason.text.trim().isNotEmpty,
      overtitle:
          '${PayrollDebtLabels.nature(l10n, arrear.nature).label} · '
          '${PayrollManualArrearsTable.reference(l10n, arrear)}',
      title: l10n.payrollManualDialogTitle(
        PayrollLabels.money(arrear.totalInCents, arrear.currency),
        PayrollManualArrearsTable.agents(l10n, snapshot, arrear),
      ),
      overlay: done == null
          ? null
          : EtConfirmOverlay(
              label: PayrollDebtLabels.gesture(l10n, done),
              tone: _toneOf(done),
              cross: _toneOf(done) == EtTone.danger,
              onDone: () => Navigator.of(context).pop(_toneOf(done).strong),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (asked == null)
            PayrollManualArrearDetails(arrear: arrear, snapshot: snapshot)
          else
            PayrollManualArrearGestureForm(
              kind: asked,
              arrear: arrear,
              reason: _reason,
              flagReasons: snapshot.settings.payments.activeFlagReasons,
              flagCode: _flagCode,
              onFlagCode: (code) => setState(() => _flagCode = code),
              onChanged: () => setState(() {}),
            ),
          if (_error case final error?)
            Semantics(
              liveRegion: true,
              child: PayrollTone.alert.notice(error, icon: Icons.error_outline),
            ),
          if (asked == null && _isOffline(payments, arrear))
            PayrollTone.submitted.notice(
              l10n.payrollManualRuleOffline,
              icon: Icons.cloud_off_outlined,
            ),
        ],
      ),
      actions: asked == null
          ? [
              KubaButton(
                tone: KubaButtonTone.outline,
                label: l10n.payrollClose,
                onPressed: () => Navigator.of(context).pop(),
              ),
              ..._gestures(l10n, payments, arrear),
            ]
          : [
              KubaButton(
                tone: KubaButtonTone.outline,
                label: l10n.payrollManualBack,
                onPressed: _busy ? null : () => _ask(null, arrear),
              ),
              KubaButton(
                tone: _toneOf(asked) == EtTone.danger
                    ? KubaButtonTone.danger
                    : KubaButtonTone.primary,
                label: PayrollManualArrearGestureForm.confirm(l10n, asked),
                busy: _busy,
                onPressed: _canSend(asked)
                    ? () => _send(payments, arrear, asked)
                    : null,
              ),
            ],
    );
  }

  bool _canSend(PayrollPaymentGestureKind kind) =>
      (!kind.needsReason ||
          PayrollPaymentGestureKind.isReasonValid(_reason.text)) &&
      (!kind.needsFlagReason || _flagCode != null);

  static const _offered = [
    PayrollPaymentGestureKind.withdraw,
    PayrollPaymentGestureKind.cancelDeclaration,
    PayrollPaymentGestureKind.reviewFlag,
    PayrollPaymentGestureKind.reviewConform,
    PayrollPaymentGestureKind.reject,
    PayrollPaymentGestureKind.approve,
  ];

  PayrollActionGate _gate(
    PayrollPaymentGestureKind kind,
    PayrollPaymentContext payments,
    ManualArrear arrear,
  ) => ManualArrearPolicy.gate(
    kind,
    arrear,
    rights: payments.rights,
    online: payments.online,
    inUse: payments.ledger.isInUse(arrear),
  );

  bool _isOffline(PayrollPaymentContext payments, ManualArrear arrear) =>
      _offered.any(
        (kind) => _gate(kind, payments, arrear) == PayrollActionGate.offline,
      );

  /// Un geste sans objet ou interdit se cache ; en vol ou hors ligne, il se
  /// grise.
  List<Widget> _gestures(
    AppLocalizations l10n,
    PayrollPaymentContext payments,
    ManualArrear arrear,
  ) => [
    for (final kind in _offered)
      if (_gate(kind, payments, arrear) case final gate
          when gate != PayrollActionGate.notApplicable &&
              gate != PayrollActionGate.forbidden)
        KubaButton(
          tone: switch (kind) {
            PayrollPaymentGestureKind.approve ||
            PayrollPaymentGestureKind.reviewConform => KubaButtonTone.primary,
            PayrollPaymentGestureKind.reviewFlag => KubaButtonTone.caution,
            _ => KubaButtonTone.outline,
          },
          label: PayrollManualArrearGestureForm.ask(
            l10n,
            kind,
            again: arrear.reviewStatus == PayrollReviewStatus.flagged,
          ),
          onPressed: gate == PayrollActionGate.allowed && !_busy
              ? () => _ask(kind, arrear)
              : null,
        ),
  ];
}
