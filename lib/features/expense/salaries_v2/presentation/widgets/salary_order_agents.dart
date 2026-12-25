import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_agent_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les agents de l'ordre que les filtres retiennent.
class SalaryOrderAgents extends StatelessWidget {
  final SalaryOrder order;
  final List<SalaryAgent> agents;

  /// Ceux qu'on vient de payer.
  final Set<String> lit;

  /// Payé, il ne répond plus au filtre : la ligne glisse dehors.
  final bool Function(SalaryAgent agent) leaves;

  /// `null` : le compte ne verse pas.
  final void Function(SalaryAgent agent)? onPay;
  final void Function(SalaryAgent agent) onOpen;

  const SalaryOrderAgents({
    super.key,
    required this.order,
    required this.agents,
    required this.lit,
    required this.leaves,
    required this.onPay,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onPay = this.onPay;
    if (agents.isEmpty) {
      return EteeloEmptyResult(
        medallionIcon: Icons.person_search_outlined,
        label: l10n.depSalNoneMatch,
        description: l10n.depSalNoneMatchHint,
      );
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final agent in agents)
            EteeloRowLeave(
              key: ValueKey(agent.id),
              leaving: lit.contains(agent.id) && leaves(agent),
              child: SalaryAgentRow(
                order: order,
                agent: agent,
                lit: lit.contains(agent.id),
                onPay: onPay == null ? null : () => onPay(agent),
                onOpen: () => onOpen(agent),
              ),
            ),
        ],
      ),
    );
  }
}
