import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_charges/student_charge_fee_code_l10n_extension.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste du recouvrement visée, en lecture : elle se compose au tableau de
/// bord (frais, règle, onglet, marqués), et l'éditeur la montre telle quelle.
class RecoverySelector extends StatelessWidget {
  final RecoveryAudience? audience;
  final FeeSectionTitlesState titles;

  const RecoverySelector({
    super.key,
    required this.audience,
    required this.titles,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final audience = this.audience;
    final secondary = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    if (audience == null) {
      return Text(l10n.communicationReachInvalid, style: secondary);
    }
    final fees = [
      for (final code in audience.feeCodes)
        titles.titleOf(code) ?? code.localizedFeeLabel(l10n),
    ].join(', ');
    final tab = recoveryTabLabel(l10n, audience.tab);
    final rule = recoveryRuleLabel(l10n, audience.rule);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          l10n.communicationRecoveryFees(fees),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          [
            if (tab != null) l10n.communicationRecoveryTab(tab),
            if (audience.marked) l10n.recoveryStudentsMarkedFilter,
            if (rule != null) l10n.communicationRecoveryRule(rule),
          ].join(' · '),
          style: secondary,
        ),
        Text(l10n.communicationRecoveryHint, style: secondary),
      ],
    );
  }
}

/// Le nom d'un onglet du tableau de bord, d'après sa valeur sur le fil.
String? recoveryTabLabel(AppLocalizations l10n, String wire) => switch (wire) {
  'TO_CHASE' => l10n.recoveryStudentsTabToChase,
  'PROMISED' => l10n.recoveryStudentsTabPromised,
  'IN_ORDER' => l10n.recoveryStudentsTabInOrder,
  'ALL' => l10n.recoveryStudentsTabAll,
  _ => null,
};

/// La règle « en ordre », d'après sa valeur sur le fil.
String? recoveryRuleLabel(AppLocalizations l10n, String wire) => switch (wire) {
  'SOME_PAYMENT' => l10n.recoveryStudentsRuleSomePayment,
  'FULLY_SETTLED' => l10n.recoveryStudentsRuleFullySettled,
  'AT_LEAST' => l10n.recoveryStudentsRuleAtLeast,
  'EXIGIBLE_SETTLED' => l10n.recoveryStudentsRuleExigibleSettled,
  _ => null,
};
