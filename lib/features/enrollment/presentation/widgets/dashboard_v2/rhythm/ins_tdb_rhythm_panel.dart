import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_chart.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_rhythm_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_rhythm_labels.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/enrollment_dashboard_error_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/rhythm/ins_tdb_period_picker.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/rhythm/ins_tdb_rhythm_legend.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/rhythm/ins_tdb_rhythm_side.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _toneSoftPercent = 12;

/// Les teintes du rythme : nouveaux en bleu ardoise, anciens en vert ; les
/// tranches passées adoucies, celle d'aujourd'hui pleine (maquette) ; la
/// courbe de l'effectif en terre cuite.
const List<Color> insTdbRhythmLegendColors = [
  AppColors.bleuArdoise,
  AppColors.vertSavane,
];
final List<Color> insTdbRhythmColors = [
  for (final c in insTdbRhythmLegendColors)
    c.withValues(alpha: AppDimensions.insTdbRhythmPastAlpha),
];

/// D · Rythme des inscriptions (R7) : la seule partie soumise à la période
/// (A3). Dès 760, graphique à gauche et chiffres à droite (300 dp) ; en
/// dessous, période en menu, chiffres sous le graphique.
class InsTdbRhythmPanel extends StatelessWidget {
  final bool compact;
  final DateTime? yearStart;
  final ValueChanged<RhythmPeriod> onPeriod;
  final ValueChanged<EnrollmentRhythm> onSeeAll;
  final VoidCallback onRetry;

  const InsTdbRhythmPanel({
    super.key,
    required this.compact,
    required this.onPeriod,
    required this.onSeeAll,
    required this.onRetry,
    this.yearStart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const tone = AppColors.bleuProfond;
    return BlocBuilder<EnrollmentRhythmCubit, EnrollmentRhythmState>(
      builder: (context, state) {
        final rhythm = state.rhythm;
        return LayoutBuilder(
          builder: (context, constraints) {
            // Le segmenté va à côté du titre s'il y laisse de la place ;
            // sinon il passe dessous, comme le menu (texte ×1,3).
            final beside =
                !compact &&
                constraints.maxWidth -
                        AppDimensions.rtbPanelPaddingH * 2 -
                        AppDimensions.insTdbRhythmHeadMin >=
                    InsTdbPeriodPicker.segmentedWidth(context);
            final picker = InsTdbPeriodPicker(
              period: state.period,
              menu: compact,
              shown: rhythm == null ? null : (from: rhythm.from, to: rhythm.to),
              onChanged: onPeriod,
            );
            return ResultsPanel(
              icon: Icons.trending_up,
              tone: tone,
              toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
              title: l10n.insTdbRhythmTitle,
              subtitle: rhythm == null
                  ? null
                  : InsTdbRhythmLabels.subtitle(rhythm, l10n),
              action: beside ? picker : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!beside) ...[
                    picker,
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  InsTdbPeriodRange(
                    period: state.period,
                    yearStart: yearStart,
                    onChanged: onPeriod,
                  ),
                  _body(context, state, l10n),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    EnrollmentRhythmState state,
    AppLocalizations l10n,
  ) {
    final rhythm = state.rhythm;
    if (rhythm == null) {
      final failure = state.failure;
      if (failure != null) {
        return EnrollmentDashboardErrorState(
          failure: failure,
          onRetry: onRetry,
        );
      }
      return const EteeloSkeletonBox(
        height: AppDimensions.insTdbRhythmChartHeight,
        borderRadius: AppRadius.brMd,
      );
    }
    final chart = _chart(rhythm, l10n);
    final side = InsTdbRhythmSide(
      rhythm: rhythm,
      onSeeAll: () => onSeeAll(rhythm),
    );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chart,
          const SizedBox(height: AppSpacing.lg),
          side,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: chart),
        const SizedBox(width: AppSpacing.xl),
        SizedBox(width: AppDimensions.insTdbRhythmSide, child: side),
      ],
    );
  }

  Widget _chart(EnrollmentRhythm r, AppLocalizations l10n) {
    final unknown = r.unknownHour?.total ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              l10n.insTdbRhythmEmpty,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        StackedBarLineChart(
          // Survol ou toucher d'une barre : les autres pâlissent (M5).
          dimOthersOnHover: true,
          slots: [
            for (final b in r.buckets)
              StackedBarLineSlot(
                label: InsTdbRhythmLabels.slot(b, r, l10n),
                segments: [
                  b.enrolled.newStudents.toDouble(),
                  b.enrolled.formerStudents.toDouble(),
                ],
                lineValue: b.headcountAtEnd.toDouble(),
              ),
          ],
          segmentColors: insTdbRhythmColors,
          currentSegmentColors: insTdbRhythmLegendColors,
          currentIndex: r.currentIndex,
          lineColor: AppColors.terreCuite,
          accentColor: AppColors.terreCuite,
          tooltipLines: (i) =>
              InsTdbRhythmLabels.tooltip(r.buckets[i], r, l10n),
          minHeight: compact
              ? AppDimensions.insTdbRhythmChartHeightCompact
              : AppDimensions.insTdbRhythmChartHeight,
          semanticsLabel: l10n.insTdbChartA11y(
            formatCount(r.totals.total),
            formatCount(r.buckets.isEmpty ? 0 : r.buckets.last.headcountAtEnd),
          ),
        ),
        if (unknown > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.insTdbUnknownHour(unknown, formatCount(unknown)),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        const InsTdbRhythmLegend(),
      ],
    );
  }
}
