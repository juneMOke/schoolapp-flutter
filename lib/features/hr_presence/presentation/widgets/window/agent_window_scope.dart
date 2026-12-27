import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_square.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Mois | Année, puis le mois et ses flèches (ou l'année scolaire).
class AgentWindowScope extends StatelessWidget {
  final HrPresenceFicheState state;

  const AgentWindowScope({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceFicheCubit>();
    final style = AppTypography.labelLarge.copyWith(
      color: AppColors.kubaBannerOn,
      fontWeight: FontWeight.w600,
    );
    final year = state.yearData?.schoolYear?.name;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Switch(yearly: state.yearly, onChanged: cubit.setYearly),
        if (state.yearly)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              year == null
                  ? l10n.hrPresFileSchoolYearBare
                  : l10n.hrPresFileYear(HrPresenceFileLabels.year(year)),
              style: style,
            ),
          )
        else
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AgentWindowSquare(
                icon: Icons.chevron_left,
                tooltip: l10n.presenceMarkPreviousMonth,
                onPressed: state.canStepBack ? () => cubit.stepMonth(-1) : null,
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Text(
                    HrPresenceFileLabels.monthTitle(
                      MaterialLocalizations.of(context),
                      state.month,
                    ),
                    style: style,
                  ),
                ),
              ),
              AgentWindowSquare(
                icon: Icons.chevron_right,
                tooltip: l10n.presenceMarkNextMonth,
                onPressed: state.isCurrentMonth
                    ? null
                    : () => cubit.stepMonth(1),
              ),
            ],
          ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  final bool yearly;
  final ValueChanged<bool> onChanged;

  const _Switch({required this.yearly, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.hrPresenceScopeA11y,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.enrollmentBannerTabTray,
          borderRadius: AppRadius.brPill,
          border: Border.all(color: AppColors.calendarBannerTileBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _option(context, l10n.hrPresFileScopeMonth, value: false),
            _option(context, l10n.hrPresFileScopeYear, value: true),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, String label, {required bool value}) {
    final selected = yearly == value;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: AppRadius.brPill,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
            minWidth: AppDimensions.minTouchTarget,
          ),
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.standard),
            margin: const EdgeInsets.all(AppSpacing.xs),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gridGap,
              vertical: AppSpacing.sm + AppSpacing.xs / 2,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.orDoux
                  : AppColors.orDoux.withValues(alpha: 0),
              borderRadius: AppRadius.brPill,
            ),
            child: Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: selected
                    ? AppColors.kubaBannerStart
                    : AppColors.kubaBannerOn,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
