import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/color_mix.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
export 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_domain_legend.dart';

/// L'en-tête d'une carte de l'emploi du temps : médaillon, titre, aide.
class DistributionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tone;

  const DistributionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.grid_view_rounded,
    this.tone = AppColors.bleuArdoise,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: AppDimensions.timetableTileIconLarge,
        height: AppDimensions.timetableTileIconLarge,
        decoration: BoxDecoration(color: tone, borderRadius: AppRadius.brMd),
        child: Icon(icon, size: AppSpacing.lg, color: AppColors.textOnDark),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.bleuProfond,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// La carte d'un cours : nom et « placé/prévu h », la barre d'un segment par
/// heure (rouge au-delà du prévu, pâle pour ce qui reste), l'enseignant.
class DistributionCard extends StatefulWidget {
  final TimetableCourse course;
  final CourseDomainTone tone;
  final int placed;
  final bool linked;
  final bool dimmed;
  final ValueChanged<bool>? onLink;

  /// L'enseignant repère tous ses cours dans la classe.
  final ValueChanged<bool>? onLinkTeacher;

  const DistributionCard({
    super.key,
    required this.course,
    required this.tone,
    required this.placed,
    required this.linked,
    required this.dimmed,
    required this.onLink,
    this.onLinkTeacher,
  });

  @override
  State<DistributionCard> createState() => _DistributionCardState();
}

class _DistributionCardState extends State<DistributionCard> {
  /// La souris est sur la carte : un clic ne libère pas ce qu'elle repère.
  bool _hovered = false;

  void _hover(bool on) {
    _hovered = on;
    widget.onLink?.call(on);
  }

  @override
  Widget build(BuildContext context) {
    final DistributionCard(
      :course,
      :tone,
      :placed,
      :linked,
      :dimmed,
      :onLinkTeacher,
    ) = widget;
    final l10n = AppLocalizations.of(context)!;
    final planned = course.weeklyHours;
    final color = planned == null
        ? AppColors.textSecondary
        : planned == placed
        ? AppColors.vertSavane
        : AppColors.ambreInk;
    final hover = widget.onLink;
    final segments = planned == null
        ? placed
        : (planned > placed ? planned : placed);
    final teacher = course.teacherLabel;
    return Opacity(
      opacity: dimmed ? AppDimensions.timetableDistributionDimOpacity : 1,
      child: EdgedPanel(
        tone: tone.ink,
        tinted: false,
        strong: linked,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.brMd,
            onHover: hover == null ? null : _hover,
            onFocusChange: hover,
            // Au doigt, toucher une carte la repère ou la libère.
            onTap: hover == null ? null : () => hover(_hovered || !linked),
            // L'appui long repère tous les cours de son enseignant ; toucher
            // la carte libère.
            onLongPress: course.teacherLabel == null || onLinkTeacher == null
                ? null
                : () => onLinkTeacher(true),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          course.branchLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        planned == null
                            ? l10n.classTimetableHoursPlaced(placed)
                            : l10n.classTimetableHoursOf(placed, planned),
                        maxLines: 1,
                        softWrap: false,
                        style: AppTextStyles.codeMuted.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  if (segments > 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _HourBar(
                      segments: segments,
                      placed: placed,
                      planned: planned,
                      tone: tone,
                    ),
                  ],
                  if (teacher != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    _Teacher(
                      name: teacher,
                      onHover: onLinkTeacher,
                      onLeave: hover,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// L'enseignant d'une carte : le survoler repère tous ses cours.
class _Teacher extends StatelessWidget {
  final String name;
  final ValueChanged<bool>? onHover;

  /// En quittant le nom, la souris est encore sur la carte de son cours.
  final ValueChanged<bool>? onLeave;

  const _Teacher({
    required this.name,
    required this.onHover,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => onHover?.call(true),
    onExit: (_) => onLeave?.call(true),
    child: Row(
      spacing: AppSpacing.xs / 2,
      children: [
        const Icon(
          Icons.person_outline,
          size: AppSpacing.md,
          color: AppColors.textMuted,
        ),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HourBar extends StatelessWidget {
  final int segments;
  final int placed;
  final int? planned;
  final CourseDomainTone tone;

  const _HourBar({
    required this.segments,
    required this.placed,
    required this.planned,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final rest = ColorMix.tint(
      AppColors.surfaceRaised,
      tone.ink,
      AppDimensions.timetableBarRestPercent,
    );
    final planned = this.planned;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var j = 0; j < segments; j++) ...[
            if (j > 0)
              const SizedBox(width: AppDimensions.timetableBarSegmentGap),
            Expanded(
              child: Container(
                height: AppDimensions.timetableBarHeight,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.brPill,
                  color: j >= placed
                      ? rest
                      : planned != null && j >= planned
                      ? AppColors.error
                      : tone.ink,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
