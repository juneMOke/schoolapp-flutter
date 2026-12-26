import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ÉTAPE 1 SUR 4  Identité & contacts — Qui est l'agent… » ; hors création,
/// les sections ne se comptent pas : le titre et sa phrase seuls.
class StaffSectionTitle extends StatelessWidget {
  final StaffAgentState state;

  const StaffSectionTitle({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final step = state.step;
    return MergeSemantics(
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (state.isCreating)
            Text(
              l10n
                  .hrAgentStepOf(step + 1, StaffAgentState.stepCount)
                  .toUpperCase(),
              style: AppTypography.eyebrow.copyWith(
                color: StaffStepStyle.of(step).color,
              ),
            ),
          Semantics(
            header: true,
            child: Text(
              StaffStepStyle.titles(l10n)[step],
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '— ${StaffStepStyle.phrase(l10n, step)}',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
