import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « L'année mois par mois » : une colonne par mois — à l'heure, retards,
/// absences. Toucher un mois l'ouvre ; à venir ou vide, il reste en pointillé.
class AgentWindowYear extends StatelessWidget {
  final HrAttendanceAgentYear year;

  const AgentWindowYear({super.key, required this.year});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceFicheCubit>();
    return AgentWindowCard(
      icon: Icons.grid_view_outlined,
      title: l10n.hrPresFileYearTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              // Sous cette largeur, un mois ne serait plus touchable au
              // doigt : l'année défile de côté.
              final least = AppDimensions.minTouchTarget * year.months.length;
              final row = Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (index, month) in year.months.indexed)
                    Expanded(
                      child: AgentWindowYearBar(
                        month: month,
                        index: index,
                        onTap: month.isOpenable
                            ? () => cubit.openMonth(month.month)
                            : null,
                      ),
                    ),
                ],
              );
              if (box.maxWidth >= least) return row;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: least, child: row),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.hrPresFileYearHint,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    );
  }
}

class AgentWindowYearBar extends StatelessWidget {
  final HrAttendanceMonthSummary month;
  final int index;
  final VoidCallback? onTap;

  const AgentWindowYearBar({
    super.key,
    required this.month,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final presence = month.presenceRatePct;
    final late = month.lateRatePct ?? 0;
    final name = HrPresenceFileLabels.monthTitle(dates, month.month);
    final caption = AppTypography.labelSmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Semantics(
      button: onTap != null,
      label: presence == null
          ? l10n.hrPresFileYearBarEmpty(name)
          : l10n.hrPresFileYearBar(
              name,
              presence,
              late,
              month.absenceRatePct ?? 100 - presence,
            ),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Column(
            children: [
              if (presence != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$presence%',
                    style: caption.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.hrPresFileBarMaxWidth,
                ),
                child: presence == null
                    ? const CustomPaint(
                        foregroundPainter: DashedRRectPainter(
                          color: AppColors.borderStrong,
                          borderRadius: AppRadius.brSm,
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: AppDimensions.hrPresFileBarEmpty,
                        ),
                      )
                    : EtRiseIn(
                        delay: AppMotion.dashBarStagger * index,
                        child: _bar(presence, late),
                      ),
              ),
              const SizedBox(height: AppSpacing.tight),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  HrPresenceFileLabels.capitalized(
                    HrPresenceFileLabels.shortMonth(l10n, month.month),
                  ),
                  style: caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// De bas en haut : à l'heure, en retard, absent. Les retards comptent dans
  /// la présence.
  static Widget _bar(int presence, int late) {
    final parts = [
      (100 - presence, AppColors.presenceMarkAbsent),
      (late.clamp(0, presence), AppColors.presenceMarkLate),
      (presence - late.clamp(0, presence), AppColors.presenceMarkPresent),
    ];
    return ClipRRect(
      borderRadius: AppRadius.brSm,
      child: SizedBox(
        height: AppDimensions.hrPresFileBar,
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (share, color) in parts)
              if (share > 0)
                Expanded(
                  flex: share,
                  child: ColoredBox(color: color),
                ),
          ],
        ),
      ),
    );
  }
}
