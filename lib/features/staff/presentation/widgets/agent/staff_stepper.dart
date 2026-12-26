import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_dossier_count.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_dossier.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre étapes d'une création : on revient librement, on n'avance qu'une
/// fois l'étape validée. À l'étroit, les titres s'effacent — celui de l'étape
/// courante est déjà au-dessus du formulaire.
class StaffStepper extends StatelessWidget {
  final StaffAgentState state;
  final ValueChanged<int> onTap;

  /// Les pièces du dossier, comptées au bout de la dernière étape ; `null` :
  /// rien à compter encore.
  final StaffDossier? dossier;

  const StaffStepper({
    super.key,
    required this.state,
    required this.onTap,
    this.dossier,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final titles = StaffStepStyle.titles(l10n);
    return LayoutBuilder(
      builder: (context, constraints) {
        final bare =
            constraints.maxWidth <
            MediaQuery.textScalerOf(
              context,
            ).scale(AppBreakpoints.formGridThreeColMin);
        return Row(
          children: [
            for (final (index, title) in titles.indexed) ...[
              if (index > 0)
                Expanded(
                  child: AnimatedContainer(
                    duration: etDuration(context, AppMotion.layout),
                    constraints: const BoxConstraints(
                      minWidth: AppDimensions.staffStepLinkMin,
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    height: 2,
                    color: index <= state.reached
                        ? AppColors.vertSavane
                        : AppColors.border,
                  ),
                ),
              _step(context, l10n, index, title, bare: bare),
            ],
          ],
        );
      },
    );
  }

  Widget _step(
    BuildContext context,
    AppLocalizations l10n,
    int index,
    String title, {
    required bool bare,
  }) {
    final current = index == state.step;
    final open = index <= state.reached;
    final wrong = state.visibleErrorSteps.contains(index);
    // La dernière étape atteinte n'est pas finie tant qu'on ne l'a pas passée.
    final done = index < state.reached && !current && !wrong;
    final counted =
        index == StaffAgentState.documentsStep && (dossier?.isKnown ?? false)
        ? dossier
        : null;
    return Semantics(
      selected: current,
      child: EteeloActivatable(
        semanticLabel: [
          l10n.hrAgentStep(index + 1),
          title,
          if (counted != null) '${counted.done}/${counted.total}',
          if (done) l10n.hrAgentStepDone,
          if (wrong) l10n.hrAgentToFix,
        ].join(', '),
        onActivate: open ? () => onTap(index) : null,
        builder: (context, highlight) => ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
              minWidth: AppDimensions.minTouchTarget,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // La pastille éclot en changeant d'état (M2, M3).
                EtRiseIn(
                  key: ValueKey((current, done, wrong)),
                  duration: AppMotion.standard,
                  offset: Offset.zero,
                  fromScale: AppMotion.staffDotFromScale,
                  curve: AppMotion.outCurve,
                  child: _dot(
                    index,
                    current: current,
                    done: done,
                    wrong: wrong,
                    focused: highlight.focused,
                  ),
                ),
                if (!bare) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.hrAgentStep(index + 1).toUpperCase(),
                        style: AppTypography.eyebrow.copyWith(
                          fontSize: 10,
                          color: AppColors.textMutedAa,
                        ),
                      ),
                      Text(
                        title,
                        style: AppTypography.labelMedium.copyWith(
                          color: current
                              ? AppColors.terreCuite
                              : wrong
                              ? AppColors.error
                              : AppColors.textSecondary,
                          fontWeight: current
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
                if (counted != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  StaffDossierCount(dossier: counted),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(
    int index, {
    required bool current,
    required bool done,
    required bool wrong,
    required bool focused,
  }) {
    final fill = current
        ? AppColors.terreCuite
        : wrong
        ? AppColors.error
        : done
        ? AppColors.vertSavane
        : AppColors.surfaceAlt;
    final ink = current || wrong ? AppColors.textOnDark : AppColors.textMutedAa;
    return SizedBox.square(
      dimension: AppDimensions.staffStepDot,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(
            color: focused
                ? AppColors.bleuArdoise
                : current || wrong || done
                ? fill
                : AppColors.border,
            width: 2,
          ),
          boxShadow: current
              ? const [
                  BoxShadow(color: AppColors.terreCuiteSoft, spreadRadius: 5),
                ]
              : null,
        ),
        child: Center(
          child: done
              ? const Icon(
                  Icons.check,
                  size: AppDimensions.staffStepCheckSize,
                  color: AppColors.textOnDark,
                )
              : MediaQuery.withNoTextScaling(
                  child: Text(
                    '${index + 1}',
                    style: AppTypography.titleSmall.copyWith(color: ink),
                  ),
                ),
        ),
      ),
    );
  }
}
