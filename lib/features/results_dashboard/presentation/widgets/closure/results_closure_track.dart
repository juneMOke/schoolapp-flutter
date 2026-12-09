import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise de clôture : une pastille par période (cadenas si close, crayon
/// pour celle à clore, vide si à venir), reliées par un rail. Elle défile
/// horizontalement quand l'écran est trop étroit (étapes, téléphone).
class ResultsClosureTrack extends StatelessWidget {
  final List<ResultsFriseCase> cases;

  /// La période à clore maintenant.
  final String? currentKey;

  const ResultsClosureTrack({super.key, required this.cases, this.currentKey});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, c) in cases.indexed) ...[
            if (i > 0)
              Container(
                width: AppDimensions.spacingL,
                height: AppDimensions.rtbTrackLine,
                margin: const EdgeInsets.only(
                  top:
                      (AppDimensions.rtbTrackDot - AppDimensions.rtbTrackLine) /
                      2,
                ),
                color: c.statut.isClosed
                    ? AppColors.vertSavane
                    : AppColors.rtbTrack,
              ),
            _Dot(
              item: c,
              current: c.cibleKey == currentKey,
              label: c.cibleKey == currentKey
                  ? l10n.rtbTrackToClose
                  : ResultsFormat.statut(l10n, c.statut).toLowerCase(),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final ResultsFriseCase item;
  final bool current;
  final String label;

  const _Dot({required this.item, required this.current, required this.label});

  @override
  Widget build(BuildContext context) {
    final closed = item.statut.isClosed;
    final upcoming = item.statut == ResultsStatut.aVenir;
    final (Color fill, Color ink, IconData? icon) = closed
        ? (AppColors.vertSavane, AppColors.textOnDark, Icons.lock)
        : current
        ? (AppColors.warning, AppColors.textOnDark, Icons.edit)
        : (AppColors.surfaceRaised, AppColors.rtbTrackUpcoming, null);
    return Semantics(
      label: '${item.code}, $label',
      child: SizedBox(
        width: AppDimensions.rtbTrackDot + AppDimensions.spacingM,
        child: Column(
          children: [
            Container(
              width: AppDimensions.rtbTrackDot,
              height: AppDimensions.rtbTrackDot,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: upcoming
                    ? Border.all(
                        color: AppColors.rtbTrackUpcoming,
                        width: AppDimensions.rtbRankMarker,
                      )
                    : null,
              ),
              child: icon == null
                  ? null
                  : Icon(icon, size: AppDimensions.spacingM, color: ink),
            ),
            const SizedBox(height: AppDimensions.spacingXS),
            Text(
              item.code,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
