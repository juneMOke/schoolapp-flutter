import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_rhythm_labels.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_cells.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const int _firstFigureWashPercent = 4;

/// Les chiffres de la période (Inscrits · Nouveaux · Anciens), les cinq
/// dernières inscriptions, puis « Voir les {n} inscriptions de la
/// période » (R7, I7).
class InsTdbRhythmSide extends StatelessWidget {
  final EnrollmentRhythm rhythm;
  final VoidCallback onSeeAll;

  const InsTdbRhythmSide({
    super.key,
    required this.rhythm,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = rhythm.totals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Figures(
          entries: [
            (l10n.insTdbFigureEnrolled, t.total, AppColors.bleuProfond),
            (l10n.insTdbFigureNew, t.newStudents, AppColors.bleuProfond),
            (l10n.insTdbFigureFormer, t.formerStudents, AppColors.vertSavane),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.insTdbLatestTitle,
          style: AppTextStyles.bodyStrong.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (rhythm.latest.isEmpty)
          Text(
            l10n.insTdbLatestNone,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          )
        else
          for (final e in rhythm.latest) _Latest(entry: e, rhythm: rhythm),
        if (t.total > 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: onSeeAll,
                borderRadius: AppRadius.brSm,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.insTdbSeePeriod(t.total, formatCount(t.total)),
                          style: AppTextStyles.bodyStrong.copyWith(
                            fontSize: AppDimensions.insTdbPointText,
                            color: AppColors.bleuProfond,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.tight),
                      const Icon(
                        Icons.arrow_forward,
                        size: AppDimensions.insTdbLegendLine,
                        color: AppColors.bleuProfond,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Figures extends StatelessWidget {
  final List<(String, int, Color)> entries;
  const _Figures({required this.entries});

  @override
  Widget build(BuildContext context) {
    return Container(
      // La bordure par-dessus : les fonds des cases la couvriraient.
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0)
                const VerticalDivider(
                  width: AppDimensions.rtbDivider,
                  color: AppColors.border,
                ),
              Expanded(
                child: ColoredBox(
                  color: i == 0
                      ? DashboardTones.teinte(
                          AppColors.bleuProfond,
                          _firstFigureWashPercent,
                        )
                      : AppColors.surfaceRaised,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entries[i].$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            formatCount(entries[i].$2),
                            style: AppTextStyles.bodyStrong.copyWith(
                              fontSize: AppDimensions.insTdbFigureValue,
                              color: entries[i].$3,
                              fontFeatures: AppTextStyles.tabularFigures,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Latest extends StatelessWidget {
  final LatestEnrollment entry;
  final EnrollmentRhythm rhythm;
  const _Latest({required this.entry, required this.rhythm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = entry;
    final name = [
      e.lastName,
      e.surname,
      e.firstName,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' ');
    final initials = [e.lastName, e.firstName ?? e.surname]
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .map((s) => s.trim()[0].toUpperCase())
        .join();
    final girl = e.gender == 'FEMALE';
    final kind = e.isNew == null
        ? null
        : (e.isNew! ? l10n.insTdbLatestNew : l10n.insTdbLatestFormer);
    final detail = [
      e.levelLabel ?? e.classroomName,
      kind,
    ].whereType<String>().join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          ExcludeSemantics(
            child: CircleAvatar(
              radius: AvatarSize.md / 2,
              backgroundColor: girl ? insTdbGirlsColor : insTdbBoysColor,
              child: Text(
                initials,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.surfaceRaised,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTextStyles.bodyStrong.copyWith(
                    fontSize: AppDimensions.insTdbPointText,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            InsTdbRhythmLabels.when(e, rhythm, l10n),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontFeatures: AppTextStyles.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
