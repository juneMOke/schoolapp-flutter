import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_bloc.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_event.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_saisie_state.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_labels.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_eleve_name.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_bulletin_header_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de l'élève courant : identité, chiffres et passage à l'élève
/// voisin. Sur téléphone, les chiffres passent sous l'identité.
class CoteBulletinHeader extends StatelessWidget {
  final String classroomName;

  /// L'élève change au clavier ou au bouton : la grille reprend le focus.
  final VoidCallback? onStepped;

  const CoteBulletinHeader({
    super.key,
    required this.classroomName,
    this.onStepped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CoteSaisieBloc, CoteSaisieState>(
      buildWhen: (previous, current) => current is CoteSaisieReady,
      builder: (context, state) {
        if (state is! CoteSaisieReady) return const SizedBox.shrink();
        final eleve = state.currentEleve;
        final calc = state.current;
        final rank = state.ranking.rangs[state.currentId];
        final percent = calc.pct;
        final subtitle = l10n.coteHeaderSubtitle(
          classroomName,
          CoteLabels.scope(l10n, state.classe, state.scope, state.columns),
          state.currentIndex + 1,
          state.eleves.length,
        );
        final identity = Row(
          children: [
            PersonAvatar(
              firstName: eleve.firstName,
              lastName: eleve.lastName,
              personId: eleve.studentId,
              size: AppDimensions.coteHeaderAvatar,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  EteeloOverflowText(
                    eleve.displayName,
                    style: AppTypography.coteHeaderName.copyWith(
                      color: AppColors.textOnDark,
                    ),
                  ),
                  EteeloOverflowText(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textOnDark.withValues(alpha: 0.7),
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
        // Au doigt, la cible déborde du bouton dessiné : l'écart le compte.
        final overflow =
            (pointerTarget(context, AppDimensions.coteHeaderStep) -
                AppDimensions.coteHeaderStep) /
            2;
        final kpis = Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm - overflow,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CoteHeaderKpi(
              value: percent == null ? '—' : l10n.cotePercent(percent),
              label: calc.provisoire && percent != null
                  ? l10n.coteKpiProvisional
                  : l10n.coteKpiPercent,
              valueColor: AppColors.orDoux,
            ),
            CoteHeaderKpi(
              value: l10n.coteRankNone,
              rank: rank,
              label: rank == null
                  ? l10n.coteRankNoneLong
                  : l10n.coteKpiRankOf(state.ranking.classes),
            ),
            CoteHeaderKpi(
              value: '${calc.filled}/${calc.cells}',
              label: l10n.coteKpiFilled,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (overflow == 0) const SizedBox(width: AppSpacing.xs),
                CoteStepButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: l10n.coteStudentPrevious,
                  onPressed: state.hasPrevious
                      ? () => _step(context, -1)
                      : null,
                ),
                if (overflow == 0) const SizedBox(width: AppSpacing.tight),
                CoteStepButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: l10n.coteStudentNext,
                  onPressed: state.hasNext ? () => _step(context, 1) : null,
                ),
              ],
            ),
          ],
        );
        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
            ),
          ),
          child: Stack(
            children: [
              const KubaPatternLayer(),
              LayoutBuilder(
                builder: (context, constraints) {
                  // Les chiffres et les flèches prennent environ 440 dp : en deçà
                  // d'une colonne d'identité lisible, ils passent dessous.
                  final stacked =
                      constraints.maxWidth <
                      AppBreakpoints.coteBulletinHeaderRowMin *
                          MediaQuery.textScalerOf(context).scale(1);
                  return Padding(
                    padding: stacked
                        ? EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppDimensions.coteHeaderPaddingStacked,
                            AppSpacing.lg,
                            AppDimensions.coteHeaderPaddingStacked - overflow,
                          )
                        : const EdgeInsets.symmetric(
                            horizontal: AppDimensions.coteHeaderPadding,
                            vertical: AppSpacing.lg,
                          ),
                    child: stacked
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              identity,
                              const SizedBox(height: AppSpacing.md),
                              kpis,
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(child: identity),
                              const SizedBox(width: AppSpacing.md),
                              kpis,
                            ],
                          ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _step(BuildContext context, int delta) {
    context.read<CoteSaisieBloc>().add(CoteStudentStepped(delta));
    onStepped?.call();
  }
}
