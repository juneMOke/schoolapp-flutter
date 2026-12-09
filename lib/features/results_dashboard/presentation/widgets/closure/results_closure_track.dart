import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise de clôture : une pastille par période (cadenas si close, crayon
/// et halo pour celle à clore, calendrier si à venir), reliées par un rail
/// vert après une période close. Elle défile
/// horizontalement quand l'écran est trop étroit (étapes, téléphone).
class ResultsClosureTrack extends StatelessWidget {
  final List<ResultsFriseCase> cases;

  /// La période à clore maintenant.
  final String? currentKey;

  const ResultsClosureTrack({super.key, required this.cases, this.currentKey});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dots = [
      for (final c in cases)
        _Dot(
          item: c,
          current: c.cibleKey == currentKey,
          label: ResultsFormat.statut(l10n, c.statut).toLowerCase(),
        ),
    ];
    // Le rail qui mène à une période est vert quand la précédente est close.
    Widget rail(int i) => Container(
      height: AppDimensions.rtbTrackLine,
      margin: const EdgeInsets.only(
        top: (AppDimensions.rtbTrackDot - AppDimensions.rtbTrackLine) / 2,
      ),
      color: cases[i - 1].statut.isClosed
          ? AppColors.vertSavane
          : AppColors.rtbTrack,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final natural =
            cases.length * AppDimensions.rtbTrackSlot +
            (cases.length - 1) * AppDimensions.rtbTrackRailMin;
        // Assez de place : la frise occupe toute la largeur (maquette) ;
        // sinon elle défile (étapes, téléphone).
        if (natural <= constraints.maxWidth) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, d) in dots.indexed) ...[
                if (i > 0) Expanded(child: rail(i)),
                d,
              ],
            ],
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, d) in dots.indexed) ...[
                if (i > 0)
                  SizedBox(
                    width: AppDimensions.rtbTrackRailMin,
                    child: rail(i),
                  ),
                d,
              ],
            ],
          ),
        );
      },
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
    final (Color fill, Color ink, IconData icon) = closed
        ? (AppColors.vertSavane, AppColors.textOnDark, Icons.lock)
        : current
        ? (AppColors.warning, AppColors.textOnDark, Icons.edit)
        : (
            AppColors.surfaceRaised,
            AppColors.rtbTrackUpcoming,
            // Calendrier pour une période à venir ; crayon fin pour une
            // période en cours qui n'est pas la prochaine à clore.
            upcoming ? Icons.calendar_today_outlined : Icons.edit_outlined,
          );
    // Hors close et hors période à clore, la pastille est blanche : un
    // contour la rend visible sur le fond de la carte.
    final outlined = !closed && !current;
    return Semantics(
      label: '${item.code}, $label',
      child: SizedBox(
        width: AppDimensions.rtbTrackSlot,
        child: Column(
          children: [
            Container(
              width: AppDimensions.rtbTrackDot,
              height: AppDimensions.rtbTrackDot,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: outlined
                    ? Border.all(
                        color: AppColors.rtbTrackUpcoming,
                        width: AppDimensions.rtbRankMarker,
                      )
                    : null,
                boxShadow: current && !closed
                    ? const [
                        BoxShadow(
                          color: AppColors.rtbCurrentSoft,
                          spreadRadius: AppDimensions.rtbTrackHalo,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                icon,
                size: outlined
                    ? AppDimensions.rtbStatusIcon
                    : AppDimensions.spacingM,
                color: ink,
              ),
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
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
