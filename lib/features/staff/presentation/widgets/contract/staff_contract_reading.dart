import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_change.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_timeline.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_texts.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_info_line.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_read_value.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le contrat en vigueur, en lecture : son statut, puis ce qu'il paie si le
/// compte y a droit.
class StaffContractReading extends StatelessWidget {
  final StaffAgentState state;
  final String today;

  const StaffContractReading({
    super.key,
    required this.state,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final periods = state.member?.contracts ?? const [];
    final contract = StaffContractChanges.currentAt(state.contracts, today);
    final kind = StaffContractTimeline.currentAt(periods, today)?.kind;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kind == null)
          Text(
            state.rights.payWrite
                ? l10n.hrAgentNoContract
                : l10n.hrAgentNoContractRead,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else ...[
          _KindBanner(kind: kind),
          const SizedBox(height: AppSpacing.md),
          if (!state.rights.payRead)
            StaffInfoLine(l10n.hrAgentAmountsHidden)
          else if (contract == null)
            StaffInfoLine(l10n.hrAgentAmountsMissing)
          else
            StaffFieldGrid(columns: 3, children: _values(l10n, contract)),
        ],
        StaffInfoLine(l10n.hrAgentPayrollInfo),
      ],
    );
  }

  List<Widget> _values(AppLocalizations l10n, StaffContract contract) => [
    if (contract.kind == StaffContractKind.vacataire)
      StaffReadValue(
        label: l10n.hrAgentMode,
        value: contract.payMode == null
            ? null
            : StaffContractTexts.mode(l10n, contract.payMode!),
      ),
    if (contract.kind == StaffContractKind.conventionne) ...[
      StaffReadValue(
        label: l10n.staffFieldSecope,
        value: contract.secopeNumber,
        mono: true,
      ),
      StaffReadValue(
        label: l10n.hrAgentBonus,
        value: StaffContractTexts.bonus(contract),
      ),
    ] else
      StaffReadValue(
        label: StaffContractTexts.amountLabel(
          l10n,
          contract.kind,
          contract.payMode,
        ),
        value: StaffContractTexts.amount(l10n, contract),
      ),
    StaffReadValue(
      label: l10n.hrAgentEffectiveFrom,
      value: formatIsoDay(contract.effectiveFrom),
    ),
    if (contract.endsOn case final end?)
      StaffReadValue(label: l10n.hrAgentEndsOn, value: formatIsoDay(end)),
  ];
}

class _KindBanner extends StatelessWidget {
  final StaffContractKind kind;

  const _KindBanner({required this.kind});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = StaffContractTone.of(kind);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gridGap),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: tone.outline),
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.staffRowIcon,
            height: AppDimensions.staffRowIcon,
            decoration: BoxDecoration(
              color: tone.color,
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(tone.icon, size: 22, color: AppColors.textOnDark),
          ),
          const SizedBox(width: AppSpacing.gridGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StaffContractTexts.title(l10n, kind),
                  style: AppTypography.titleSmall.copyWith(color: tone.ink),
                ),
                Text(
                  StaffContractTexts.phrase(l10n, kind),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
