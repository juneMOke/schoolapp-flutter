import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_dossier.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_navigation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre sections d'un agent qui existe, librement accessibles. Celle
/// qui a un champ à corriger le dit.
class StaffSectionTabs extends StatelessWidget {
  final StaffAgentState state;

  /// `null` : pas encore lu, ou le compte ne voit pas les pièces.
  final StaffDossier? dossier;
  final ValueChanged<int> onTap;

  const StaffSectionTabs({
    super.key,
    required this.state,
    required this.dossier,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.hrAgentSectionsLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.border),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stacked =
                constraints.maxWidth <
                MediaQuery.textScalerOf(
                  context,
                ).scale(AppBreakpoints.formGridThreeColMin);
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, title) in StaffStepStyle.titles(
                    l10n,
                  ).indexed)
                    Expanded(child: _tab(l10n, index, title, stacked: stacked)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _tab(
    AppLocalizations l10n,
    int index,
    String title, {
    required bool stacked,
  }) {
    final current = index == state.step;
    final wrong = state.visibleErrorSteps.contains(index);
    final ink = wrong
        ? AppColors.error
        : current
        ? AppColors.terreCuite
        : AppColors.textSecondary;
    final count =
        index == StaffAgentState.documentsStep && (dossier?.isKnown ?? false)
        ? StaffDossierCount(dossier: dossier!)
        : null;
    final icon = Icon(
      wrong ? Icons.error_outline : StaffStepStyle.of(index).icon,
      size: 18,
      color: ink,
    );
    final text = Text(
      title,
      textAlign: stacked ? TextAlign.center : TextAlign.start,
      style: (stacked ? AppTypography.labelSmall : AppTypography.labelMedium)
          .copyWith(
            color: ink,
            fontWeight: current ? FontWeight.w700 : FontWeight.w500,
          ),
    );
    return Semantics(
      selected: current,
      child: EteeloActivatable(
        semanticLabel: [
          title,
          if (count != null) '${dossier!.done}/${dossier!.total}',
          if (wrong) l10n.hrAgentToFix,
        ].join(', '),
        onActivate: () => onTap(index),
        builder: (context, highlight) => ExcludeSemantics(
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.fast),
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: stacked ? AppSpacing.xs : AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: highlight.hovered ? AppColors.surfaceAlt : null,
              borderRadius: AppRadius.brLg,
              border: Border.all(
                color: highlight.focused
                    ? AppColors.bleuArdoise
                    : current
                    ? AppColors.terreCuite
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: stacked
                ? Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          icon,
                          if (count != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(child: FittedBox(child: count)),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      text,
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      icon,
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(child: text),
                      if (count != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        count,
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
