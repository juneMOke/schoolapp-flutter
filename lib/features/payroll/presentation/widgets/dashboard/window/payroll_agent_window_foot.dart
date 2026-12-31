import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_whatsapp_message.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Le pied du bulletin : provisoire ou définitif, WhatsApp une fois la paie
/// validée, et le calcul détaillé.
class PayrollAgentWindowFoot extends StatelessWidget {
  final PayrollDashboard dashboard;
  final PayrollDashboardRow row;
  final VoidCallback onDetail;

  const PayrollAgentWindowFoot({
    super.key,
    required this.dashboard,
    required this.row,
    required this.onDetail,
  });

  /// `null` : paie non validée, bulletin pas encore descendu ou numéro
  /// incomplet — rien à envoyer.
  VoidCallback? _whatsapp(BuildContext context) {
    final cubit = context.read<PayrollDashboardAgentsCubit>();
    final agents = context.watch<PayrollDashboardAgentsCubit>().state;
    final phone = agents.phoneOf(row.staffMemberId);
    final own = agents.monthOf(row.staffMemberId, dashboard.month);
    if (!dashboard.isValidated || phone == null || own == null) return null;
    if (!own.isFrozen) return null;
    return () async {
      final uri = PayrollWhatsappMessage.uri(
        phone: phone,
        text: PayrollWhatsappMessage.of(
          AppLocalizations.of(context)!,
          line: own.line,
          settlement: own.settlement,
          name: agents.member(row.staffMemberId)?.firstName ?? row.fullName,
          month: PayrollLabels.month(context, dashboard.month),
          school: agents.snapshot?.school?.name ?? '',
        ),
      );
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      if (!cubit.isClosed) {
        unawaited(cubit.recordWhatsapp(dashboard.month, row.staffMemberId));
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final whatsapp = _whatsapp(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md + MediaQuery.paddingOf(context).bottom,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          Text(
            dashboard.isValidated
                ? l10n.payrollTbFinal
                : l10n.payrollTbNotFinal,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (whatsapp != null)
                KubaButton(
                  label: l10n.payrollPayslipWhatsapp,
                  icon: Icons.chat_outlined,
                  tone: KubaButtonTone.outline,
                  onPressed: whatsapp,
                ),
              KubaButton(
                label: l10n.payrollTbSeeDetail,
                icon: Icons.arrow_forward_rounded,
                tone: KubaButtonTone.secondary,
                onPressed: onDetail,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
