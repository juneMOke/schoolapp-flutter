import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise des périodes : closes en vert, celle à clore en ocre avec son
/// halo, les suivantes en blanc. Elle défile quand la place manque.
class ResultsClosureTrack extends StatelessWidget {
  final List<ResultsFriseCase> cases;

  /// La période à clore maintenant.
  final String? currentKey;

  const ResultsClosureTrack({super.key, required this.cases, this.currentKey});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slot = MediaQuery.textScalerOf(
      context,
    ).scale(AppDimensions.rdTrackSlot);
    Widget dot(ResultsFriseCase c) => _Dot(
      item: c,
      slot: slot,
      current: c.cibleKey == currentKey,
      label: ResultsFormat.statut(l10n, c.statut).toLowerCase(),
    );
    // Le trait qui part d'une période close est vert.
    Widget rail(int i) => Container(
      height: AppDimensions.rdTrackLine,
      margin: const EdgeInsets.only(
        top: (AppDimensions.rdTrackDot - AppDimensions.rdTrackLine) / 2,
      ),
      decoration: BoxDecoration(
        color: cases[i - 1].statut.isClosed
            ? AppColors.vertSavane
            : AppColors.rdTrackRail,
        borderRadius: BorderRadius.circular(AppDimensions.rdTrackLine),
      ),
    );
    Widget row({required bool fits}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, c) in cases.indexed) ...[
          if (i > 0)
            if (fits)
              Expanded(child: rail(i))
            else
              SizedBox(width: AppSpacing.lg, child: rail(i)),
          dot(c),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final natural =
            cases.length * slot +
            (cases.length - 1) * AppDimensions.rdTrackRailMin;
        return natural <= constraints.maxWidth
            ? row(fits: true)
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                // Le halo de la période à clore dépasse la pastille.
                padding: const EdgeInsets.only(top: AppDimensions.rdTrackHalo),
                child: row(fits: false),
              );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  final ResultsFriseCase item;
  final double slot;
  final bool current;
  final String label;

  const _Dot({
    required this.item,
    required this.slot,
    required this.current,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final closed = item.statut.isClosed;
    final filled = closed || current;
    return Semantics(
      label: '${item.code}, $label',
      excludeSemantics: true,
      child: SizedBox(
        width: slot,
        child: Column(
          children: [
            Container(
              width: AppDimensions.rdTrackDot,
              height: AppDimensions.rdTrackDot,
              decoration: BoxDecoration(
                color: closed
                    ? AppColors.vertSavane
                    : current
                    ? AppColors.rdTrackNow
                    : AppColors.surfaceRaised,
                shape: BoxShape.circle,
                border: filled
                    ? null
                    : Border.all(color: AppColors.rdTrackNext, width: 2),
                boxShadow: current && !closed
                    ? const [
                        BoxShadow(
                          color: AppColors.rdTrackNowHalo,
                          spreadRadius: AppDimensions.rdTrackHalo,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                closed
                    ? Icons.lock_outline_rounded
                    : item.statut == ResultsStatut.aVenir
                    ? Icons.calendar_today_outlined
                    : Icons.edit_outlined,
                size: AppDimensions.rdStateIcon,
                color: filled ? AppColors.surfaceRaised : AppColors.rdTrackNext,
              ),
            ),
            const SizedBox(height: AppSpacing.tight),
            Text(
              item.code,
              maxLines: 1,
              style: AppTypography.resultsBannerText.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              textAlign: TextAlign.center,
              style: AppTypography.rdMicro.copyWith(
                color: AppColors.textMutedAa,
                fontSize: AppTypography.labelSmall.fontSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
