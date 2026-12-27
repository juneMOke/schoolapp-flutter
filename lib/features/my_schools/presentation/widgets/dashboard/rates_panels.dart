import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/my_schools_dimensions.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/totals_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Recouvrement par école » et « Réussite par école » : le meilleur en haut,
/// le trait à l'objectif, une barre ouvre la fiche.
class RatesPanels extends StatelessWidget {
  final SchoolsDashboard dashboard;
  final Map<String, SchoolLook> looks;
  final ValueChanged<String> onSheet;

  const RatesPanels({
    super.key,
    required this.dashboard,
    required this.looks,
    required this.onSheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recoveryGoal = dashboard.thresholds['recovery']?.good;
    final successGoal = dashboard.thresholds['success']?.good;
    final withoutSealed = dashboard.schools
        .where((s) => s.results != null && s.results!.successPercent == null)
        .length;
    final panels = [
      if (dashboard.schools.any((s) => s.recovery != null))
        ResultsPanel(
          icon: Icons.toll_outlined,
          tone: SchoolTint.plum.start,
          toneSoft: SchoolTint.plum.start.withValues(alpha: 0.1),
          title: l10n.msRecoveryTitle,
          subtitle: recoveryGoal == null
              ? null
              : l10n.msRecoveryLead('${recoveryGoal.round()}'),
          child: _bars(_recovery(), recoveryGoal, l10n),
        ),
      if (dashboard.schools.any((s) => s.results != null))
        ResultsPanel(
          icon: Icons.workspace_premium_outlined,
          tone: AppColors.terreCuite,
          toneSoft: AppColors.terreCuiteSoft,
          title: l10n.msSuccessTitle,
          subtitle: [
            l10n.msSuccessLead,
            if (withoutSealed > 0) l10n.msWithoutSealed(withoutSealed),
          ].join(' '),
          child: _bars(_success(), successGoal, l10n),
        ),
    ];
    if (panels.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) =>
          panels.length == 1 ||
              constraints.maxWidth < MySchoolsDimensions.narrowMax
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, panel) in panels.indexed) ...[
                  if (index > 0)
                    const SizedBox(height: MySchoolsDimensions.cardGap),
                  panel,
                ],
              ],
            )
          : EqualHeightRow(
              flexes: const [1, 1],
              gap: MySchoolsDimensions.cardGap,
              children: panels,
            ),
    );
  }

  /// Une barre par monnaie quand une école a des frais dans les deux.
  List<_Rate> _recovery() => [
    for (final school in dashboard.schools)
      if (school.recovery case final recovery?)
        for (final rate in recovery.byCurrency)
          _Rate(
            school.id,
            rate.percent,
            // Le serveur juge la monnaie la plus basse ; l'autre se juge au
            // même seuil.
            rate.percent == recovery.lowest
                ? recovery.level
                : _judge(rate.percent, dashboard.thresholds['recovery']),
            suffix: recovery.byCurrency.length > 1
                ? MoneyFormat.symbolOf(rate.currency)
                : null,
          ),
  ];

  static FigureLevel? _judge(int percent, ThresholdBounds? bounds) =>
      bounds == null
      ? null
      : percent >= bounds.good
      ? FigureLevel.good
      : percent < bounds.alert
      ? FigureLevel.alert
      : FigureLevel.watch;

  List<_Rate> _success() => [
    for (final school in dashboard.schools)
      if (school.results?.successPercent case final percent?)
        _Rate(school.id, percent, school.results!.successLevel),
  ];

  Widget _bars(List<_Rate> rates, num? goal, AppLocalizations l10n) {
    final known = [
      for (final rate in rates)
        if (looks.containsKey(rate.schoolId)) rate,
    ]..sort((a, b) => b.percent.compareTo(a.percent));
    if (known.isEmpty) {
      return Text(
        l10n.msNoValue,
        style: const TextStyle(color: AppColors.textMutedAa),
      );
    }
    return Column(
      children: [
        for (final rate in known)
          _RateRow(
            look: looks[rate.schoolId]!,
            rate: rate,
            goal: goal,
            onTap: () => onSheet(rate.schoolId),
          ),
      ],
    );
  }
}

class _Rate {
  final String schoolId;
  final int percent;
  final FigureLevel? level;
  final String? suffix;

  const _Rate(this.schoolId, this.percent, this.level, {this.suffix});
}

class _RateRow extends StatelessWidget {
  final SchoolLook look;
  final _Rate rate;
  final num? goal;
  final VoidCallback onTap;

  const _RateRow({
    required this.look,
    required this.rate,
    required this.goal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = SchoolTone.ofLevel(rate.level);
    final suffix = rate.suffix;
    final label = suffix == null ? look.label : '${look.label} · $suffix';
    return Semantics(
      button: true,
      label: '$label, ${rate.percent} %, ${l10n.msSheet}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: pointerTarget(context, 31)),
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                flex: 4,
                child: SeriesKey(color: look.tint.start, label: label),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(flex: 7, child: _bar(context, tone)),
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(56),
                child: Text(
                  '${rate.percent} %',
                  textAlign: TextAlign.end,
                  style: AppTextStyles.moneyTabular.copyWith(
                    letterSpacing: 0,
                    color: tone.ink,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, SchoolTone tone) => SizedBox(
    height: 20,
    child: LayoutBuilder(
      builder: (context, constraints) => Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            height: 13,
            decoration: const BoxDecoration(
              color: AppColors.gestureNeutralSoft,
              borderRadius: AppRadius.brPill,
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: rate.percent.clamp(0, 100) / 100),
            duration: etDuration(context, AppMotion.dashBars),
            curve: AppMotion.outCurve,
            builder: (context, value, _) => Container(
              width: constraints.maxWidth * value,
              height: 13,
              decoration: BoxDecoration(
                color: tone.fill,
                borderRadius: AppRadius.brPill,
              ),
            ),
          ),
          if (goal != null)
            Positioned(
              left: constraints.maxWidth * goal! / 100 - 1,
              child: Container(
                width: 2,
                height: 20,
                color: AppColors.bleuProfond.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    ),
  );
}
