import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_circuit_row.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_register.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// « Dans le circuit de dépense · N » : les avances demandées et pas encore
/// décaissées — à valider, puis à décaisser. Elles se tranchent ici comme
/// dans Dépenses ▸ Validations (spec §10) : ce sont les mêmes gestes de la
/// même dépense.
class PayrollAdvanceCircuitBlock extends StatelessWidget {
  final PayrollAdvancesRegister register;

  const PayrollAdvanceCircuitBlock({super.key, required this.register});

  @override
  Widget build(BuildContext context) {
    final requests = register.circuit;
    if (requests.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    // La file appartient aux Dépenses : à qui peut l'ouvrir.
    final canOpenQueue = canAccessSubMenu(
      MenuConstants.expenseQueueId,
      PermissionGate.maybeBlocOf(context)?.state.permissions,
    );
    return PayrollSectionCard(
      icon: Icons.approval_outlined,
      tone: AppColors.gestureWarn,
      title: l10n.payrollAdvanceCircuitTitle(requests.length),
      subtitle: l10n.payrollLoansCircuitHint(
        register.inStatus(ExpenseStatus.pending).length,
        register.inStatus(ExpenseStatus.approved).length,
      ),
      trailing: canOpenQueue
          ? KubaButton(
              tone: KubaButtonTone.outline,
              height: AppDimensions.minTouchTarget,
              label: l10n.payrollAdvanceCircuitOpen,
              icon: Icons.fact_check_outlined,
              onPressed: () => context.go(
                AppRoutesNames.homeSubMenuPath(MenuConstants.expenseQueueId),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, request) in requests.indexed) ...[
            if (i > 0)
              const Divider(height: AppSpacing.lg, color: AppColors.border),
            PayrollAdvanceCircuitRow(
              key: ValueKey(request.expenseId),
              snapshot: register.snapshot,
              request: request,
            ),
          ],
        ],
      ),
    );
  }
}
