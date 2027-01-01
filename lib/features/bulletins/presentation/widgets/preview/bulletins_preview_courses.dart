import 'package:school_app_flutter/features/resultats/presentation/helpers/resultats_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_preview_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_tile.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ce que dit le bulletin » : une barre par cours, dans l'ordre du
/// bulletin.
class BulletinsPreviewCourses extends StatelessWidget {
  final BulletinPreviewState state;
  final String etape;
  final int seuil;
  final VoidCallback onRetry;

  const BulletinsPreviewCourses({
    super.key,
    required this.state,
    required this.etape,
    required this.seuil,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (state.failure case final failure?) {
      return ResultsDashboardErrorState(
        failure: failure,
        onRetry: onRetry,
        onReconnect: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
        onContactAdmin: resultatsContactSupport,
      );
    }
    final cours = state.cours;
    return ClassSheetCard(
      title: l10n.bulletinsPreviewSays,
      hint: etape,
      child: cours == null
          ? const EteeloBarRowsSkeleton(rows: 5)
          : cours.isEmpty
          ? Text(
              l10n.bulletinsPreviewNoCourse,
              style: AppTypography.resultsBannerText.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              children: [
                for (final (i, c) in cours.indexed)
                  ResultsCascade(
                    key: ValueKey((state.key, i)),
                    index: i,
                    stagger: AppMotion.resultStagger,
                    child: _Course(cours: c, seuil: seuil),
                  ),
              ],
            ),
    );
  }
}

class _Course extends StatelessWidget {
  final BulletinCours cours;
  final int seuil;

  const _Course({required this.cours, required this.seuil});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final value = cours.pourcentage;
    final text = AppTypography.resultsBannerText.copyWith(height: 1.3);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            SizedBox(
              width: AppDimensions.buPreviewCourse,
              child: Text(
                cours.libelle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.copyWith(color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: AppDimensions.rdFriseGap),
            Expanded(
              child: ResultsGauge(
                percent: value,
                color: resultsRateTone(value, seuil),
                track: AppColors.rdNeutralSoft,
                height: AppDimensions.rdRowGaugeHeight,
                roundEnd: true,
              ),
            ),
            SizedBox(
              width: AppDimensions.rdRowPercent * scale,
              child: Text(
                value == null
                    ? BulletinsFormat.dash
                    : l10n.rclPercent(ResultsFormat.rate(value, seuil)),
                textAlign: TextAlign.end,
                maxLines: 1,
                style: text.copyWith(
                  fontWeight: FontWeight.w700,
                  color: value == null
                      ? AppColors.textMutedAa
                      : resultsRateTone(value, seuil),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
