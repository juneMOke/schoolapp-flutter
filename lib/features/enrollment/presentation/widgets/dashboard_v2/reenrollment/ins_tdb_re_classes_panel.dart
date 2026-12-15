import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _toneSoftPercent = 12;
const int _selectedPercent = 8;

/// Réinscription par classe : classe N-1 → niveau visé, barre et repère à
/// 80 %, « {r}/{a} · {n} à relancer · {k} ajournés ». Toucher une classe
/// filtre « À relancer » ; la retoucher retire le filtre (I9).
class InsTdbReClassesPanel extends StatelessWidget {
  final ReenrollmentOverview overview;
  final String? selected;
  final bool compact;
  final ValueChanged<String?> onClass;

  const InsTdbReClassesPanel({
    super.key,
    required this.overview,
    required this.compact,
    required this.onClass,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const tone = AppColors.vertSavane;
    final rows = [...overview.classes, ?overview.unassigned];
    return ResultsPanel(
      icon: Icons.school_outlined,
      tone: tone,
      toneSoft: DashboardTones.teinte(tone, _toneSoftPercent),
      title: l10n.insTdbReClassesTitle,
      subtitle: l10n.insTdbReClassesSubtitle,
      child: Column(
        children: [
          for (final row in rows)
            _ClassLine(
              row: row,
              deadlinePassed: overview.deadlinePassed,
              compact: compact,
              selected: selected != null && row.previousClassroomId == selected,
              onTap: row.previousClassroomId == null
                  ? null
                  : () => onClass(row.previousClassroomId),
            ),
        ],
      ),
    );
  }
}

class _ClassLine extends StatelessWidget {
  final ReenrollmentClassRow row;
  final bool deadlinePassed;
  final bool compact;
  final bool selected;
  final VoidCallback? onTap;

  const _ClassLine({
    required this.row,
    required this.deadlinePassed,
    required this.compact,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = row.counts;
    final color = insTdbReRateColor(row.ratePercent);
    final from =
        row.previousLevelLabel ??
        row.previousClassroomName ??
        l10n.insTdbReNoClass;
    final toChase = c.toChase(deadlinePassed: deadlinePassed);
    final detail = [
      l10n.insTdbReClassRatio(c.reenrolled, c.expected),
      if (toChase > 0) l10n.insTdbReClassToChase(toChase),
      if (c.adjourned > 0) l10n.insTdbReClassAdjourned(c.adjourned),
    ].join(' · ');
    final name = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: from,
            style: AppTextStyles.bodyStrong.copyWith(
              fontSize: AppDimensions.insTdbPointText,
              color: AppColors.bleuProfond,
            ),
          ),
          if (row.targetLevelLabel case final to?)
            TextSpan(
              text: ' → $to',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
        ],
      ),
    );
    final bar = _MarkedBar(
      fraction: row.ratePercent / 100,
      color: insTdbReBarColor(color),
    );
    final percent = Text(
      '${row.ratePercent} %',
      textAlign: TextAlign.end,
      style: AppTextStyles.bodyStrong.copyWith(
        color: color,
        fontFeatures: AppTextStyles.tabularFigures,
      ),
    );
    final detailText = Text(
      detail,
      textAlign: compact ? TextAlign.start : TextAlign.end,
      style: AppTextStyles.caption.copyWith(
        color: AppColors.textSecondary,
        fontFeatures: AppTextStyles.tabularFigures,
      ),
    );
    final body = compact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: name),
                  const SizedBox(width: AppSpacing.sm),
                  percent,
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              bar,
              const SizedBox(height: AppSpacing.xs),
              detailText,
            ],
          )
        : Row(
            children: [
              SizedBox(width: AppDimensions.insTdbReClassLabel, child: name),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: bar),
              const SizedBox(width: AppSpacing.lg),
              SizedBox(width: AppDimensions.insTdbColNumber, child: percent),
              const SizedBox(width: AppSpacing.lg),
              SizedBox(
                width: AppDimensions.insTdbReClassDetail,
                child: detailText,
              ),
            ],
          );
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: l10n.insTdbReClassA11y(
        from,
        row.targetLevelLabel ?? '—',
        row.ratePercent,
        detail,
      ),
      excludeSemantics: true,
      child: Material(
        color: selected
            ? DashboardTones.teinte(AppColors.vertSavane, _selectedPercent)
            : AppColors.surfaceRaised.withValues(alpha: 0),
        borderRadius: AppRadius.brSm,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brSm,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.tight,
              ),
              child: body,
            ),
          ),
        ),
      ),
    );
  }
}

/// La barre et son repère à 80 %.
class _MarkedBar extends StatelessWidget {
  final double fraction;
  final Color color;
  const _MarkedBar({required this.fraction, required this.color});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final w = constraints.maxWidth;
      return SizedBox(
        height: AppDimensions.insTdbReMarker,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.insTdbReBar),
              child: LinearProgressIndicator(
                value: fraction.clamp(0, 1),
                minHeight: AppDimensions.insTdbReBar,
                color: color,
                backgroundColor: AppColors.insTdbBarTrack,
              ),
            ),
            PositionedDirectional(
              start: w * insTdbReGoodPercent / 100,
              top: 0,
              bottom: 0,
              child: const SizedBox(
                width: AppDimensions.rtbDivider,
                child: ColoredBox(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    },
  );
}
