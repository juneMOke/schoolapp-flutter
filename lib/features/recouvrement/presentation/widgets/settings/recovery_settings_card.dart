import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/finance_section_card.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/finance_section_header.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/settings/recovery_settings_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Réglages ▸ Frais ▸ « Recouvrement » : la règle « en ordre » que le tableau
/// de bord présélectionne (Recouvrement v3, § 1.5).
///
/// Une **présélection** seulement : l'écran l'envoie ensuite en clair, et
/// chacun peut changer de règle pour sa consultation. Le choix s'écrit en
/// ligne, sous `school.write` ; sans ce droit, la carte dit la règle en
/// vigueur sans proposer de la changer.
class RecoverySettingsCard extends StatelessWidget {
  const RecoverySettingsCard({super.key});

  static String ruleLabel(RecoveryRuleKind rule, AppLocalizations l10n) =>
      switch (rule) {
        RecoveryRuleKind.exigibleSettled =>
          l10n.recoverySettingsRuleExigibleSettled,
        _ => l10n.recoverySettingsRuleFullySettled,
      };

  static String failureMessage(Failure failure, AppLocalizations l10n) =>
      switch (failure) {
        NetworkFailure() => l10n.recoverySettingsErrorNetwork,
        UnauthorizedFailure() ||
        AuthFailure() => l10n.recoverySettingsErrorForbidden,
        _ => l10n.recoverySettingsErrorServer,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<RecoverySettingsCubit, RecoverySettingsState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == RecoverySettingsStatus.saved) {
          AppSnackBar.showSuccess(context, l10n.recoverySettingsSaved);
        }
        final failure = state.failure;
        if (state.status == RecoverySettingsStatus.failed && failure != null) {
          AppSnackBar.showError(context, failureMessage(failure, l10n));
        }
      },
      builder: (context, state) {
        final saving = state.status == RecoverySettingsStatus.saving;
        final current = state.current;
        return FinanceSectionCard(
          backgroundColor: AppColors.surfaceRaised,
          borderColor: AppColors.border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinanceSectionHeader(
                icon: Icons.rule_rounded,
                title: l10n.recoverySettingsTitle,
                subtitle: l10n.recoverySettingsSubtitle,
                accent: AppColors.bleuArdoise,
                accentSoft: AppColors.surfaceAlt,
              ),
              const SizedBox(height: AppDimensions.spacingM),
              Text(
                current == null
                    ? l10n.recoverySettingsCurrentNone
                    : l10n.recoverySettingsCurrent(ruleLabel(current, l10n)),
                style: AppTextStyles.caption.copyWith(
                  color: current == null
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                ),
              ),
              PermissionGate(
                requires: const [Perm.schoolWrite],
                child: _Editor(state: state, saving: saving),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Editor extends StatelessWidget {
  final RecoverySettingsState state;
  final bool saving;

  const _Editor({required this.state, required this.saving});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<RecoverySettingsCubit>();
    final selected = state.selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppDimensions.spacingM),
        EteeloSelectInput<RecoveryRuleKind>(
          label: l10n.recoverySettingsRuleLabel,
          items: [
            for (final rule in recoveryDefaultRuleChoices)
              EteeloSelectItem<RecoveryRuleKind>(
                value: rule,
                label: RecoverySettingsCard.ruleLabel(rule, l10n),
              ),
          ],
          value: selected,
          enabled: state.loaded && !saving,
          helperText: selected == RecoveryRuleKind.exigibleSettled
              ? l10n.recoverySettingsHintExigibleSettled
              : l10n.recoverySettingsHintFullySettled,
          onChanged: (rule) {
            if (rule != null) cubit.select(rule);
          },
        ),
        const SizedBox(height: AppDimensions.spacingM),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: state.dirty && !saving ? cubit.save : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
            ),
            icon: const Icon(Icons.save_outlined),
            label: Text(l10n.recoverySettingsSave),
          ),
        ),
      ],
    );
  }
}
