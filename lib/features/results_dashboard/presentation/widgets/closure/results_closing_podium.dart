import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closing_medal_card.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu du palmarès (R19) : trois cartes or, argent, bronze, puis la
/// suite sur deux colonnes.
class ResultsClosingPodium extends StatelessWidget {
  final List<ResultsStudent> students;
  final int seuil;

  const ResultsClosingPodium({
    super.key,
    required this.students,
    required this.seuil,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide =
          constraints.maxWidth >=
          AppBreakpoints.resultsFiltersRowMin *
              MediaQuery.textScalerOf(context).scale(1);
      final top = students.take(3).toList();
      final rest = students.skip(3).toList();
      Widget row(ResultsStudent s) => _Row(student: s, seuil: seuil);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide && top.length == 3) ...[
            const SizedBox(height: AppDimensions.rdPodiumBadge),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, rank) in const [1, 0, 2].indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ResultsCascade(
                        index: i,
                        child: ResultsClosingMedalCard(
                          student: top[rank],
                          medal: rank,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ] else
            for (final (i, s) in top.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              ResultsCascade(
                index: i,
                child: ResultsClosingMedalCard(
                  student: s,
                  medal: i,
                  compact: true,
                ),
              ),
            ],
          if (rest.isNotEmpty) const SizedBox(height: AppDimensions.rdTilePad),
          if (wide)
            for (var i = 0; i < rest.length; i += 2)
              Row(
                children: [
                  Expanded(child: row(rest[i])),
                  const SizedBox(width: AppDimensions.rdStatColumnGap),
                  Expanded(
                    child: i + 1 < rest.length
                        ? row(rest[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              )
          else
            for (final s in rest) row(s),
        ],
      );
    },
  );
}

class _Row extends StatelessWidget {
  final ResultsStudent student;
  final int seuil;

  const _Row({required this.student, required this.seuil});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      constraints: const BoxConstraints(minHeight: AppDimensions.rdRankRow),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.rdNextRank - AppSpacing.tight,
            ),
            child: Text(
              student.place == null
                  ? '—'
                  : l10n.rtbPodiumPlace('${student.place}'),
              textAlign: TextAlign.center,
              style: AppTypography.titleSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (student.classe != null)
                  Text(
                    student.classe!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${ResultsFormat.whole(student.pourcentage)}%',
            style: AppTypography.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: ResultsFormat.tone(student.pourcentage, seuil),
            ),
          ),
        ],
      ),
    );
  }
}
