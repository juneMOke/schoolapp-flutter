import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_validator.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_error_spot.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_editor.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_history.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_reading.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 3 · « Statut du contrat & rémunération » : la saisie quand le
/// compte pose les contrats, sinon la lecture et l'historique. Un compte sans
/// droit sur la paie ne voit aucun montant.
class StaffContractBlock extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final ValueChanged<StaffContractDraft Function(StaffContractDraft)> onChanged;

  /// Gestes sur l'historique, `null` sans le droit ou hors consultation.
  final ValueChanged<StaffContract>? onCancel;
  final ValueChanged<StaffContract>? onRetry;
  final ValueChanged<StaffContract>? onDiscard;

  const StaffContractBlock({
    super.key,
    required this.state,
    required this.today,
    required this.onChanged,
    this.onCancel,
    this.onRetry,
    this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final contract = state.contract;
    final member = state.member;
    return StaffFormBlock(
      title: l10n.hrAgentContractBlock,
      subtitle: contract == null ? null : l10n.hrAgentContractBlockHint,
      icon: Icons.account_balance_wallet_outlined,
      style: StaffStepStyle.of(2),
      children: [
        if (contract != null)
          // Sans statut, l'éditeur n'est que ses trois cartes : c'est là
          // qu'on ramène.
          StaffErrorSpot(
            wrong: state.visibleContractErrors.containsKey(
              StaffContractField.kind,
            ),
            child: StaffContractEditor(
              state: state,
              contract: contract,
              onChanged: onChanged,
            ),
          )
        else if (member == null)
          Text(
            l10n.staffInitialContractNoRight,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else ...[
          StaffContractReading(state: state, today: today),
          if (state.contracts.isNotEmpty || member.contracts.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            StaffContractHistory(
              state: state,
              today: today,
              onCancel: onCancel,
              onRetry: onRetry,
              onDiscard: onDiscard,
            ),
          ],
        ],
      ],
    );
  }
}
