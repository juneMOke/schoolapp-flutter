import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_agent_situations.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_whatsapp_message.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Envoyer les bulletins » : les agents d'un mois verrouillé, l'un après
/// l'autre dans WhatsApp (décision Q1). La fenêtre reste ouverte et se tient à
/// jour : elle dit à qui le message a déjà été ouvert.
class PaymentPayslipsPopin extends StatelessWidget {
  final PayrollPaymentsCubit cubit;
  final ValueChanged<PayrollLine> onSend;

  const PaymentPayslipsPopin({
    super.key,
    required this.cubit,
    required this.onSend,
  });

  static Future<void> show(BuildContext context, PaymentPayslipsPopin popin) =>
      showKubaPopin<void>(context, popin);

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PayrollPaymentsCubit, PayrollPaymentsState>(
        bloc: cubit,
        buildWhen: (a, b) =>
            a.snapshot != b.snapshot || a.monthView != b.monthView,
        builder: _popin,
      );

  Widget _popin(BuildContext context, PayrollPaymentsState state) {
    final l10n = AppLocalizations.of(context)!;
    final view = state.monthView;
    final lines = view == null
        ? const <PayrollLine>[]
        : PayrollAgentSituations.ordered(state.snapshot, view.payable);
    final opened = lines
        .where((line) => _openedAt(state.snapshot, line) != null)
        .length;
    return KubaPopin(
      overtitle: l10n.payrollPaymentsSendPayslips,
      title: view == null
          ? ''
          : PayrollPaymentLabels.monthTitle(context, view.month),
      width: AppDimensions.payReasonWidth,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.payrollPaymentsSendHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.payrollPaymentsSendProgress(opened, lines.length),
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Material(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brLg,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, line) in lines.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  _AgentRow(
                    line: line,
                    name: state.nameOf(line.staffMemberId),
                    phone: PayrollWhatsappMessage.phoneOf(
                      state.snapshot,
                      line.staffMemberId,
                    ),
                    openedAt: _openedAt(state.snapshot, line),
                    onSend: () => onSend(line),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollPaymentsClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  static String? _openedAt(PayrollSnapshot snapshot, PayrollLine line) =>
      snapshot.shareTraces[PayrollSnapshot.traceKey(
        line.month,
        line.staffMemberId,
      )]?[PayrollShareChannel.whatsapp];
}

class _AgentRow extends StatelessWidget {
  final PayrollLine line;
  final String name;

  /// `null` : pas de numéro complet, rien à ouvrir.
  final String? phone;
  final String? openedAt;
  final VoidCallback onSend;

  const _AgentRow({
    required this.line,
    required this.name,
    required this.phone,
    required this.openedAt,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final opened = openedAt;
    final detail = phone == null
        ? l10n.payrollPayslipNoPhone
        : opened == null
        ? PayrollLabels.money(line.netInCents, line.currency)
        : l10n.payrollPayslipOpenedWhatsapp(PayrollLabels.day(context, opened));
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      // Sur un téléphone, le bouton passe sous le nom plutôt que de déborder.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail,
                style: AppTypography.bodySmall.copyWith(
                  color: phone == null
                      ? AppColors.error
                      : AppColors.textMutedAa,
                ),
              ),
            ],
          ),
          Semantics(
            label: name,
            child: KubaButton(
              label: opened == null
                  ? l10n.payrollPayslipWhatsapp
                  : l10n.payrollAgentWhatsappAgain,
              icon: Icons.chat_outlined,
              tone: KubaButtonTone.outline,
              quietWhenDisabled: true,
              height: AppDimensions.minTouchTarget,
              onPressed: phone == null ? null : onSend,
            ),
          ),
        ],
      ),
    );
  }
}
